function p = pCO()
% Parameters for indoor CO: dX/dt = S - k*X. Illustrative values only.

p = struct();
p.name      = 'Indoor CO Accumulation';
p.symbol    = 'CO';
p.units     = 'ppm';
p.timeUnit  = 'min';
p.X0        = 0;
p.S         = 8;
p.k         = 0.02;
p.threshold = 35;
p.direction = 'above';
p.tEnd      = 120;
p.dtDefault = 2;
p.notes     = { ...
    'Simplified model: dC/dt = S - k*C'; ...
    'Constant generation and ventilation assumed'; ...
    'Illustrative semester-project parameters only; no source or real alarm limit claimed'; ...
    'May have no crossing if steady state S/k is below threshold'; ...
    'Not a real alarm or engineering safety system'};

end
