function out = coOilScenario(p, h)
%COOILSCENARIO Contract-shaped CO or Cooking Oil integration scenario.
%
%   out = coOilScenario(p, h)
%   p comes from pCO or pOil.

q = readCoOilParams(p);
tspan = [0 q.tEnd];
f = @(t, X) q.S - q.k * X;

[tEuler, XE, nSteps] = solveEuler(f, tspan, q.X0, h);
[tHeun, XH] = solveHeun(f, tspan, q.X0, h);
[tRk4, XR] = solveRK4(f, tspan, q.X0, h);
if ~isequal(tEuler, tHeun) || ~isequal(tEuler, tRk4)
    error('GharSafe:gridMismatch', 'CO/Oil solvers returned different grids.');
end
t = tEuler;
Xexact = exactFirstOrder(t, q.S, q.k, q.X0);

integralExact = exactFirstOrderIntegral(q.tEnd, q.S, q.k, q.X0);
[trapValue, trapIntervals] = integrateTrapezoidal(t, Xexact);
[simpValue, simpIntervals, adjusted] = integrateSimpson(t, Xexact);

out = struct();
out.id = q.id;
out.name = q.name;
out.student = 'Student 2';
out.model = q.model;
out.params = struct('X0', q.X0, 'S', q.S, 'k', q.k, 'threshold', q.threshold);
out.units = struct('state', q.units, 'time', q.timeUnit);
out.series = struct('t', t, 'exact', Xexact, 'euler', XE, 'heun', XH, 'rk4', XR);
out.grid = struct('hRequested', h, 'hEffective', (q.tEnd - 0) / nSteps, 'steps', nSteps);
out.integration = struct(...
    'exact', integralExact, ...
    'trapezoidal', struct('value', trapValue, 'nIntervals', trapIntervals), ...
    'simpson', struct('value', simpValue, 'nIntervals', simpIntervals, 'adjusted', adjusted));
out.errors = struct(...
    'trapezoidal', errorSummary(trapValue, integralExact), ...
    'simpson', errorSummary(simpValue, integralExact));

fCross = @(tt) exactFirstOrder(tt, q.S, q.k, q.X0) - q.threshold;
dfCross = @(tt) q.S - q.k * exactFirstOrder(tt, q.S, q.k, q.X0);
out.threshold = resolveThreshold(fCross, dfCross, 0, q.tEnd, out.grid.hEffective, ...
    q.threshold, q.direction, q.X0);
out.assumptions = { ...
    'Illustrative semester-project parameters only.', ...
    q.model};
out.limitations = { ...
    'No real-world source, alarm limit, or oil-quality laboratory limit is claimed.', ...
    'Constant generation/degradation and simplified numerical models are assumed.'};
if strcmp(q.id, 'co')
    out.interpretation = 'Illustrative CO result; use only to explain the numerical model.';
else
    out.interpretation = 'Illustrative cooking-oil quality result; use only to explain the numerical model.';
end
end

function q = readCoOilParams(p)
if ~isstruct(p) || ~isscalar(p)
    error('GharSafe:invalidParameter', 'Parameters must be a scalar struct.');
end
names = {'name', 'symbol', 'units', 'timeUnit', 'X0', 'S', 'k', 'threshold', 'direction', 'tEnd', 'dtDefault'};
for i = 1:numel(names)
    if ~isfield(p, names{i})
        error('GharSafe:invalidParameter', 'Missing required parameter ''%s''.', names{i});
    end
end
for i = {'X0', 'S', 'k', 'threshold', 'tEnd', 'dtDefault'}
    name = i{1};
    v = p.(name);
    if ~isnumeric(v) || ~isreal(v) || ~isscalar(v) || ~isfinite(v)
        error('GharSafe:invalidParameter', 'Parameter ''%s'' must be finite real scalar.', name);
    end
end
if p.k < 0 || p.threshold < 0 || p.tEnd <= 0
    error('GharSafe:invalidParameter', 'k and threshold must be non-negative and tEnd must be positive.');
end
if ~ismember(p.direction, {'below', 'above'})
    error('GharSafe:invalidParameter', 'direction must be ''below'' or ''above''.');
end

q.X0 = p.X0; q.S = p.S; q.k = p.k; q.threshold = p.threshold;
q.tEnd = p.tEnd; q.direction = p.direction;
q.name = p.name; q.units = p.units; q.timeUnit = p.timeUnit;
if strcmp(p.symbol, 'CO')
    q.id = 'co';
    q.model = 'dC/dt = S - k*C, constant generation and ventilation/removal';
else
    q.id = 'oil';
    q.model = 'dQ/dt = -k*Q (S = 0), illustrative quality decay';
end
end
