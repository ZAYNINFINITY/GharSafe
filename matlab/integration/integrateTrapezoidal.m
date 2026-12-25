function [AUC, nIntervals] = integrateTrapezoidal(t, X)
% Composite trapezoidal rule: each area = h*(y1+y2)/2.
% Validate the grid before summing actual interval widths.

GRID_REL_TOL = 1e-9;

% ---- 2. validate inputs -------------------------------------------------
if nargin < 2
    error('GharSafe:invalidInput', 'integrateTrapezoidal needs t and X.');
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
if n < 2
    error('GharSafe:invalidInput', 'At least two points are needed for one interval.');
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

% ---- 4. sum trapezoid areas with a simple loop -------------------------
AUC = 0;
for i = 1:(n - 1)
    AUC = AUC + 0.5 * spacing(i) * (X(i) + X(i + 1));
end
nIntervals = n - 1;
end
