function exportResults(resultsAll, outPath)
%EXPORTRESULTS Write MATLAB results to results.json for the read-only web app.
%   MATLAB is the source of truth. This file must be generated, not hand-edited.
%
% Inputs:
%   resultsAll - struct containing meta + modules (water, co, oil, medicine)
%   outPath    - output path for results.json
%
% Schema: docs/schema.json (v1.1)
% Status mapping (MATLAB -> web summary.status):
%   found           -> at-risk   (threshold crossed at tStar)
%   no_crossing     -> safe      (no crossing in simulation window)
%   bad_bracket     -> pending
%   derivative_zero -> pending
%   max_iter        -> pending
%   null/missing    -> pending

% TODO: Validate resultsAll has meta + all 4 modules (no empty {}).
% TODO: Ensure every numeric field is JSON-safe (NaN/Inf -> null or string policy).
% TODO: Derive summary per module:
%       prefer newton if found, else bisection if found, else pending.
% TODO: Set meta.generatedBy='MATLAB', meta.simulated=true, generatedAt timestamp.
% TODO: Write JSON using base MATLAB (jsonencode + fopen/fprintf/fclose).
% TODO: Do not fabricate values; missing values remain null.
% TODO: (Optional later) write a small checksum alongside file.

end
