function p = pOil()
%POIL Parameters for Cooking Oil Quality Degradation (basic module).
%   Uses simplified quality-remaining model: dQ/dt = -k*Q (S = 0).
%
% These are clearly marked semester-project illustrative values. They do not
% represent a laboratory oil-quality test or a universal replacement limit.
p = struct();
p.name      = 'Cooking Oil Quality Degradation';
p.symbol    = 'Q';
p.units     = 'quality (0-1)';
p.timeUnit  = 'cycle';
p.X0        = 1.0;
p.S         = 0;
p.k         = 0.015;
p.threshold = 0.5;
p.direction = 'below';         % unsafe/discard when Q < threshold
p.tEnd      = 60;
p.dtDefault = 1.5;
p.notes     = { ...
    'Simplified quality-remaining model: dQ/dt = -k*Q'; ...
    'Time axis represents heating/use cycles (project simplification)'; ...
    'Illustrative semester-project parameters only; no degradation source claimed'; ...
    'Threshold 0.5 is illustrative, not a universal safety limit'};

end
