function [t, X, nSteps] = solveHeun(f, tspan, X0, h)
% Heun (improved Euler/RK2): average of two slopes.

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
