function p = pMedicine()
%PMEDICINE Parameters for Medicine Concentration (deep module).
%   Simplified bolus elimination model: dC/dt = -k*C (S = 0).

% TODO: Confirm half-life / k and minimum effective concentration from cited source.
% TODO: State clearly: no absorption phase, no dosing advice.
p = struct();
p.name      = 'Medicine Concentration (Bolus Elimination)';
p.symbol    = 'C';
p.units     = 'mg/L';          % [CONFIRM]
p.timeUnit  = 'hour';          % [CONFIRM]
p.X0        = [];              % [TBD] initial concentration after dose
p.S         = 0;               % bolus elimination only
p.k         = [];              % [TBD] elimination coefficient (1/hour)
p.threshold = [];              % [TBD] minimum effective concentration (illustrative)
p.direction = 'below';         % below threshold means next dose window reached
p.tEnd      = [];              % [TBD]
p.dtDefault = [];              % [TBD]
p.notes     = { ...
    'Simplified bolus elimination: dC/dt = -k*C'; ...
    'No absorption/distribution compartments; no medical advice'; ...
    'Parameters must be cited before final report'};

end
