function verifyGharSafe(outDir)
% Run existing tests plus an end-to-end default / custom input check.
% Run this in actual MATLAB, not a browser-side numerical simulation.
setupPath;
if nargin < 1 || isempty(outDir)
    outDir = fullfile(pwd,'verification-output');
end
if ~exist(outDir,'dir'), mkdir(outDir); end

summary = runAllTests();
assert(summary.ok && summary.total >= 211, 'Existing MATLAB checks failed or are missing.');

% Default output must match the genuine previously exported snapshot.
[d,~,defaultPath] = runAllScenarios(true,[],fullfile(outDir,'default-results.json'));
referencePath = fullfile(fileparts(mfilename('fullpath')),'..','verification','reference-results.json');
assert(exist(referencePath,'file') == 2,'Previous MATLAB snapshot not found.');
reference = jsondecode(fileread(referencePath));
fresh = jsondecode(fileread(defaultPath));
reference.meta = rmfield(reference.meta,{'generatedAt','matlabVersion'});
fresh.meta = rmfield(fresh.meta,{'generatedAt','matlabVersion'});
compareValue(fresh,reference,'results');
fprintf('PASS: Default JSON matches the previous MATLAB snapshot (metadata excluded).\n');

% One changed configuration exercises both students and all six runs.
p = struct('water',pWater(),'medication',pMedicine(),'co',pCO(),'oil',pOil());
p.water.V0 = 120; p.water.Qin = 8; p.water.Qout = 11;
p.water.Vthreshold = 90; p.water.volumeDt = 0.5;
p.water.X0 = 3; p.water.k = 0.1; p.water.threshold = 1.2;
p.water.tEnd = 20; p.water.dtDefault = 0.25;

p.medication.X0 = 8; p.medication.k = 0.3; p.medication.Vd = 40;
p.medication.doseMg = 320; p.medication.threshold = 1;
p.medication.tEnd = 20; p.medication.dtDefault = 0.5;
p.medication.extraDoseTime = 5; p.medication.extraDoseMg = 320;
p.medication.extraThreshold = 9;

p.co.X0 = 2; p.co.S = 5; p.co.k = 0.04; p.co.threshold = 20;
p.co.tEnd = 40; p.co.dtDefault = 1;
p.oil.X0 = 0.95; p.oil.k = 0.025; p.oil.threshold = 0.6;
p.oil.tEnd = 40; p.oil.dtDefault = 1;

[c,~,customPath] = runAllScenarios(true,p,fullfile(outDir,'custom-results.json'));
s = c.scenarios;
v = s.water.submodels.volume;
r = s.water.submodels.chlorine;
m = s.medication.runs.normal;
e = s.medication.runs.extraDose;
co = s.co;
oil = s.oil;

closeTo(v.series.exact(end),120+(8-11)*20,1e-9,'Custom water volume end');
closeTo(v.threshold.firstRisk.time,10,1e-7,'Custom water volume crossing');
closeTo(r.series.exact(end),3*exp(-0.1*20),1e-9,'Custom chlorine end');
closeTo(r.threshold.firstRisk.time,log(3/1.2)/0.1,1e-6,'Custom chlorine crossing');
closeTo(m.series.exact(end),8*exp(-0.3*20),1e-9,'Custom medication end');
closeTo(m.threshold.firstRisk.time,log(8)/0.3,1e-6,'Custom medication crossing');
closeTo(e.series.exact(end),8*exp(-0.3*20)+8*exp(-0.3*15),1e-9,'Custom extra dose end');
closeTo(e.segments(2).Xstart-e.segments(1).Xend,8,1e-9,'Custom bolus jump');
assert(strcmp(e.threshold.firstRisk.status,'event_crossing'),'Expected extra-dose event crossing.');
closeTo(e.threshold.firstRisk.time,5,1e-9,'Custom extra dose crossing');
closeTo(co.series.exact(end),125+(2-125)*exp(-0.04*40),1e-9,'Custom CO end');
closeTo(co.threshold.firstRisk.time,-log((20-125)/(2-125))/0.04,1e-6,'Custom CO crossing');
closeTo(oil.series.exact(end),0.95*exp(-0.025*40),1e-9,'Custom oil end');
closeTo(oil.threshold.firstRisk.time,log(0.95/0.6)/0.025,1e-6,'Custom oil crossing');
closeTo(co.integration.exact,125*40+(2-125)*(1-exp(-0.04*40))/0.04,1e-8,'Custom CO integral');
closeTo(oil.integration.exact,0.95*(1-exp(-0.025*40))/0.025,1e-9,'Custom oil integral');
assert(abs(co.integration.simpson.value-co.integration.exact) < abs(co.integration.trapezoidal.value-co.integration.exact), ...
    'Custom CO Simpson comparison failed.');
assert(abs(oil.integration.simpson.value-oil.integration.exact) < abs(oil.integration.trapezoidal.value-oil.integration.exact), ...
    'Custom oil Simpson comparison failed.');
assert(v.grid.hRequested==0.5 && r.grid.hRequested==0.25 && ...
    co.grid.hRequested==1 && oil.grid.hRequested==1 && m.segments(1).hSeg==0.5, ...
    'Custom step sizes were not applied.');
assert(~isequaln(d.scenarios,c.scenarios),'Custom results must differ from defaults.');
fprintf('PASS: All custom sub-models, threshold times, dose event, integration and step sizes.\n');

% Verify direct standalone display and native figures for every scenario.
oldVisibility = get(groot,'DefaultFigureVisible');
cleanup = onCleanup(@() set(groot,'DefaultFigureVisible',oldVisibility)); %#ok<NASGU>
set(groot,'DefaultFigureVisible','off');
for name = {'water','medication','co','oil'}
    showScenario(d.scenarios.(name{1}));
    showScenario(c.scenarios.(name{1}));
end
fprintf('PASS: Default and custom command-window output and native plots.\n');
fprintf('MATLAB CHECKS PASSED.\nDefault JSON: %s\nCustom JSON: %s\n',defaultPath,customPath);
fprintf('Now run GharSafe and exercise the interactive menu itself.\n');
end

function closeTo(a,b,tol,label)
assert(isscalar(a) && isfinite(a) && abs(a-b)<=tol,'%s: expected %.12g, got %.12g.',label,b,a);
end

function compareValue(a,b,path)
% Compare all contract values, allowing only tiny floating-point differences.
assert(strcmp(class(a),class(b)) && isequal(size(a),size(b)), 'Shape/type differs: %s',path);
if isstruct(a)
    fields = sort(fieldnames(a));
    assert(isequal(fields,sort(fieldnames(b))),'Field names differ: %s',path);
    for j = 1:numel(a)
        for i = 1:numel(fields)
            name = fields{i};
            compareValue(a(j).(name),b(j).(name),[path '.' name]);
        end
    end
elseif iscell(a)
    for i = 1:numel(a)
        compareValue(a{i},b{i},sprintf('%s{%d}',path,i));
    end
elseif isnumeric(a)
    ok = (isnan(a) & isnan(b)) | abs(a-b) <= 1e-11*max(1,abs(b));
    assert(all(ok(:)),'Numerical value differs: %s',path);
else
    assert(isequaln(a,b),'Value differs: %s',path);
end
end
