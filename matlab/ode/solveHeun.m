function [t, X, nSteps] = solveHeun(f, tspan, X0, h)
%SOLVEHEUN  Explicit Heun method (improved Euler / RK2) for dX/dt = f(t, X).
%
%   [t, X]        = solveHeun(f, tspan, X0, h)
%   [t, X, nSteps] = solveHeun(f, tspan, X0, h)
%
%   INPUTS
%     f      : function handle f(t, X) -> finite real scalar derivative
%     tspan  : two-element finite real vector [t0 t1] (row or column accepted)
%     X0     : finite real scalar at t0
%     h      : requested step; must divide the span exactly (uniformGrid)
%
%   OUTPUTS
%     t      : column vector of time points
%     X      : column vector of solution values, same length as t
%     nSteps : number of intervals, numel(t) - 1
%
%   METHOD (predictor / corrector)
%     predictor = X(i) + h * f(t(i), X(i))
%     X(i+1)    = X(i) + h * ( f(t(i), X(i)) + f(t(i)+h, predictor) ) / 2
%
%   Heun is second order: it averages the slope at the start and the
%   predicted slope at the end of the step. It is more accurate than Euler
%   for the same h, and cheaper than RK4 (two derivative calls per step).
%
%   See also solveEuler, solveRK4, exactFirstOrder, solverSetup, uniformGrid.

[t, nSteps, hEff, fSafe] = solverSetup(f, tspan, X0, h);

X = zeros(size(t));   % column vector, preallocated once
X(1) = X0;

for i = 1:nSteps
    k1 = fSafe(t(i), X(i));                         % slope at the start
    predictor = X(i) + hEff * k1;                   % Euler guess for the end
    k2 = fSafe(t(i) + hEff, predictor);             % slope at the predicted end
    X(i+1) = X(i) + hEff * (k1 + k2) / 2;           % average the two slopes
end

end
