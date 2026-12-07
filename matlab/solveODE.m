function [t, X, nSteps] = solveODE(p, method, dt)
%SOLVEODE Solve dX/dt = S - kX using Euler, Heun, RK4, or analytical solution.
%
% Inputs:
%   p      - parameter struct (see pWater/pCO/pOil/pMedicine)
%   method - 'euler' | 'heun' | 'rk4' | 'exact'
%   dt     - time step (same unit as p.timeUnit)
%
% Outputs:
%   t      - column vector of time points
%   X      - column vector of solution values
%   nSteps - number of time steps

% TODO: Validate inputs (dt > 0, dt <= tEnd, known method).
% TODO: Build uniform grid t = 0:dt:tEnd (column vector).
% TODO: Preallocate X and set X(1) = p.X0.
% TODO: Define derivative f(x) = p.S - p.k*x (anonymous function ok).
% TODO: Euler loop:   X(i+1) = X(i) + dt*f(X(i)).
% TODO: Heun loop:    predictor + corrector average slope.
% TODO: RK4 loop:     k1..k4, then weighted average.
% TODO: Exact branch: X(t) = S/k + (X0 - S/k)*exp(-k*t); handle k == 0 case.
% TODO: Document Euler stability note (dt small relative to 1/k).
% TODO: Return nSteps = numel(t) - 1.

t = []; X = []; nSteps = 0;
end
