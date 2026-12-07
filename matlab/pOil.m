function p = pOil()
%POIL Parameters for Cooking Oil Quality Degradation (basic module).
%   Uses simplified quality-remaining model: dQ/dt = -k*Q (S = 0).

% TODO: Confirm degradation-rate basis (heating time/cycles) and cite source.
% TODO: Clearly label threshold as illustrative project assumption.
p = struct();
p.name      = 'Cooking Oil Quality Degradation';
p.symbol    = 'Q';
p.units     = 'quality (0-1)'; % dimensionless
p.timeUnit  = 'cycle';         % [CONFIRM: cycle/hour/use]
p.X0        = 1.0;             % fresh oil
p.S         = 0;               % no restoration term
p.k         = [];              % [TBD] degradation coefficient
p.threshold = 0.5;             % illustrative only
p.direction = 'below';         % unsafe/discard when Q < threshold
p.tEnd      = [];              % [TBD]
p.dtDefault = [];              % [TBD]
p.notes     = { ...
    'Simplified quality-remaining model: dQ/dt = -k*Q'; ...
    'Time axis represents heating/use cycles (project simplification)'; ...
    'Threshold 0.5 is illustrative, not a universal safety limit'};

end
