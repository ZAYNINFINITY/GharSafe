function [AUC, nIntervals, adjusted] = exposure(t, X, method)
%EXPOSURE Compute cumulative exposure (area under X(t)) numerically.
%
% Inputs:
%   t      - time vector (uniform spacing assumed)
%   X      - value vector
%   method - 'trapz' | 'simpson'
%
% Outputs:
%   AUC        - estimated area under curve
%   nIntervals - number of intervals used
%   adjusted   - true when Simpson's rule drops the final odd interval

if nargin ~= 3 || ~ischar(method) && ~(isstring(method) && isscalar(method))
    error('GharSafe:invalidInput', 'exposure needs t, X, and a supported method.');
end
method = lower(strtrim(char(method)));
adjusted = false;
switch method
    case {'trapz','trapezoidal'}
        [AUC, nIntervals] = integrateTrapezoidal(t, X);
    case 'simpson'
        [AUC, nIntervals, adjusted] = integrateSimpson(t, X);
    otherwise
        error('GharSafe:invalidInput', ...
            'Unknown method "%s". Use trapz, trapezoidal, or simpson.', method);
end
end
