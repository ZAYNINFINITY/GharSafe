function [resultsAll, paramConfig] = assembleResults(config)
%ASSEMBLERESULTS Build genuine MATLAB-computed four-scenario contract output.
%
% All values below are explicitly illustrative semester-project parameters.
% The scenarios are genuinely solved in MATLAB and exported with status sample.

if nargin < 1
    config = struct('water',pWater(),'medication',pMedicine(), ...
        'co',pCO(),'oil',pOil());
end

waterRun = runModule(config.water);
vol = waterRun.volume;
vol = contractWaterSubmodel(vol, 'dV/dt = Qin - Qout', ...
    struct('state','tank units','time','h'), vol.params.direction, ...
    {'Illustrative tank parameters only.'}, ...
    {'No cited tank inflow, volume, or safety threshold.'}, ...
    'Illustrative volume result for explaining tank balance.');

chlorine = waterRun.chlorine;
chlorine = contractWaterSubmodel(chlorine, 'dR/dt = -kR', ...
    struct('state','mg/L','time','h'), chlorine.params.direction, ...
    {'Illustrative free-chlorine decay parameters only.'}, ...
    {'No cited water-quality source or real-world safety claim.'}, ...
    'Illustrative chlorine-decay result for explaining first-order decay.');

water = struct('id','water','name','Water','student','Student 1', ...
    'submodels',struct('volume',vol,'chlorine',chlorine), ...
    'assumptions',{'Illustrative semester-project parameter sets only.'}, ...
    'limitations',{'Not a real tank or drinking-water safety assessment.'}, ...
    'interpretation','Illustrative MATLAB-computed water scenarios.');

medRun = runModule(config.medication);
normal = medRun.normal;
normal.assumptions = {'Illustrative one-compartment bolus-elimination parameters only.'};
normal.limitations = {'No absorption/distribution compartments or clinical dosing advice.'};
normal.interpretation = 'Illustrative medication decay for numerical-method explanation.';

extra = medRun.extraDose;
extra.assumptions = {'Illustrative extra-dose jump parameters only.'};
extra.limitations = {'No clinical dosing advice; an instantaneous educational jump.'};
extra.interpretation = 'Illustrative extra-dose concentration jump for numerical-method explanation.';

medParams = struct();
if ~isequaln(config.medication,pMedicine())
    p = config.medication;
    medParams = struct('C0',p.X0,'k',p.k,'Vd',p.Vd,'doseMg',p.doseMg, ...
        't0',p.t0,'t1',p.tEnd,'hRequested',p.dtDefault, ...
        'extraDoseTime',p.extraDoseTime,'extraDoseMg',p.extraDoseMg);
end

medication = struct('id','medication','name','Medication','student','Student 1', ...
    'params',medParams, ...
    'units',struct('concentration','mg/L','time','h'), ...
    'doseConversionNote','Illustrative DeltaC = doseMg / Vd; no clinical conversion.', ...
    'runs',struct('normal',normal,'extraDose',extra), ...
    'assumptions',{'Illustrative semester-project medication parameters only.'}, ...
    'limitations',{'Educational simulation only; not medical advice.'}, ...
    'interpretation','Illustrative MATLAB-computed medication scenarios.');

co = coOilScenario(config.co, config.co.dtDefault);
oil = coOilScenario(config.oil, config.oil.dtDefault);

resultsAll = struct();
resultsAll.meta = struct();
resultsAll.scenarios = struct('water',water,'medication',medication,'co',co,'oil',oil);

paramConfig = struct( ...
    'water',struct('provenance','illustrative'), ...
    'medication',struct('provenance','illustrative'), ...
    'co',struct('provenance','illustrative'), ...
    'oil',struct('provenance','illustrative'));

% One provenance-to-status mapping for all four scenarios (contract 11.3).
ids = {'water','medication','co','oil'};
for i = 1:numel(ids)
    id = ids{i};
    resultsAll.scenarios.(id).status = provenanceStatus(paramConfig.(id).provenance);
end
end

function s = emptyStepStudy()
s = struct('h',{},'eulerErr',{},'heunErr',{},'rk4Err',{}); %#ok<NASGU>
end

function out = contractWaterSubmodel(raw, modelText, units, direction, assumptions, limitations, interpretation)
out = struct();
out.model = modelText;
out.params = raw.params;
out.units = units;
out.direction = direction;
out.series = struct('t',raw.t,'exact',raw.series.exact,'euler',raw.series.euler, ...
    'heun',raw.series.heun,'rk4',raw.series.rk4);
out.grid = raw.grid;
out.errors = raw.errors;
out.stepStudy = emptyStepStudy();
out.threshold = raw.threshold;
out.assumptions = assumptions;
out.limitations = limitations;
out.interpretation = interpretation;
end
