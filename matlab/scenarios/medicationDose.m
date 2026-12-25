function run = medicationDose(p, h)
%MEDICATIONDOSE  Medication bolus/elimination run (normal or one extra dose).
%
%   run = medicationDose(p, h)
%
%   Model (contract): dC/dt = -k*C, C(t) = C0*exp(-k*(t-t0)) on each segment.
%   Extra dose is an instantaneous bolus jump: deltaC = doseMg / Vd.
%
%   INPUTS (struct p, all finite real scalars unless noted)
%     C0, k, Vd, threshold, t0, t1
%     direction        optional: 'below' (default) or 'above'
%     doseMg           optional amount for initial dose record (default 0)
%     extraDoseTime    optional scalar; if present, adds one extra dose event
%     extraDoseMg      optional scalar amount for extra dose (required if time given)
%
%   OUTPUT struct (matches schema medicationRun fields)
%     doses, series, segments, errors, threshold, assumptions, limitations, interpretation

q = readMedicationParams(p);
if ~isnumeric(h) || ~isreal(h) || ~isscalar(h) || ~isfinite(h) || h <= 0
    error('GharSafe:invalidStep','Medication step must be a positive finite real scalar.');
end

% Build dose list (initial dose record + optional extra dose)
doses = emptyDoses();
if q.doseMg > 0
    d0 = struct('time', q.t0, 'amountMg', q.doseMg, 'deltaC', q.doseMg / q.Vd, ...
        'mergedCount', 1, 'sourceIndices', 1);
    doses = [doses; d0];
end
hasExtra = isfield(q, 'extraDoseTime');
if hasExtra
    d1 = struct('time', q.extraDoseTime, 'amountMg', q.extraDoseMg, ...
        'deltaC', q.extraDoseMg / q.Vd, 'mergedCount', 1, 'sourceIndices', 2);
    doses = [doses; d1];
end

% Build segment boundaries
boundaries = [q.t0 q.t1];
if hasExtra
    boundaries = [q.t0 q.extraDoseTime q.t1];
end
boundaries = unique(boundaries);
if numel(boundaries) < 2
    error('GharSafe:invalidParameter', 'Medication simulation window is invalid.');
end

% Simulate each segment
allT = [];
allEuler = [];
allHeun = [];
allRk4 = [];
allExact = [];
segments = emptySegments();

Cstart = q.C0;
for i = 1:(numel(boundaries) - 1)
    segT0 = boundaries(i);
    segT1 = boundaries(i + 1);
    if segT1 <= segT0
        continue
    end

    segLen = segT1 - segT0;
    nSeg = max(1, round(segLen / h));
    hSeg = segLen / nSeg; % contract: hSeg = segLen/nSeg

    % Apply extra dose jump at the start of the segment that begins at event time
    if hasExtra && abs(segT0 - q.extraDoseTime) < 1e-12
        Cstart = Cstart + (q.extraDoseMg / q.Vd);
    end

    f = @(t, C) -q.k * C;
    [tE, xE] = solveEuler(f, [segT0 segT1], Cstart, hSeg);
    [tH, xH] = solveHeun(f, [segT0 segT1], Cstart, hSeg);
    [tR, xR] = solveRK4(f, [segT0 segT1], Cstart, hSeg);
    if ~isequal(tE, tH) || ~isequal(tE, tR)
        error('GharSafe:gridMismatch', 'Medication solvers returned different grids.');
    end
    xExact = exactFirstOrder(tE - segT0, 0, q.k, Cstart);

    seg = struct('t0', segT0, 't1', segT1, 'hSeg', hSeg, 'Xstart', Cstart, 'Xend', xExact(end));
    segments = [segments; seg]; %#ok<AGROW>

    if isempty(allT)
        allT = tE; allEuler = xE; allHeun = xH; allRk4 = xR; allExact = xExact;
    else
        % avoid duplicate boundary point
        allT = [allT; tE(2:end)]; %#ok<AGROW>
        allEuler = [allEuler; xE(2:end)]; %#ok<AGROW>
        allHeun = [allHeun; xH(2:end)]; %#ok<AGROW>
        allRk4 = [allRk4; xR(2:end)]; %#ok<AGROW>
        allExact = [allExact; xExact(2:end)]; %#ok<AGROW>
    end

    Cstart = xExact(end);
end

series = struct('t', allT, 'exact', allExact, 'euler', allEuler, 'heun', allHeun, 'rk4', allRk4);
errors = struct( ...
    'euler', errorSummary(allEuler, allExact), ...
    'heun',  errorSummary(allHeun, allExact), ...
    'rk4',   errorSummary(allRk4, allExact));

% Threshold block using exact piecewise concentration.
hEff = (q.t1 - q.t0) / max(1, numel(allT) - 1);
if isfield(p, 'hEffForThreshold')
    hEff = p.hEffForThreshold;
end
fCross = @(tt) medicationExactAt(tt, q) - q.threshold;
dfCross = @(tt) medicationDerivativeAt(tt, q);
eventBreaks = [];
if hasExtra && q.extraDoseTime > q.t0 && q.extraDoseTime < q.t1
    eventBreaks = q.extraDoseTime;
end
th = resolveThreshold(fCross, dfCross, q.t0, q.t1, hEff, q.threshold, q.direction, ...
    q.C0, eventBreaks);

% Add event crossing info when an extra dose exists.
if hasExtra
    beforeC = exactFirstOrder(q.extraDoseTime - q.t0, 0, q.k, q.C0);
    afterC = beforeC + (q.extraDoseMg / q.Vd);
    ev = makeEventCrossing(q, beforeC, afterC);
    th.future.event = ev;
    % firstRisk precedence includes event (contract 5.5)
    if ~th.initial.risk
        contIsRisk = strcmp(th.future.continuous.status, 'found') && ...
            isRiskDirection(th.future.continuous.crossingDir, q.direction);
        eventIsRisk = strcmp(ev.status, 'event_crossing') && ...
            isRiskDirection(ev.crossingDir, q.direction);
        if contIsRisk && eventIsRisk
            % earliest risk-direction crossing
            if ev.time < th.firstRisk.time || strcmp(th.firstRisk.status, 'no_crossing')
                th.firstRisk = struct('status', 'event_crossing', 'time', ev.time, 'source', 'event');
            end
        elseif ~contIsRisk && eventIsRisk
            th.firstRisk = struct('status', 'event_crossing', 'time', ev.time, 'source', 'event');
        end
        % If continuous risk was already selected by resolveThreshold, keep it.
    end
end

run = struct();
run.doses = doses;
run.series = series;
run.segments = segments;
run.errors = errors;
run.threshold = th;
run.assumptions = { ...
    'Illustrative educational model only (not clinical).', ...
    'One-compartment bolus elimination: dC/dt = -k*C.', ...
    'Extra dose is an instantaneous concentration jump: DeltaC = doseMg / Vd.'};
run.limitations = { ...
    'No absorption/distribution compartments and no clinical dosing advice.', ...
    'Parameters are caller-supplied illustrative values.'};
run.interpretation = '';
end

function q = readMedicationParams(p)
if ~isstruct(p) || ~isscalar(p)
    error('GharSafe:invalidParameter', 'Parameters must be a scalar struct.');
end
req = {'C0', 'k', 'Vd', 'threshold', 't0', 't1'};
q = struct();
for i = 1:numel(req)
    name = req{i};
    if ~isfield(p, name)
        error('GharSafe:invalidParameter', 'Missing required parameter ''%s''.', name);
    end
    value = p.(name);
    if ~isnumeric(value) || ~isreal(value) || ~isscalar(value) || ~isfinite(value)
        error('GharSafe:invalidParameter', 'Parameter ''%s'' must be a finite real scalar.', name);
    end
    q.(name) = value;
end
if q.C0 < 0 || q.k < 0 || q.Vd <= 0 || q.threshold < 0
    error('GharSafe:invalidParameter', 'Medication parameters must be non-negative and Vd must be positive.');
end
if q.t1 <= q.t0
    error('GharSafe:invalidParameter', 't1 must be greater than t0.');
end
q.direction = 'below';
if isfield(p, 'direction') && ~isempty(p.direction)
    q.direction = p.direction;
end
if ~ischar(q.direction) || ~ismember(q.direction, {'below', 'above'})
    error('GharSafe:invalidParameter', 'direction must be ''below'' or ''above''.');
end
q.doseMg = 0;
if isfield(p, 'doseMg') && ~isempty(p.doseMg)
    q.doseMg = p.doseMg;
    if ~isFiniteScalarLocal(q.doseMg) || q.doseMg < 0
        error('GharSafe:invalidParameter', 'doseMg must be a non-negative finite scalar.');
    end
end
hasTime = isfield(p, 'extraDoseTime') && ~isempty(p.extraDoseTime);
hasAmt = isfield(p, 'extraDoseMg') && ~isempty(p.extraDoseMg);
if hasTime ~= hasAmt
    error('GharSafe:invalidParameter', 'Extra dose needs both extraDoseTime and extraDoseMg.');
end
if hasTime
    if ~isFiniteScalarLocal(p.extraDoseTime) || ~isFiniteScalarLocal(p.extraDoseMg)
        error('GharSafe:invalidParameter', 'Extra dose fields must be finite real scalars.');
    end
    if p.extraDoseTime <= q.t0 || p.extraDoseTime > q.t1
        error('GharSafe:invalidParameter', 'extraDoseTime must be within (t0, t1].');
    end
    if p.extraDoseMg <= 0
        error('GharSafe:invalidParameter', 'extraDoseMg must be positive.');
    end
    q.extraDoseTime = p.extraDoseTime;
    q.extraDoseMg = p.extraDoseMg;
end
end

function C = medicationExactAt(t, q)
% Exact concentration at time t for normal or one-extra-dose case.
if isfield(q, 'extraDoseTime') && t >= q.extraDoseTime
    base = q.C0 * exp(-q.k * (t - q.t0));
    extra = (q.extraDoseMg / q.Vd) * exp(-q.k * (t - q.extraDoseTime));
    C = base + extra;
else
    C = q.C0 * exp(-q.k * (t - q.t0));
end
end

function d = medicationDerivativeAt(t, q)
% Derivative of concentration (for Newton on threshold function).
% d/dt (C(t) - threshold) = dC/dt = -k*C(t).
C = medicationExactAt(t, q);
d = -q.k * C;
end

function ev = makeEventCrossing(q, beforeC, afterC)
% Build event crossing record for one bolus jump.
ev = struct('status', 'no_crossing', 'time', [], 'doseIndex', 0, ...
    'mergedCount', 1, 'before', beforeC, 'after', afterC, ...
    'deltaC', q.extraDoseMg / q.Vd, 'crossingDir', []);
thr = q.threshold;
dir = [];
crossed = false;
if strcmp(q.direction, 'below')
    if beforeC > thr && afterC <= thr
        crossed = true;
        dir = 'down';
    elseif beforeC <= thr && afterC > thr
        crossed = true;
        dir = 'up';
    end
else
    if beforeC < thr && afterC >= thr
        crossed = true;
        dir = 'up';
    elseif beforeC >= thr && afterC < thr
        crossed = true;
        dir = 'down';
    end
end
if crossed
    ev.status = 'event_crossing';
    ev.time = q.extraDoseTime;
    ev.crossingDir = dir;
end
end

function s = emptyDoses()
s = struct('time', {}, 'amountMg', {}, 'deltaC', {}, 'mergedCount', {}, 'sourceIndices', {});
end

function s = emptySegments()
s = struct('t0', {}, 't1', {}, 'hSeg', {}, 'Xstart', {}, 'Xend', {});
end

function ok = isFiniteScalarLocal(v)
ok = isnumeric(v) && isreal(v) && isscalar(v) && isfinite(v);
end
