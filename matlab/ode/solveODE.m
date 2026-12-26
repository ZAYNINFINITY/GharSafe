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

if nargin ~= 3 || ~isstruct(p) || ~isscalar(p)
    error('GharSafe:invalidParameter', 'p must be a scalar parameter struct.');
end
required = {'X0','S','k','tEnd'};
for i = 1:numel(required)
    name = required{i};
    if ~isfield(p, name) || ~isnumeric(p.(name)) || ~isreal(p.(name)) || ...
            ~isscalar(p.(name)) || ~isfinite(p.(name))
        error('GharSafe:invalidParameter', ...
            'p.%s must be a finite real scalar.', name);
    end
end
if p.k < 0
    error('GharSafe:invalidParameter', 'p.k must be non-negative.');
end
if isfield(p, 't0')
    t0 = p.t0;
else
    t0 = 0;
end
if ~isnumeric(t0) || ~isreal(t0) || ~isscalar(t0) || ~isfinite(t0)
    error('GharSafe:invalidParameter', 'p.t0 must be a finite real scalar.');
end
if ~ischar(method) && ~(isstring(method) && isscalar(method))
    error('GharSafe:invalidMethod', 'method must be euler, heun, rk4, or exact.');
end
method = lower(strtrim(char(method)));

f = @(time, value) p.S - p.k * value;
tspan = [t0, p.tEnd];
switch method
    case 'euler'
        [t, X, nSteps] = solveEuler(f, tspan, p.X0, dt);
    case 'heun'
        [t, X, nSteps] = solveHeun(f, tspan, p.X0, dt);
    case 'rk4'
        [t, X, nSteps] = solveRK4(f, tspan, p.X0, dt);
    case 'exact'
        [t, nSteps] = uniformGrid(t0, p.tEnd, dt);
        X = exactFirstOrder(t - t0, p.S, p.k, p.X0);
    otherwise
        error('GharSafe:invalidMethod', ...
            'Unknown method "%s". Use euler, heun, rk4, or exact.', method);
end
end
