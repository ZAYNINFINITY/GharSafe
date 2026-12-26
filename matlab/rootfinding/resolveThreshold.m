function th = resolveThreshold(f, df, t0, t1, hEff, threshold, direction, value0, breakTimes)
% Builds the threshold block: initial state, first crossing and first risk.
% breakTimes (optional) are jump times, for example a medication dose.

if nargin < 9
    breakTimes = [];
end

tol = 1e-9;
maxIter = 50;
thresholdTol = tol;

% initial state
initState = classifyInitial(value0, threshold, direction);
initRisk = ~strcmp(initState, 'safe');
if initRisk
    tRisk = 0;
else
    tRisk = [];
end
initial = struct('state', initState, 'risk', initRisk, 'tRisk', tRisk, 'source', 'initial');

% start the search after t0 if the value starts on the threshold
searchStart = t0;
if abs(value0 - threshold) <= thresholdTol
    searchStart = t0 + hEff;
end
if searchStart < t0
    searchStart = t0;
end

% search for the crossing
continuous = findContinuousCrossing(f, df, searchStart, t1, hEff, tol, maxIter, breakTimes);

% future block
if strcmp(continuous.status, 'found')
    futureSource = 'continuous';
else
    futureSource = 'none';
end
future = struct('status', continuous.status, 'tStar', continuous.tStar, ...
    'crossingDir', continuous.crossingDir, 'source', futureSource, ...
    'continuous', continuous, 'event', []);

% first risk: initial, then crossing in the risk direction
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
% Finds the first crossing after searchStart.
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

breaks = breakTimes(isfinite(breakTimes) & breakTimes > searchStart & breakTimes < t1);
edges = [searchStart, unique(breaks(:).'), t1];
for intervalIndex = 1:numel(edges)-1
    a = edges(intervalIndex);
    b = edges(intervalIndex+1);
    % the right edge of a break interval is a jump, so it is skipped
    skipRightEdge = intervalIndex < numel(edges)-1;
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
% Checks that the root is inside its bracket.
ok = isFiniteScalar(t) && t >= a && t <= b;
end

function ok = isFiniteScalar(v)
ok = isnumeric(v) && isreal(v) && isscalar(v) && isfinite(v);
end
