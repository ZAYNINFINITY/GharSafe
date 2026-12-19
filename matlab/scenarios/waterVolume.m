function out = waterVolume(p, h)
%WATERVOLUME  Water-tank volume submodel: dV/dt = Qin - Qout.
%
%   out = waterVolume(p, h)
%
%   INPUTS
%     p : scalar struct with finite real scalars
%           V0         initial volume at t0
%           Qin        inflow rate (volume / time)
%           Qout       outflow rate (volume / time)
%           Vthreshold reference volume for the risk predicate
%           t0, t1     simulation window, t1 > t0
%         optional
%           direction  'below' (default, low volume is bad) or 'above'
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

q = readWaterParams(p, {'V0', 'Qin', 'Qout', 'Vthreshold', 't0', 't1'});

rate = q.Qin - q.Qout;
f = @(t, V) rate;              % constant derivative; t is intentionally unused
tspan = [q.t0 q.t1];

[tEuler, Xe, nSteps] = solveEuler(f, tspan, q.V0, h);
[tHeun,  Xh]         = solveHeun(f, tspan, q.V0, h);
[tRk4,   Xr]         = solveRK4(f, tspan, q.V0, h);

% The three solvers share one validation/grid boundary. Assert it rather
% than assume it, so a future edit cannot silently misalign the series.
if ~isequal(tEuler, tHeun) || ~isequal(tEuler, tRk4)
    error('GharSafe:gridMismatch', 'Water solvers returned different grids.');
end
t = tEuler;

Vexact = exactFirstOrder(t - q.t0, rate, 0, q.V0);

out = struct();
out.t = t;
out.series = struct('euler', Xe, 'heun', Xh, 'rk4', Xr, 'exact', Vexact);
out.errors = struct( ...
    'euler', errorSummary(Xe, Vexact), ...
    'heun',  errorSummary(Xh, Vexact), ...
    'rk4',   errorSummary(Xr, Vexact));
hEff = (q.t1 - q.t0) / nSteps;
out.grid = struct('hRequested', h, ...
    'hEffective', hEff, ...
    'steps', nSteps);

cross = struct();
cross.initialState = classifyInitial(q.V0, q.Vthreshold, q.direction);
cross.initialRisk  = ~strcmp(cross.initialState, 'safe');
cross.occurred     = false;
cross.tStar        = NaN;      % NaN = no crossing; never a made-up number
cross.direction    = '';       % '' when no crossing is recorded
cross.method       = 'analytic';
cross.note = 'Closed-form crossing from the exact solution; no root finder used in this step.';

if rate ~= 0
    tRel = (q.Vthreshold - q.V0) / rate;
    if tRel > 0 && tRel <= (q.t1 - q.t0)
        cross.occurred = true;
        cross.tStar = q.t0 + tRel;
        if rate > 0
            cross.direction = 'up';
        else
            cross.direction = 'down';
        end
    end
end

out.crossing = cross;

% Contract threshold block (Step 5b): uses root finders, not just analytic.
fCross = @(tt) (q.V0 + rate * (tt - q.t0)) - q.Vthreshold;
dfCross = @(tt) rate;
out.threshold = resolveThreshold(fCross, dfCross, q.t0, q.t1, hEff, q.Vthreshold, q.direction, q.V0);

out.params = q;

end
