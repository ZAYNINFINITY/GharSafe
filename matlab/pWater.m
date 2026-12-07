function p = pWater()
%PWATER Parameters for Water Tank — Free Chlorine Decay (deep module).
%   Returns a struct with model parameters, units, threshold and metadata.
%
% Output:
%   p - struct with fields:
%       name, symbol, units, X0, S, k, threshold, direction, tEnd, dtDefault,
%       timeUnit, notes

% TODO: Confirm parameter values from cited sources before final use.
% TODO: Fill all fields; do not invent scientific values.
p = struct();
p.name      = 'Water Tank - Chlorine Decay';
p.symbol    = 'C';
p.units     = 'mg/L';          % [CONFIRM]
p.timeUnit  = 'day';           % [CONFIRM]
p.X0        = [];              % [TBD] initial free chlorine
p.S         = 0;               % no continuous source in simplified model
p.k         = [];              % [TBD] decay coefficient (1/timeUnit)
p.threshold = [];              % [TBD] illustrative/project threshold
p.direction = 'below';         % unsafe when C < threshold
p.tEnd      = [];              % [TBD] simulation window
p.dtDefault = [];              % [TBD]
p.notes     = { ...
    'Simplified first-order decay: dC/dt = -k*C'; ...
    'Constant k and well-mixed tank assumed'; ...
    'Threshold/parameters are project assumptions until cited'; ...
    'Not a real-world water safety decision tool'};

end
