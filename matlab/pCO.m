function p = pCO()
%PCO Parameters for Indoor CO Accumulation (basic module).
%   Returns a struct for the model dX/dt = S - kX.

% TODO: Confirm CO generation/ventilation parameters and units from sources.
% TODO: Ensure S and k*X have matching units (concentration/time).
p = struct();
p.name      = 'Indoor CO Accumulation';
p.symbol    = 'CO';
p.units     = 'ppm';           % [CONFIRM]
p.timeUnit  = 'min';           % [CONFIRM]
p.X0        = 0;               % [CONFIRM assumption]
p.S         = [];              % [TBD] generation rate (ppm/time)
p.k         = [];              % [TBD] ventilation/removal coefficient (1/time)
p.threshold = [];              % [TBD] illustrative threshold
p.direction = 'above';         % unsafe when CO > threshold
p.tEnd      = [];              % [TBD]
p.dtDefault = [];              % [TBD]
p.notes     = { ...
    'Simplified model: dC/dt = S - k*C'; ...
    'Constant generation and ventilation assumed'; ...
    'May have no crossing if steady state S/k is below threshold'; ...
    'Illustrative threshold only; not a real alarm system'};

end
