function [t, X, nSteps] = solveEuler(f, tspan, X0, h)
% Euler method: X(i+1) = X(i) + h*f(t(i), X(i)).

[t, nSteps, hEff, fSafe] = solverSetup(f, tspan, X0, h);

X = zeros(size(t));
X(1) = X0;

for i = 1:nSteps
    X(i+1) = X(i) + hEff * fSafe(t(i), X(i));
end

end
