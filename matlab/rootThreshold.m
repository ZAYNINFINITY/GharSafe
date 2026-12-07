function [tStar, nIter, history, status] = rootThreshold(p, method, tol, maxIter)
%ROOTTHRESHOLD Find time when X(t) crosses threshold using root finding.
%
% Solves f(t) = X(t) - p.threshold = 0 (uses analytical X(t) for f and f').
%
% Inputs:
%   p       - parameter struct
%   method  - 'bisection' | 'newton'
%   tol     - stopping tolerance
%   maxIter - maximum iterations
%
% Outputs:
%   tStar   - estimated crossing time (NaN if not found)
%   nIter   - iterations performed
%   history - table/array rows: [iter, t, f(t), abs_error_or_step]
%   status  - 'found' | 'no_crossing' | 'bad_bracket' | 'derivative_zero' | 'max_iter'

% TODO: Define f(t) = analyticalX(p,t) - p.threshold.
% TODO: Define df(t) = p.S - p.k * analyticalX(p,t) (or -k*(...)).
% TODO: Check for no crossing within [0, p.tEnd] (direction-aware).
% TODO: Bisection: require sign change on [a,b]; record each iteration.
% TODO: Newton: choose safe initial guess; guard df == 0; record iterations.
% TODO: Stop when abs(f(t)) < tol or interval/step < tol or maxIter reached.
% TODO: Return status and NaN tStar when not found.

tStar = NaN; nIter = 0; history = []; status = 'max_iter';
end
