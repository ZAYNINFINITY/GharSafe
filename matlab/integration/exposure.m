function [AUC, nIntervals, adjusted] = exposure(t, X, method)
% Area under X(t) by method 'trapz' or 'simpson'. adjusted is true when Simpson drops the last interval.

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
