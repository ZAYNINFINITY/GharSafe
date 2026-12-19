function [t, X, nSteps] = solveEuler(f, tspan, X0, h)
%SOLVEEULER  Explicit Euler method for a first-order ODE dX/dt = f(t, X).
%
%   [t, X]        = solveEuler(f, tspan, X0, h)
%   [t, X, nSteps] = solveEuler(f, tspan, X0, h)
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
%   METHOD
%     X(i+1) = X(i) + h * f(t(i), X(i))
%
%   Euler is first order: halving h roughly halves the global error. It is
%   only stable here when h is small relative to the decay time scale 1/k.
%   This is exactly why Heun and RK4 are also implemented for comparison.
%
%   See also solveHeun, solveRK4, exactFirstOrder, solverSetup, uniformGrid.

[t, nSteps, hEff, fSafe] = solverSetup(f, tspan, X0, h);

X = zeros(size(t));   % column vector, preallocated once
X(1) = X0;

for i = 1:nSteps
    slope = fSafe(t(i), X(i));
    X(i+1) = X(i) + hEff * slope;
end

end
