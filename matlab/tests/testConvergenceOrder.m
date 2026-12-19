function results = testConvergenceOrder()
%TESTCONVERGENCEORDER  CP-1 checks for analysis/convergenceOrder.m.
%
%   results = testConvergenceOrder() returns a struct array with fields
%   name, passed, detail. runAllTests prints the PASS/FAIL lines.
%
%   Coverage: known slopes 1/2/4, two-point boundary, honest NaN for
%   insufficient or non-positive data, and invalid-input guards.

c = {};

% ---- Normal: known slopes from synthetic step studies -------------------
dt = [0.1 0.05 0.025 0.0125];
c{end+1} = ghCheck('order is ~1 when error is proportional to dt', ...
    ghClose(convergenceOrder(dt, dt), 1, 1e-10), ...
    sprintf('order=%.17g', convergenceOrder(dt, dt)));

c{end+1} = ghCheck('order is ~2 when error is proportional to dt^2', ...
    ghClose(convergenceOrder(dt, dt .^ 2), 2, 1e-10), ...
    sprintf('order=%.17g', convergenceOrder(dt, dt .^ 2)));

c{end+1} = ghCheck('order is ~4 when error is proportional to dt^4', ...
    ghClose(convergenceOrder(dt, dt .^ 4), 4, 1e-10), ...
    sprintf('order=%.17g', convergenceOrder(dt, dt .^ 4)));

% ---- Boundary: exactly two points --------------------------------------
c{end+1} = ghCheck('two points give a defined slope of 2', ...
    ghClose(convergenceOrder([0.1 0.05], [0.01 0.0025]), 2, 1e-10), ...
    sprintf('order=%.17g', convergenceOrder([0.1 0.05], [0.01 0.0025])));

% ---- Honest failure: NaN instead of a guessed order ---------------------
c{end+1} = ghCheck('one point returns NaN', ...
    isnan(convergenceOrder(0.1, 0.01)), ...
    sprintf('order=%s', num2str(convergenceOrder(0.1, 0.01))));

c{end+1} = ghCheck('zero error returns NaN (log10 undefined)', ...
    isnan(convergenceOrder([0.1 0.05], [0 0.01])), ...
    'error vector contains zero');

c{end+1} = ghCheck('negative dt returns NaN', ...
    isnan(convergenceOrder([-0.1 0.05], [0.01 0.0025])), ...
    'dt vector contains a negative value');

c{end+1} = ghCheck('Inf error returns NaN', ...
    isnan(convergenceOrder([0.1 0.05], [0.01 Inf])), ...
    'error vector contains Inf');

% ---- Invalid input guards ----------------------------------------------
c{end+1} = ghCheck('complex dt throws GharSafe:invalidInput', ...
    throwsWithId(@() convergenceOrder([0.1 2i], [0.01 0.0025]), 'GharSafe:invalidInput'), ...
    'complex dt');

c{end+1} = ghCheck('size clash throws GharSafe:sizeMismatch', ...
    throwsWithId(@() convergenceOrder([0.1 0.05], [0.01 0.0025 0.0001]), 'GharSafe:sizeMismatch'), ...
    'dt has 2 points, error has 3');

% ---- tidy output --------------------------------------------------------
results = [c{:}].';
results = results(:);

end

% -------------------------------------------------------------------------
function [ok, msg] = throwsWithId(fn, id)
%THROWSWITHID  True when fn() throws an error carrying exactly this id.
ok = false;
msg = 'no error was thrown';
try
    fn();
catch err
    ok = strcmp(err.identifier, id);
    msg = sprintf('%s: %s', err.identifier, err.message);
end
end
