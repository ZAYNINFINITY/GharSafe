function [t, X, nSteps] = solveHeun(f, tspan, X0, h)
% Heun method: average of the slope at the start and the predicted end.

[t, nSteps, hEff, fSafe] = solverSetup(f, tspan, X0, h);

X = zeros(size(t));
X(1) = X0;

for i = 1:nSteps
    k1 = fSafe(t(i), X(i));
    predictor = X(i) + hEff * k1;
    k2 = fSafe(t(i) + hEff, predictor);
    X(i+1) = X(i) + hEff * (k1 + k2) / 2;
end

end
