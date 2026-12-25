function [t, X, nSteps] = solveEuler(f, tspan, X0, h)
% Euler: one slope per step; first-order ODE.

[t, nSteps, hEff, fSafe] = solverSetup(f, tspan, X0, h);

X = zeros(size(t));   % column vector, preallocated once
X(1) = X0;

for i = 1:nSteps
    X(i+1) = X(i) + hEff * fSafe(t(i), X(i));
end

end
