function p = pWater()
%PWATER Parameters for Water Tank — Free Chlorine Decay (deep module).
%   Returns a struct with model parameters, units, threshold and metadata.
%
% Output:
%   p - struct with fields:
%       name, symbol, units, X0, S, k, threshold, direction, tEnd, dtDefault,
%       timeUnit, notes

% These are illustrative semester-project values, not water-safety guidance.
p = struct();
p.name      = 'Water Tank - Chlorine Decay';
p.symbol    = 'C';
p.units     = 'mg/L';
p.timeUnit  = 'h';
p.X0        = 2;               % initial free chlorine concentration
p.S         = 0;               % no continuous source in simplified model
p.k         = 0.05;            % decay coefficient (1/timeUnit)
p.threshold = 1;               % illustrative reference threshold
p.direction = 'below';         % unsafe when C < threshold
p.t0        = 0;
p.tEnd      = 24;
p.dtDefault = 0.5;
p.V0        = 100;             % initial tank volume (illustrative units)
p.Qin       = 8;               % inflow rate (illustrative units/hour)
p.Qout      = 10;              % outflow rate (illustrative units/hour)
p.Vthreshold = 80;             % illustrative low-volume reference
p.volumeDt  = 1;
p.volumeDirection = 'below';
p.notes     = { ...
    'Simplified first-order decay: dC/dt = -k*C'; ...
    'Constant k and well-mixed tank assumed'; ...
    'All values and thresholds are illustrative project assumptions'; ...
    'Not a real-world water safety decision tool'};

end
