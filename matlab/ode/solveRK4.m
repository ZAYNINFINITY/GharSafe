function [t, X, nSteps] = solveRK4(f, tspan, X0, h)
% Classical RK4: four slopes and a weighted average.

[t, nSteps, hEff, fSafe] = solverSetup(f, tspan, X0, h);

X = zeros(size(t));   % column vector, preallocated once
X(1) = X0;

for i = 1:nSteps
    k1 = fSafe(t(i), X(i));
    k2 = fSafe(t(i) + hEff/2, X(i) + (hEff/2)*k1);
    k3 = fSafe(t(i) + hEff/2, X(i) + (hEff/2)*k2);
    k4 = fSafe(t(i) + hEff, X(i) + hEff*k3);
    X(i+1) = X(i) + hEff * (k1 + 2*k2 + 2*k3 + k4) / 6;
end

end
