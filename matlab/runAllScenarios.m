function [resultsAll, paramConfig, outPath] = runAllScenarios(exportJson, config, outPath)
%RUNALLSCENARIOS Assemble and optionally export genuine MATLAB computations.
%
%   [resultsAll,paramConfig] = runAllScenarios()
%   [resultsAll,paramConfig,outPath] = runAllScenarios(true)

if nargin < 1
    exportJson = false;
end
if nargin < 2 || isempty(config)
    [resultsAll,paramConfig] = assembleResults();
else
    [resultsAll,paramConfig] = assembleResults(config);
end
if ~exportJson
    outPath = '';
elseif nargin < 3 || isempty(outPath)
    here = fileparts(mfilename('fullpath'));
    outPath = fullfile(here,'..','web','public','data','results.json');
    outPath = exportResults(resultsAll,outPath,paramConfig);
else
    outPath = exportResults(resultsAll,outPath,paramConfig);
end
end
