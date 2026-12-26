function results = runModule(p)
% Run one scenario using its parameter struct.
if ~isstruct(p) || ~isscalar(p) || ~isfield(p,'name')
    error('GharSafe:invalidParameter','A scalar parameter struct with p.name is required.');
end

if isfield(p,'symbol') && ismember(p.symbol,{'CO','Q'})
    results = coOilScenario(p,p.dtDefault);
elseif contains(p.name,'Water')
    if ~isfield(p,'volumeDirection'), p.volumeDirection = 'below'; end
    results.volume = waterVolume(struct('V0',p.V0,'Qin',p.Qin,'Qout',p.Qout, ...
        'Vthreshold',p.Vthreshold,'t0',p.t0,'t1',p.tEnd, ...
        'direction',p.volumeDirection),p.volumeDt);
    results.chlorine = waterChlorine(struct('R0',p.X0,'k',p.k, ...
        'Rthreshold',p.threshold,'t0',p.t0,'t1',p.tEnd,'direction',p.direction),p.dtDefault);
elseif contains(p.name,'Medicine')
    % X0 already includes the initial bolus; do not add doseMg twice.
    base = struct('C0',p.X0,'k',p.k,'Vd',p.Vd,'threshold',p.threshold, ...
        't0',p.t0,'t1',p.tEnd,'direction',p.direction,'doseMg',p.doseMg);
    results.normal = medicationDose(base,p.dtDefault);
    % Keep the existing normal-run interface for callers with older structs.
    if all(isfield(p,{'extraDoseTime','extraDoseMg','extraThreshold','extraDirection'}))
        extra = base;
        extra.threshold = p.extraThreshold;
        extra.direction = p.extraDirection;
        extra.extraDoseTime = p.extraDoseTime;
        extra.extraDoseMg = p.extraDoseMg;
        if extra.extraDoseTime >= p.tEnd
            error('GharSafe:invalidParameter','For the extra-dose demo, dose time must be before the end time.');
        end
        results.extraDose = medicationDose(extra,p.dtDefault);
    end
else
    error('GharSafe:invalidParameter','Unsupported module: %s',p.name);
end
results.module = p.name;

if nargout == 0
    showScenario(results,p);
end
end
