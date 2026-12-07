function [Ea, Er, Ep] = errorMetrics(num, ref)
%ERRORMETRICS Absolute, relative and percentage error.
%
% Inputs:
%   num - numerical value(s)
%   ref - reference/analytical value(s)
%
% Outputs:
%   Ea - absolute error  |num - ref|
%   Er - relative error  Ea / |ref|      (NaN/Inf guarded)
%   Ep - percentage error Er * 100

% TODO: Support scalar and vector inputs (element-wise).
% TODO: Guard ref == 0 (set Er/Ep to NaN and document).
% TODO: Return values suitable for table display.

Ea = []; Er = []; Ep = [];
end

function order = observedOrder(dtVec, errVec)
%OBSERVEDORDER Estimate convergence order from log-log slope.
%
% Inputs:
%   dtVec  - vector of step sizes
%   errVec - vector of corresponding errors
%
% Output:
%   order - estimated slope of log(err) vs log(dt), NaN if insufficient

% TODO: Need at least 2 positive dt/error points.
% TODO: Use polyfit on log10(dtVec) vs log10(errVec) (base MATLAB).
% TODO: Return NaN with warning if data is insufficient or non-positive.

order = NaN;
end
