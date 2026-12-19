function [tStar, nIter, history, status] = rootThreshold(p, method, tol, maxIter)
%ROOTTHRESHOLD Find time when X(t) crosses threshold using root finding.
%
% Solves f(t) = X(t) - p.threshold = 0 (uses analytical X(t) for f and f').
%
% Inputs:
%   p       - parameter struct
%   method  - 'bisection' | 'newton'
%   tol     - stopping tolerance
%   maxIter - maximum iterations
%
% Outputs:
%   tStar   - estimated crossing time (NaN if not found)
%   nIter   - iterations performed
%   history - table/array rows: [iteration, t, f(t)]
%   status  - 'found' | 'no_crossing' | 'bad_bracket' | 'derivative_zero' | 'max_iter'

if nargin ~= 4 || ~isstruct(p) || ~isscalar(p)
    error('GharSafe:invalidInput', 'rootThreshold needs a scalar parameter struct.');
end
required = {'X0','S','k','threshold','tEnd'};
for i = 1:numel(required)
    name = required{i};
    if ~isfield(p, name) || ~isnumeric(p.(name)) || ~isreal(p.(name)) || ...
            ~isscalar(p.(name)) || ~isfinite(p.(name))
        error('GharSafe:invalidInput', ...
            'p.%s must be a finite real scalar.', name);
    end
end
if isfield(p, 'extraDoseTime') && ~isempty(p.extraDoseTime)
    error('GharSafe:invalidInput', ...
        'rootThreshold does not handle dose events; use medicationDose.');
end
if p.k < 0
    error('GharSafe:invalidInput', 'p.k must be non-negative.');
end
if isfield(p, 't0')
    t0 = p.t0;
else
    t0 = 0;
end
if ~isnumeric(t0) || ~isreal(t0) || ~isscalar(t0) || ~isfinite(t0) || ...
        p.tEnd <= t0
    error('GharSafe:invalidInput', 'The time span must satisfy finite tEnd > t0.');
end
if ~isnumeric(tol) || ~isreal(tol) || ~isscalar(tol) || ~isfinite(tol) || tol <= 0 || ...
        ~isnumeric(maxIter) || ~isreal(maxIter) || ~isscalar(maxIter) || ...
        ~isfinite(maxIter) || maxIter < 1 || maxIter ~= floor(maxIter)
    error('GharSafe:invalidInput', 'tol must be positive and maxIter a positive integer.');
end
if ~ischar(method) && ~(isstring(method) && isscalar(method))
    error('GharSafe:invalidInput', 'method must be bisection or newton.');
end
method = lower(strtrim(char(method)));
if ~any(strcmp(method, {'bisection','newton'}))
    error('GharSafe:invalidInput', 'method must be bisection or newton.');
end

if isfield(p, 'direction')
    direction = p.direction;
else
    direction = 'above';
end
if isstring(direction) && isscalar(direction)
    direction = char(direction);
end
if ~ischar(direction) || ~any(strcmp(direction, {'above','below'}))
    error('GharSafe:invalidInput', 'p.direction must be above or below.');
end

tStar = NaN;
nIter = 0;
history = zeros(0, 3);
status = 'no_crossing';
f = @(time) exactFirstOrder(time - t0, p.S, p.k, p.X0) - p.threshold;
df = @(time) p.S - p.k * exactFirstOrder(time - t0, p.S, p.k, p.X0);
f0 = f(t0);
fEnd = f(p.tEnd);

if abs(f0) <= tol
    tStar = t0;
    status = 'found';
    return
end
if f0 < 0 && fEnd > 0
    crossDirection = 'up';
elseif f0 > 0 && fEnd < 0
    crossDirection = 'down';
elseif f0 < 0 && abs(fEnd) <= tol
    crossDirection = 'up';
elseif f0 > 0 && abs(fEnd) <= tol
    crossDirection = 'down';
else
    return
end
if ~isRiskDirection(crossDirection, direction)
    return
end

switch method
    case 'bisection'
        [tStar, nIter, history, status] = ...
            solveBisection(f, t0, p.tEnd, tol, maxIter);
    case 'newton'
        [candidate, nIter, history, status] = ...
            solveNewtonRaphson(f, df, t0, tol, maxIter);
        if strcmp(status, 'found') && candidate >= t0 && candidate <= p.tEnd
            tStar = candidate;
        else
            tStar = NaN;
            if strcmp(status, 'found')
                status = 'bad_bracket';
            end
        end
end
end
