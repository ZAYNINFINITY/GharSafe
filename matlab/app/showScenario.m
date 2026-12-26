function showScenario(s,p)
% Print MATLAB results and plot the already-computed time series.
% Accepts either the export scenario or a direct runModule result.
if nargin == 2
    if isfield(s,'volume')
        showRun('Water Volume',s.volume,'tank units',p.timeUnit);
        showRun('Water Chlorine Decay',s.chlorine,p.units,p.timeUnit);
    elseif isfield(s,'normal')
        showRun('Medication - Normal Dose',s.normal,p.units,p.timeUnit);
        if isfield(s,'extraDose')
            showRun('Medication - Extra Dose',s.extraDose,p.units,p.timeUnit);
        end
    else
        showRun(p.name,s,p.units,p.timeUnit);
    end
elseif isfield(s,'submodels')
    v = s.submodels.volume;
    c = s.submodels.chlorine;
    showRun('Water Volume',v,v.units.state,v.units.time);
    showRun('Water Chlorine Decay',c,c.units.state,c.units.time);
elseif isfield(s,'runs')
    showRun('Medication - Normal Dose',s.runs.normal,s.units.concentration,s.units.time);
    showRun('Medication - Extra Dose',s.runs.extraDose,s.units.concentration,s.units.time);
else
    showRun(s.name,s,s.units.state,s.units.time);
end
end

function showRun(name,r,units,timeUnit)
series = r.series;
if isfield(series,'t'), t = series.t; else, t = r.t; end
fprintf('\n--- %s ---\n',name);
fprintf('Initial value: %.6g %s | Threshold: %.6g (%s)\n', ...
    series.exact(1),units,r.threshold.threshold,r.threshold.direction);
fprintf('Initial state: %s | First risk: %s\n',r.threshold.initial.state,r.threshold.firstRisk.status);
riskTime = r.threshold.firstRisk.time;
if ~isempty(riskTime) && isfinite(riskTime)
    fprintf('First-risk time: %.8g %s\n',riskTime,timeUnit);
end
cross = r.threshold.future.continuous;
if strcmp(cross.status,'found')
    fprintf('Continuous crossing: %.8g %s\n',cross.tStar,timeUnit);
end
fprintf('Bisection: %s, iterations %s, residual %s\n',cross.bisection.status, ...
    mat2str(cross.bisection.iterations),mat2str(cross.bisection.residual));
fprintf('Newton-Raphson: %s, iterations %s, residual %s\n',cross.newton.status, ...
    mat2str(cross.newton.iterations),mat2str(cross.newton.residual));
fprintf('Final values: Exact %.8g, Euler %.8g, Heun %.8g, RK4 %.8g\n', ...
    series.exact(end),series.euler(end),series.heun(end),series.rk4(end));

if isfield(r,'integration')
    a = r.integration;
    fprintf('Exact integral: %.8g %s*%s\n',a.exact,units,timeUnit);
    fprintf('Trapezoidal: %.8g (%d intervals)\n',a.trapezoidal.value,a.trapezoidal.nIntervals);
    fprintf('Simpson 1/3: %.8g (%d intervals; odd interval dropped: %d)\n', ...
        a.simpson.value,a.simpson.nIntervals,a.simpson.adjusted);
end
methods = fieldnames(r.errors);
fprintf('Method errors (relative error is a ratio; NaN means undefined):\n');
for i = 1:numel(methods)
    e = r.errors.(methods{i});
    fprintf('%s: max absolute %.6g, max relative %.6g, RMS %.6g\n', ...
        methods{i},e.maxAbsErr,e.maxRelErr,e.rmsErr);
end
if isfield(r,'doses')
    for i = 1:numel(r.doses)
        d = r.doses(i);
        fprintf('Illustrative dose event at %.6g: %.6g mg, delta C %.6g mg/L\n', ...
            d.time,d.amountMg,d.deltaC);
    end
    if numel(r.segments) > 1
        fprintf('Extra-dose jump: %.6g -> %.6g mg/L at %.6g h\n', ...
            r.segments(1).Xend,r.segments(2).Xstart,r.segments(2).t0);
    end
end

T = table(t(:),series.exact(:),series.euler(:),series.heun(:),series.rk4(:), ...
    'VariableNames',{'Time','Exact','Euler','Heun','RK4'});
if height(T) > 24
    fprintf('First and last 12 time steps (full result in the plot and JSON).\n');
    disp(T([1:12,height(T)-11:height(T)],:));
else
    disp(T);
end
figure('Name',name);
% The JSON grid is strictly increasing. For the native plot only, insert
% the stored post-dose value at the event time to show the vertical jump.
pt = t(:);
if isfield(r,'segments') && numel(r.segments) > 1
    eventTime = r.segments(2).t0;
    j = find(pt == eventTime,1);
    if ~isempty(j)
        pt = [pt(1:j); eventTime; pt(j+1:end)];
        for method = {'exact','euler','heun','rk4'}
            v = series.(method{1});
            v = v(:);
            series.(method{1}) = [v(1:j); r.segments(2).Xstart; v(j+1:end)];
        end
    end
end
plot(pt,series.exact,'k-','LineWidth',1.5); hold on;
plot(pt,series.euler,'--',pt,series.heun,':',pt,series.rk4,'-.');
yline(r.threshold.threshold,'r--','Threshold');
xlabel(['Time (' timeUnit ')']); ylabel(units); title(name);
legend('Exact','Euler','Heun','RK4','Threshold','Location','best');
grid on;
end
