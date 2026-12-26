function [AUC, nIntervals, adjusted] = integrateSimpson(t, X)
% Simpson 1/3 rule: h/3*(y1+4*y2+y3). An odd last interval is dropped and reported.

GRID_REL_TOL = 1e-9;

% check the inputs
if nargin < 2
    error('GharSafe:invalidInput', 'integrateSimpson needs t and X.');
end
if ~isnumeric(t) || ~isreal(t) || ~isvector(t) || ...
   ~isnumeric(X) || ~isreal(X) || ~isvector(X)
    error('GharSafe:invalidInput', 't and X must be real numeric vectors.');
end

t = t(:);
X = X(:);
if numel(t) ~= numel(X)
    error('GharSafe:invalidInput', 't and X must have the same number of elements.');
end
n = numel(t);
if n < 3
    error('GharSafe:invalidInput', 'Simpson 1/3 needs at least three points (two intervals).');
end
if any(~isfinite(t)) || any(~isfinite(X))
    error('GharSafe:invalidInput', 't and X must contain only finite values.');
end

% check the grid is uniform and increasing
spacing = diff(t);
h = (t(end) - t(1)) / (n - 1);
if h <= 0
    error('GharSafe:nonUniformGrid', 't must be strictly increasing.');
end
gridTol = GRID_REL_TOL * max(1, abs(h));
if max(abs(spacing - h)) > gridTol
    error('GharSafe:nonUniformGrid', ...
        't must be uniformly spaced (max deviation %.3g exceeds %.3g).', ...
        max(abs(spacing - h)), gridTol);
end

% drop the last interval if the count is odd
m = n - 1;
adjusted = false;
if mod(m, 2) == 1
    m = m - 1;
    adjusted = true;
end

% add Simpson area for each pair of intervals (hPair/6 = h/3)
AUC = 0;
for i = 1:2:m
    hPair = t(i + 2) - t(i);
    AUC = AUC + (hPair / 6) * (X(i) + 4 * X(i + 1) + X(i + 2));
end
nIntervals = m;
end
