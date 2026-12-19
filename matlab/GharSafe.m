% GharSafe.m — One-click four-scenario MATLAB workflow.

function GharSafe()
%GHARSAFE Run all MATLAB scenarios, print their results, and export JSON.

setupPath;
[resultsAll, ~, outPath] = runAllScenarios(true);
printScenarioSummary(resultsAll);
fprintf('Validated results.json: %s\n', outPath);
end

function printScenarioSummary(resultsAll)
scenarios = resultsAll.scenarios;

fprintf('\nGharSafe numerical results (illustrative parameters)\n');
fprintf('Water [%s]: final volume %.6g; final chlorine %.6g\n', ...
    scenarios.water.status, ...
    scenarios.water.submodels.volume.series.exact(end), ...
    scenarios.water.submodels.chlorine.series.exact(end));
fprintf('Medication [%s]: final normal concentration %.6g; extra-dose concentration %.6g\n', ...
    scenarios.medication.status, ...
    scenarios.medication.runs.normal.series.exact(end), ...
    scenarios.medication.runs.extraDose.series.exact(end));
fprintf('Indoor CO [%s]: final concentration %.6g\n', ...
    scenarios.co.status, scenarios.co.series.exact(end));
fprintf('Cooking Oil [%s]: final quality index %.6g\n', ...
    scenarios.oil.status, scenarios.oil.series.exact(end));
end
