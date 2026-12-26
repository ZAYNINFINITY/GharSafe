function summary = runAllTests()
%RUNALLTESTS  Run every implemented GharSafe test and print a PASS/FAIL table.
%
%   summary = runAllTests()
%
%   Step 1 covers uniformGrid, calculateError and errorSummary; CP-1 adds
%   root finding, integration and convergence order. Later steps append their
%   groups to the `groups` table below; keeping one entry point means the
%   MATLAB Online check is always the same single command.
%
%   OUTPUT
%     summary.total   number of checks
%     summary.passed  number that passed
%     summary.failed  number that failed
%     summary.ok      true when failed == 0
%     summary.results struct array of every check

fprintf('GharSafe test run | MATLAB %s | %s\n', version, ...
    char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));

groups = {
    'uniformGrid',      @testUniformGrid;
    'calculateError',   @testCalculateError;
    'exportPipeline',   @testExportPipeline;
    'solverFoundation', @testSolverFoundation;
    'waterModule',      @testWaterModule;
    'medicationModule', @testMedicationModule;
    'rootFinding',      @testRootFinding;
    'integration',      @testIntegration;
    'convergenceOrder', @testConvergenceOrder;
    'student2Modules',  @testStudent2Modules;
    'applicationConfig', @testApplicationConfig;
    'labManualFunctions', @testLabManualFunctions;
};

R = [];   % collected struct array, built on the first non-empty group

for g = 1:size(groups, 1)
    fprintf('\n--- %s ---\n', groups{g, 1});
    results = groups{g, 2}();
    if isempty(results)
        continue
    end
    for k = 1:numel(results)
        if results(k).passed
            tag = 'PASS';
        else
            tag = 'FAIL';
        end
        fprintf('[%s] %s\n', tag, results(k).name);
        if ~results(k).passed
            fprintf('       -> %s\n', results(k).detail);
        end
    end
    if isempty(R)
        R = results(:);
    else
        R = [R; results(:)];   %#ok<AGROW>  % small arrays, clarity beats speed
    end
end

nPassed = nnz([R.passed]);
nFailed = numel(R) - nPassed;

fprintf('\n=============================================\n');
fprintf('SUMMARY: %d/%d checks passed, %d failed\n', nPassed, numel(R), nFailed);
if nFailed == 0
    fprintf('RESULT: ALL IMPLEMENTED TESTS PASSED\n');
else
    fprintf('RESULT: FAILURES PRESENT - fix before moving on\n');
end
fprintf('=============================================\n');

summary = struct('total', numel(R), 'passed', nPassed, 'failed', nFailed, ...
    'ok', nFailed == 0, 'results', R);

end
