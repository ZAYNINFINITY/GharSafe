function p = pCO()
%PCO Parameters for Indoor CO Accumulation (basic module).
%   Returns a struct for the model dX/dt = S - kX.
%
% These are clearly marked semester-project illustrative values, not real
% alarm, exposure, or safety limits. No physical source is claimed.
p = struct();
p.name      = 'Indoor CO Accumulation';
p.symbol    = 'CO';
p.units     = 'ppm';
p.timeUnit  = 'min';
p.X0        = 0;
p.S         = 8;
p.k         = 0.02;
p.threshold = 35;
p.direction = 'above';         % unsafe when CO > threshold
p.tEnd      = 120;
p.dtDefault = 2;
p.notes     = { ...
    'Simplified model: dC/dt = S - k*C'; ...
    'Constant generation and ventilation assumed'; ...
    'Illustrative semester-project parameters only; no source or real alarm limit claimed'; ...
    'May have no crossing if steady state S/k is below threshold'; ...
    'Not a real alarm or engineering safety system'};

end
