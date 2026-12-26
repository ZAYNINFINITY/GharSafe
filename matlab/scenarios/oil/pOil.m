function p = pOil()
% Parameters for cooking oil quality: dQ/dt = -k*Q. Illustrative values only.

p = struct();
p.name      = 'Cooking Oil Quality Degradation';
p.symbol    = 'Q';
p.units     = 'quality (0-1)';
p.timeUnit  = 'cycle';
p.X0        = 1.0;
p.S         = 0;
p.k         = 0.015;
p.threshold = 0.5;
p.direction = 'below';
p.tEnd      = 60;
p.dtDefault = 1.5;
p.notes     = { ...
    'Simplified quality-remaining model: dQ/dt = -k*Q'; ...
    'Time axis represents heating/use cycles (project simplification)'; ...
    'Illustrative semester-project parameters only; no degradation source claimed'; ...
    'Threshold 0.5 is illustrative, not a universal safety limit'};

end
