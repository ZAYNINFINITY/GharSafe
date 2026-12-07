function results = runModule(p)
%RUNMODULE Run the full numerical pipeline for one GharSafe module.
%
% Input:
%   p - parameter struct from pWater/pCO/pOil/pMedicine
%
% Output:
%   results - struct containing tables/arrays for export and display
%
% Pipeline:
%   1) Solve ODE (Euler, Heun, RK4, exact)
%   2) Compare numerical vs analytical (error metrics)
%   3) Differentiate (forward/backward/central)
%   4) Integrate exposure/AUC (trapezoid/simpson)
%   5) Find threshold crossing (bisection/newton)
%   6) Print tables and plot figures

% TODO: Validate parameter struct (required fields, units note, dt > 0).
% TODO: Call solveODE for each ODE method and for 'exact'.
% TODO: Build comparison table: t, exact, euler, heun, rk4, errors.
% TODO: Run step-size study (e.g., dt, dt/2, dt/4) and compute observed order.
% TODO: Call diffRate for forward/backward/central and compare.
% TODO: Call exposure for trapezoid/simpson and compare.
% TODO: Call rootThreshold for bisection/newton; record iterations/status.
% TODO: Handle "no_crossing" gracefully (display message, no fake tStar).
% TODO: Plot at least: (a) X vs t with threshold, (b) methods vs exact,
%       (c) error vs dt / method comparison.
% TODO: Populate results struct using schema v1.1 field names.
% TODO: Print a short summary: threshold time, best method error, status.

results = struct();
results.module = p.name;
end
