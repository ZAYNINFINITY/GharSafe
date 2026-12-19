function [AUC, nIntervals, adjusted] = integrateSimpson(t, X)
%INTEGRATESIMPSON  Composite Simpson 1/3 rule on a strict uniform grid.
%
%   [AUC, nIntervals, adjusted] = integrateSimpson(t, X)
%
%   Contract v2.1, section 3 and section 11.6: integration rejects non-uniform
%   input vectors, and an odd interval count is adjusted to an even count.
%   Base MATLAB loops only: no trapz, no toolboxes.
%
%   INPUTS
%     t   real numeric vector, strictly increasing and uniformly spaced
%     X   real numeric vector with the same number of elements as t
%
%   OUTPUTS
%     AUC         area under X(t) over the intervals actually used
%     nIntervals  even interval count actually used
%     adjusted    true when the final odd interval was dropped
%
%   CHOICE FOR AN ODD COUNT: when numel(t)-1 is odd, the last interval is
%   dropped so Simpson 1/3 still applies to an even number of intervals.
%   `adjusted = true` reports that honestly; the UI shows the matching badge.
%   With fewer than three points Simpson cannot run at all, so it errors.
%
%   ERRORS
%     GharSafe:invalidInput      wrong type, wrong length, < 3 points,
%                                non-finite values, or t not increasing
%     GharSafe:nonUniformGrid    spacing differs from the uniform step
%
%   See also integrateTrapezoidal, uniformGrid.

% ---- 1. named tolerance -------------------------------------------------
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
