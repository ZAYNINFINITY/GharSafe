function [AUC, nIntervals] = exposure(t, X, method)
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

% TODO: Validate equal lengths and uniform spacing.
% TODO: nIntervals = numel(X) - 1.
% TODO: Trapezoidal rule: h/2 * (X1 + 2*sum(X2..Xn-1) + Xn).
% TODO: Simpson 1/3: require even nIntervals; if odd, warn and adjust
%       (e.g., use Simpson on first n-1 intervals + trapezoid on last) OR
%       return error status — choose one and document it.
% TODO: Implement with loops/sums; do NOT use built-in trapz() in implementation.
% TODO: Document units: AUC unit = p.units * p.timeUnit.

AUC = []; nIntervals = 0;
end
