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

% TODO: Validate equal lengths and uniform spacing (or compute h from t).
% TODO: Forward:  dX(i) = (X(i+1)-X(i))/h, valid for i = 1..n-1.
% TODO: Backward: dX(i) = (X(i)-X(i-1))/h, valid for i = 2..n.
% TODO: Central:  dX(i) = (X(i+1)-X(i-1))/(2*h), valid for i = 2..n-1.
% TODO: Use NaN for points where formula is undefined (do not fake values).
% TODO: Return tDiff aligned with returned dX.

dX = []; tDiff = [];
end
