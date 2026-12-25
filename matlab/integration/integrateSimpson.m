function [AUC, nIntervals, adjusted] = integrateSimpson(t, X)
% Composite Simpson 1/3: h/3*(y1+4*y2+y3).
% Drop and report one odd final interval; validate the grid first.

GRID_REL_TOL = 1e-9;

% ---- 2. validate inputs -------------------------------------------------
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

% ---- 3. enforce a strict uniform, increasing grid ----------------------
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

% ---- 4. adjust an odd interval count before integrating ----------------
m = n - 1;
adjusted = false;
if mod(m, 2) == 1
    m = m - 1;
    adjusted = true;
end

% ---- 5. sum Simpson 1/3 over each pair of intervals --------------------
% For one pair, hPair = t(i+2)-t(i) = 2*h, so hPair/6 = h/3.
AUC = 0;
for i = 1:2:m
    hPair = t(i + 2) - t(i);
    AUC = AUC + (hPair / 6) * (X(i) + 4 * X(i + 1) + X(i + 2));
end
nIntervals = m;
end
