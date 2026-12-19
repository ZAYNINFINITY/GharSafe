function results = runModule(p)
%RUNMODULE Run the full numerical pipeline for one GharSafe module.
%
% Input:
%   p - parameter struct from pWater/pCO/pOil/pMedicine
%
% Output:
%   results - struct containing tables/arrays for export and display
%
% Pipeline:
%   1) Solve ODE (Euler, Heun, RK4, exact)
%   2) Compare numerical vs analytical (error metrics)
%   3) Differentiate (forward/backward/central)
%   4) Integrate exposure/AUC (trapezoid/simpson)
%   5) Find threshold crossing (bisection/newton)
%   6) Print tables and plot figures

results = struct();
if ~isstruct(p) || ~isscalar(p)
    error('GharSafe:invalidParameter', 'p must be a scalar parameter struct.');
end
if ~isfield(p,'name')
    error('GharSafe:invalidParameter', 'p.name is required.');
end

if isfield(p,'symbol') && strcmp(p.symbol,'CO')
    h = p.dtDefault;
    results = coOilScenario(p, h);
elseif isfield(p,'symbol') && strcmp(p.symbol,'Q')
    h = p.dtDefault;
    results = coOilScenario(p, h);
elseif contains(p.name,'Water')
    results = struct();
    results.volume = waterVolume(struct('V0',p.V0,'Qin',p.Qin,'Qout',p.Qout, ...
        'Vthreshold',p.Vthreshold,'t0',p.t0,'t1',p.tEnd,'direction','below'),p.volumeDt);
    results.chlorine = waterChlorine(struct('R0',p.X0,'k',p.k, ...
        'Rthreshold',p.threshold,'t0',p.t0,'t1',p.tEnd,'direction',p.direction),p.dtDefault);
elseif contains(p.name,'Medicine')
    results.normal = medicationDose(struct('C0',p.X0,'k',p.k,'Vd',p.Vd, ...
        'threshold',p.threshold,'t0',p.t0,'t1',p.tEnd, ...
        'direction',p.direction,'doseMg',p.doseMg),p.dtDefault);
else
    error('GharSafe:invalidParameter', 'Unsupported module: %s', p.name);
end
results.module = p.name;

if isstruct(results) && isfield(results,'series') && isfield(results,'threshold')
    fprintf('\n%s\n', p.name);
    fprintf('Initial state: %s\n', results.threshold.initial.state);
    fprintf('First risk: %s', results.threshold.firstRisk.status);
    if isfinite(results.threshold.firstRisk.time)
        fprintf(' at t = %.6g %s', results.threshold.firstRisk.time, p.timeUnit);
    end
    fprintf('\n');
    fprintf('Exact integral: %.6g %s-%s\n', results.integration.exact, p.units, p.timeUnit);

    figure('Name',p.name);
    plot(results.series.t,results.series.exact,'k-','LineWidth',1.5); hold on;
    plot(results.series.t,results.series.euler,'--');
    plot(results.series.t,results.series.heun,':');
    plot(results.series.t,results.series.rk4,'-.');
    yline(p.threshold,'r--','Threshold');
    xlabel(['Time (' p.timeUnit ')']);
    ylabel([p.units ' / quality']);
    title(p.name);
    legend('Exact','Euler','Heun','RK4','Threshold','Location','best');
    grid on;
elseif isfield(results,'volume') && isfield(results,'chlorine')
    fprintf('\n%s\n', p.name);
    printRunSummary('Tank volume', results.volume, 'tank units', p.timeUnit);
    printRunSummary('Chlorine', results.chlorine, p.units, p.timeUnit);
elseif isfield(results,'normal')
    fprintf('\n%s\n', p.name);
    printRunSummary('Medication concentration', results.normal, p.units, p.timeUnit);
end
end

function printRunSummary(label, result, valueUnits, timeUnits)
fprintf('%s: initial state %s; first risk %s', ...
    label, result.threshold.initial.state, result.threshold.firstRisk.status);
riskTime = result.threshold.firstRisk.time;
if isnumeric(riskTime) && isscalar(riskTime) && isfinite(riskTime)
    fprintf(' at t = %.6g %s', riskTime, timeUnits);
end
fprintf('; final exact value %.6g %s\n', result.series.exact(end), valueUnits);
end
