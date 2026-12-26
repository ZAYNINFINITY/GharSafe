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
%   Relative and percentage errors are NaN where the reference is zero.

% calculateError is the shared element-wise implementation used by the
% scenario modules, including scalar expansion and the zero-reference rule.
[Ea, Er, Ep] = calculateError(num, ref);
end
