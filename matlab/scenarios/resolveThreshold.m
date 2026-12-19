function th = resolveThreshold(f, df, t0, t1, hEff, threshold, direction, value0, breakTimes)
%RESOLVETHRESHOLD  Build the contract threshold block (Step 5b).
%
%   th = resolveThreshold(f, df, t0, t1, hEff, threshold, direction, value0)
%   th = resolveThreshold(..., breakTimes)
%
%   Single continuous-search implementation of contract section 5:
%     - initial state/risk at t0
%     - continuous crossing search strictly after t0
%     - firstRisk precedence: initial -> risk-direction continuous -> no_crossing
%
%   breakTimes (optional) are discontinuities handled by the caller (for
%   example, a medication bolus). They split the continuous search into
%   intervals; a jump itself is never treated as a continuous root.
%
%   Root finding uses solveBisection and solveNewtonRaphson. A root is accepted
%   only when it lies inside the bracket that produced the sign change.

if nargin < 9
    breakTimes = [];
end

tol = 1e-9;
maxIter = 50;
thresholdTol = tol;

% ---- initial block (contract 5.1 / 5.2) --------------------------------
initState = classifyInitial(value0, threshold, direction);
initRisk = ~strcmp(initState, 'safe');
if initRisk
    tRisk = 0;
else
    tRisk = [];
end
initial = struct('state', initState, 'risk', initRisk, 'tRisk', tRisk, 'source', 'initial');

% ---- duplicate guard (contract 5.4) ------------------------------------
searchStart = t0;
if abs(value0 - threshold) <= thresholdTol
    searchStart = t0 + hEff;
end
if searchStart < t0
    searchStart = t0;
end

% ---- continuous search on (t0, t1] -------------------------------------
continuous = findContinuousCrossing(f, df, searchStart, t1, hEff, tol, maxIter, breakTimes);

% ---- future block (direction-agnostic crossing) -------------------------
if strcmp(continuous.status, 'found')
    futureSource = 'continuous';
else
    futureSource = 'none';
end
future = struct('status', continuous.status, 'tStar', continuous.tStar, ...
    'crossingDir', continuous.crossingDir, 'source', futureSource, ...
    'continuous', continuous, 'event', []);

% ---- firstRisk precedence (contract 5.5) -------------------------------
% Event crossings are added by the scenario caller after this shared block.
if initRisk
    firstRisk = struct('status', 'initial', 'time', 0, 'source', 'initial');
elseif strcmp(continuous.status, 'found') && isRiskDirection(continuous.crossingDir, direction)
    firstRisk = struct('status', 'found', 'time', continuous.tStar, 'source', 'continuous');
else
    firstRisk = struct('status', 'no_crossing', 'time', [], 'source', 'none');
end

th = struct('threshold', threshold, 'value0', value0, 'direction', direction, ...
    'initial', initial, 'future', future, 'firstRisk', firstRisk);
end

function out = findContinuousCrossing(f, df, searchStart, t1, hEff, tol, maxIter, breakTimes)
%FINDCONTINUOUSCROSSING  Find first continuous crossing after searchStart.
out = struct();
out.status = 'no_crossing';
out.tStar = [];
out.crossingDir = [];
out.segment = [];
out.bracket = {[], []};
out.residual = [];
out.bisection = struct('iterations', [], 'status', 'no_crossing', 'residual', []);
out.newton = struct('iterations', [], 'status', 'no_crossing', 'residual', []);

if searchStart > t1
    return
end

intervals = searchIntervals(searchStart, t1, breakTimes);
for intervalIndex = 1:numel(intervals)
    a = intervals{intervalIndex}(1);
    b = intervals{intervalIndex}(2);
    % The right edge of every interval except the last is a caller-owned
    % discontinuity. Do not evaluate the jumped value on the left side.
    skipRightEdge = intervalIndex < numel(intervals);
    span = b - a;
    if span <= 0
        continue
    end

    nSteps = max(0, round(span / hEff));
    prevT = a;
    prevF = f(prevT);
    if ~isFiniteScalar(prevF)
        out.status = 'non_finite';
        out.bisection.status = 'non_finite';
        out.newton.status = 'non_finite';
        return
    end
    if abs(prevF) <= tol
        out.status = 'found';
        out.tStar = prevT;
        out.residual = prevF;
        out.bracket = {prevT, prevT};
        out.crossingDir = [];
        out.bisection = struct('iterations', 0, 'status', 'found', 'residual', prevF);
        out.newton = struct('iterations', 0, 'status', 'found', 'residual', prevF);
        return
    end

    for i = 1:nSteps
        currT = a + i * hEff;
        if currT > b
            currT = b;
        end
        if skipRightEdge && currT >= b
            break
        end

        currF = f(currT);
        if ~isFiniteScalar(currF)
            out.status = 'non_finite';
            out.bisection.status = 'non_finite';
            out.newton.status = 'non_finite';
            return
        end
        if abs(currF) <= tol
            out.status = 'found';
            out.tStar = currT;
            out.residual = currF;
            out.bracket = {prevT, currT};
            out.crossingDir = crossingDirection(prevF, currF);
            out.bisection = struct('iterations', 0, 'status', 'found', 'residual', currF);
            out.newton = struct('iterations', 0, 'status', 'found', 'residual', currF);
            return
        end

        signChange = (prevF > 0 && currF < 0) || (prevF < 0 && currF > 0);
        if signChange
            [tB, iterB, ~, statusB, resB] = solveBisection(f, prevT, currT, tol, maxIter);
            x0 = (prevT + currT) / 2;
            [tN, iterN, ~, statusN, resN] = solveNewtonRaphson(f, df, x0, tol, maxIter);

            bisectionFound = strcmp(statusB, 'found') && rootInBracket(tB, prevT, currT);
            newtonFound = strcmp(statusN, 'found') && rootInBracket(tN, prevT, currT);
            if strcmp(statusB, 'found') && ~bisectionFound
                statusB = 'bad_bracket';
                tB = NaN;
                resB = NaN;
            end
            if strcmp(statusN, 'found') && ~newtonFound
                statusN = 'bad_bracket';
                tN = NaN;
                resN = NaN;
            end

            out.bracket = {prevT, currT};
            out.crossingDir = crossingDirection(prevF, currF);
            out.bisection = struct('iterations', iterB, 'status', statusB, 'residual', cleanResidual(resB));
            out.newton = struct('iterations', iterN, 'status', statusN, 'residual', cleanResidual(resN));

            if bisectionFound
                out.status = 'found';
                out.tStar = tB;
                out.residual = resB;
                return
            end
            if newtonFound
                out.status = 'found';
                out.tStar = tN;
                out.residual = resN;
                return
            end

            if strcmp(statusB, 'max_iter') || strcmp(statusN, 'max_iter')
                out.status = 'max_iter';
            elseif strcmp(statusB, 'non_finite') || strcmp(statusN, 'non_finite')
                out.status = 'non_finite';
            else
                out.status = 'bad_bracket';
            end
            out.tStar = [];
            out.residual = [];
            return
        end

        prevT = currT;
        prevF = currF;
        if currT >= b
            break
        end
    end
end

out.status = 'no_crossing';
end

function intervals = searchIntervals(startT, endT, breakTimes)
%SEARCHINTERVALS  Split [startT,endT] at caller-owned discontinuities.
edges = startT;
if ~isempty(breakTimes)
    breaks = breakTimes(isfinite(breakTimes) & breakTimes > startT & breakTimes < endT);
    edges = [edges, unique(breaks(:).')]; %#ok<AGROW>
end
edges = [edges, endT]; %#ok<AGROW>

intervals = cell(1, numel(edges) - 1);
for i = 1:(numel(edges) - 1)
    intervals{i} = [edges(i), edges(i + 1)];
end
end

function dir = crossingDirection(prevF, currF)
if prevF < 0 && currF >= 0
    dir = 'up';
elseif prevF > 0 && currF <= 0
    dir = 'down';
else
    dir = [];
end
end

function r = cleanResidual(residual)
if isFiniteScalar(residual)
    r = residual;
else
    r = [];
end
end

function ok = rootInBracket(t, a, b)
%ROOTINBRACKET  Reject roots that escaped the bracket that produced them.
ok = isFiniteScalar(t) && t >= a && t <= b;
end

function ok = isFiniteScalar(v)
ok = isnumeric(v) && isreal(v) && isscalar(v) && isfinite(v);
end
