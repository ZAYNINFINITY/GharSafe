function out = waterChlorine(p, h)
%WATERCHLORINE  Water chlorine submodel: dR/dt = -k*R.
%
%   out = waterChlorine(p, h)
%
%   INPUTS
%     p : scalar struct with finite real scalars
%           R0         initial free-chlorine concentration at t0
%           k          decay rate (must be >= 0 for a decay model)
%           Rthreshold reference concentration for the risk predicate
%           t0, t1     simulation window, t1 > t0
%         optional
%           direction  'below' (default, low chlorine is bad) or 'above'
%     h : requested step; must divide (t1-t0) exactly (uniformGrid policy)
%
%   OUTPUT (struct)
%     t        column time vector
%     series   .euler .heun .rk4 .exact  (column vectors, same length as t)
%     errors   .euler .heun .rk4         (errorSummary structs vs exact)
%     grid     .hRequested .hEffective .steps
%     crossing analytic, honest crossing information (kept for existing checks)
%     threshold contract threshold block (Step 5b / resolveThreshold)
%     params   validated inputs actually used

q = readWaterParams(p, {'R0', 'k', 'Rthreshold', 't0', 't1'});

if q.R0 <= 0 || q.Rthreshold <= 0
    error('GharSafe:invalidParameter', ...
        'R0 and Rthreshold must be positive concentrations.');
end
if q.k < 0
    error('GharSafe:invalidParameter', ...
        'k must be >= 0 for the chlorine decay model.');
end

f = @(t, R) -q.k * R;
tspan = [q.t0 q.t1];

[tEuler, Xe, nSteps] = solveEuler(f, tspan, q.R0, h);
[tHeun,  Xh]         = solveHeun(f, tspan, q.R0, h);
[tRk4,   Xr]         = solveRK4(f, tspan, q.R0, h);

if ~isequal(tEuler, tHeun) || ~isequal(tEuler, tRk4)
    error('GharSafe:gridMismatch', 'Chlorine solvers returned different grids.');
end
t = tEuler;

Rexact = exactFirstOrder(t - q.t0, 0, q.k, q.R0);

out = struct();
out.t = t;
out.series = struct('euler', Xe, 'heun', Xh, 'rk4', Xr, 'exact', Rexact);
out.errors = struct( ...
    'euler', errorSummary(Xe, Rexact), ...
    'heun',  errorSummary(Xh, Rexact), ...
    'rk4',   errorSummary(Xr, Rexact));
hEff = (q.t1 - q.t0) / nSteps;
out.grid = struct('hRequested', h, ...
    'hEffective', hEff, ...
    'steps', nSteps);

cross = struct();
cross.initialState = classifyInitial(q.R0, q.Rthreshold, q.direction);
cross.initialRisk  = ~strcmp(cross.initialState, 'safe');
cross.occurred     = false;
cross.tStar        = NaN;
cross.direction    = '';
cross.method       = 'analytic';
cross.note = 'Closed-form crossing from the exact solution; no root finder used in this step.';

if q.k > 0 && q.R0 ~= q.Rthreshold
    tRel = -log(q.Rthreshold / q.R0) / q.k;
    if tRel > 0 && tRel <= (q.t1 - q.t0)
        cross.occurred = true;
        cross.tStar = q.t0 + tRel;
        if q.Rthreshold < q.R0
            cross.direction = 'down';
        else
            cross.direction = 'up';
        end
    end
end

out.crossing = cross;

% Contract threshold block (Step 5b): uses root finders, not just analytic.
fCross = @(tt) q.R0 * exp(-q.k * (tt - q.t0)) - q.Rthreshold;
dfCross = @(tt) -q.k * q.R0 * exp(-q.k * (tt - q.t0));
out.threshold = resolveThreshold(fCross, dfCross, q.t0, q.t1, hEff, q.Rthreshold, q.direction, q.R0);

out.params = q;

end
