function [t, X, nSteps] = solveRK4(f, tspan, X0, h)
%SOLVERK4  Classical fourth-order Runge-Kutta method for dX/dt = f(t, X).
%
%   [t, X]        = solveRK4(f, tspan, X0, h)
%   [t, X, nSteps] = solveRK4(f, tspan, X0, h)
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
%   METHOD (four slopes per step)
%     k1 = f(t,       X)
%     k2 = f(t + h/2, X + h*k1/2)
%     k3 = f(t + h/2, X + h*k2/2)
%     k4 = f(t + h,   X + h*k3)
%     Xnext = X + h*(k1 + 2*k2 + 2*k3 + k4)/6
%
%   RK4 is fourth order, so it is much more accurate than Euler or Heun for
%   a smooth right-hand side at the same step size. Four derivative calls
%   per step is the extra cost; no iteration history is stored.
%
%   See also solveEuler, solveHeun, exactFirstOrder, solverSetup, uniformGrid.

[t, nSteps, hEff, fSafe] = solverSetup(f, tspan, X0, h);

X = zeros(size(t));   % column vector, preallocated once
X(1) = X0;

half = hEff / 2;

for i = 1:nSteps
    ti = t(i);
    k1 = fSafe(ti,        X(i));
    k2 = fSafe(ti + half, X(i) + half * k1);
    k3 = fSafe(ti + half, X(i) + half * k2);
    k4 = fSafe(ti + hEff, X(i) + hEff * k3);
    X(i+1) = X(i) + hEff * (k1 + 2*k2 + 2*k3 + k4) / 6;
end

end
