function [resultsAll, paramConfig, outPath] = runAllScenarios(exportJson)
%RUNALLSCENARIOS Assemble and optionally export genuine MATLAB computations.
%
%   [resultsAll,paramConfig] = runAllScenarios()
%   [resultsAll,paramConfig,outPath] = runAllScenarios(true)

if nargin < 1
    exportJson = false;
end
[resultsAll, paramConfig] = assembleResults();
outPath = '';
if exportJson
    here = fileparts(mfilename('fullpath'));
    outPath = fullfile(here,'..','web','public','data','results.json');
    outPath = exportResults(resultsAll, outPath, paramConfig);
end
end
