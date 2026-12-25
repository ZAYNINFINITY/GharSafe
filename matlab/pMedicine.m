function p = pMedicine()
%PMEDICINE Parameters for Medicine Concentration (deep module).
%   Simplified bolus elimination model: dC/dt = -k*C (S = 0).

% Illustrative values only; this is not clinical dosing guidance.
p = struct();
p.name      = 'Medicine Concentration (Bolus Elimination)';
p.symbol    = 'C';
p.units     = 'mg/L';
p.timeUnit  = 'h';
p.X0        = 10;              % initial concentration after a modeled dose
p.S         = 0;               % bolus elimination only
p.k         = 0.2;             % elimination coefficient (1/hour)
p.Vd        = 50;              % illustrative distribution volume
p.doseMg    = 500;             % illustrative dose amount
p.threshold = 2;               % illustrative reference threshold
p.direction = 'below';         % below threshold means next dose window reached
p.t0        = 0;
p.tEnd      = 24;
p.dtDefault = 1;
p.extraThreshold = 12;
p.extraDirection = 'above';
p.extraDoseTime = 6;
p.extraDoseMg = 500;
p.notes     = { ...
    'Simplified bolus elimination: dC/dt = -k*C'; ...
    'No absorption/distribution compartments; no medical advice'; ...
    'All values and thresholds are illustrative project assumptions'};

end
