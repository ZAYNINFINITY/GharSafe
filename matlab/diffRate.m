function [dX, tDiff] = diffRate(t, X, method)
%DIFFRATE Numerical derivative of X with respect to t.
%
% Inputs:
%   t      - time vector (uniform spacing assumed)
%   X      - value vector
%   method - 'forward' | 'backward' | 'central'
%
% Outputs:
%   dX    - derivative estimate vector
%   tDiff - time points corresponding to dX

if nargin ~= 3 || ~isnumeric(t) || ~isreal(t) || ~isvector(t) || ...
        ~isnumeric(X) || ~isreal(X) || ~isvector(X)
    error('GharSafe:invalidInput', 't and X must be real numeric vectors.');
end
t = t(:);
X = X(:);
if numel(t) ~= numel(X) || numel(t) < 2 || ...
        any(~isfinite(t)) || any(~isfinite(X))
    error('GharSafe:invalidInput', ...
        't and X must have equal lengths, at least two points, and finite values.');
end
if ~ischar(method) && ~(isstring(method) && isscalar(method))
    error('GharSafe:invalidInput', 'method must be forward, backward, or central.');
end
method = lower(strtrim(char(method)));

spacing = diff(t);
h = spacing(1);
gridTolerance = 1e-9 * max(1, abs(h));
if ~isfinite(h) || h <= 0 || any(~isfinite(spacing)) || ...
        any(abs(spacing - h) > gridTolerance)
    error('GharSafe:nonUniformGrid', 't must be strictly increasing and uniformly spaced.');
end
if strcmp(method, 'central') && numel(t) < 3
    error('GharSafe:invalidInput', 'The central difference needs at least three points.');
end
if ~any(strcmp(method, {'forward','backward','central'}))
    error('GharSafe:invalidInput', 'method must be forward, backward, or central.');
end

dX = nan(size(t));
switch method
    case 'forward'
        for i = 1:(numel(t) - 1)
            dX(i) = (X(i + 1) - X(i)) / h;
        end
    case 'backward'
        for i = 2:numel(t)
            dX(i) = (X(i) - X(i - 1)) / h;
        end
    case 'central'
        for i = 2:(numel(t) - 1)
            dX(i) = (X(i + 1) - X(i - 1)) / (2 * h);
        end
end
tDiff = t;
end
