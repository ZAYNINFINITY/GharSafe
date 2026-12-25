function results = testIntegration()
%TESTINTEGRATION  CP-1 checks for integrateTrapezoidal and integrateSimpson.
%
%   results = testIntegration() returns a struct array with fields
%   name, passed, detail. runAllTests prints the PASS/FAIL lines.
%
%   Coverage: exact polynomial integrals, two-point boundary, row/column
%   input, odd-interval adjustment, and the invalid/non-uniform guards.
%   trapz is NOT used here (contract section 1); answers are closed forms.

c = {};

% ---- Trapezoidal: linear function, exact area ---------------------------
tLinear = 0:0.25:1;
xLinear = tLinear;
[aucT, nT] = integrateTrapezoidal(tLinear, xLinear);

c{end+1} = ghCheck('trapezoid integrates X=t on [0,1] to 0.5', ...
    ghClose(aucT, 0.5, 1e-12), sprintf('AUC=%.17g', aucT));

c{end+1} = ghCheck('trapezoid reports nIntervals = 4', ...
    (nT == 4), sprintf('nIntervals=%d', nT));

% ---- Trapezoidal: constant function -------------------------------------
tConst = 0:0.5:2;
aucConst = integrateTrapezoidal(tConst, 3 .* ones(size(tConst)));
c{end+1} = ghCheck('trapezoid integrates constant 3 on [0,2] to 6', ...
    ghClose(aucConst, 6, 1e-12), sprintf('AUC=%.17g', aucConst));

% ---- Trapezoidal: two-point boundary -----------------------------------
[aucTwo, nTwo] = integrateTrapezoidal([0 1], [2 2]);
c{end+1} = ghCheck('trapezoid two points give one interval and area 2', ...
    ghClose(aucTwo, 2, 0) && (nTwo == 1), ...
    sprintf('AUC=%.17g, nIntervals=%d', aucTwo, nTwo));

% ---- Trapezoidal: column input accepted --------------------------------
aucCol = integrateTrapezoidal(tLinear(:), xLinear(:));
c{end+1} = ghCheck('trapezoid accepts column vectors', ...
    ghClose(aucCol, 0.5, 1e-12), sprintf('AUC=%.17g', aucCol));

% ---- Trapezoidal: invalid and non-uniform input ------------------------
c{end+1} = ghCheck('trapezoid rejects non-uniform t (GharSafe:nonUniformGrid)', ...
    throwsWithId(@() integrateTrapezoidal([0 0.1 1], [0 0.1 1]), 'GharSafe:nonUniformGrid'), ...
    't = [0 0.1 1]');

c{end+1} = ghCheck('trapezoid rejects decreasing t (GharSafe:nonUniformGrid)', ...
    throwsWithId(@() integrateTrapezoidal([2 1 0], [2 1 0]), 'GharSafe:nonUniformGrid'), ...
    't = [2 1 0]');

c{end+1} = ghCheck('trapezoid rejects length mismatch (GharSafe:invalidInput)', ...
    throwsWithId(@() integrateTrapezoidal([0 1 2], [0 1]), 'GharSafe:invalidInput'), ...
    't has 3 points, X has 2');

c{end+1} = ghCheck('trapezoid rejects a single point (GharSafe:invalidInput)', ...
    throwsWithId(@() integrateTrapezoidal(0, 1), 'GharSafe:invalidInput'), ...
    'one point, zero intervals');

c{end+1} = ghCheck('trapezoid rejects complex X (GharSafe:invalidInput)', ...
    throwsWithId(@() integrateTrapezoidal([0 1], [1 2i]), 'GharSafe:invalidInput'), ...
    'complex X');

% ---- Simpson: linear function, exact area, even count ------------------
tSimp = 0:0.125:1;
[aucS, nS, adjS] = integrateSimpson(tSimp, tSimp);

c{end+1} = ghCheck('simpson integrates X=t on [0,1] to 0.5', ...
    ghClose(aucS, 0.5, 1e-12), sprintf('AUC=%.17g', aucS));

c{end+1} = ghCheck('simpson uses 8 intervals with adjusted = false', ...
    (nS == 8) && ~adjS, sprintf('nIntervals=%d, adjusted=%d', nS, adjS));

% ---- Simpson: quadratic is exact ---------------------------------------
tQuad = 0:0.25:1;
aucQuad = integrateSimpson(tQuad, tQuad .^ 2);
c{end+1} = ghCheck('simpson integrates X=t^2 on [0,1] to 1/3', ...
    ghClose(aucQuad, 1 / 3, 1e-12), sprintf('AUC=%.17g', aucQuad));

% ---- Simpson: odd count boundary, honest adjustment --------------------
tOdd = 0:0.2:1;
[aucOdd, nOdd, adjOdd] = integrateSimpson(tOdd, tOdd);
c{end+1} = ghCheck('simpson drops last odd interval and reports adjusted = true', ...
    adjOdd && (nOdd == 4), sprintf('nIntervals=%d, adjusted=%d', nOdd, adjOdd));

c{end+1} = ghCheck('simpson adjusted area equals exact area on [0,0.8]', ...
    ghClose(aucOdd, 0.5 * 0.8 ^ 2, 1e-12), sprintf('AUC=%.17g', aucOdd));

% ---- Simpson: invalid and non-uniform input ----------------------------
c{end+1} = ghCheck('simpson rejects non-uniform t (GharSafe:nonUniformGrid)', ...
    throwsWithId(@() integrateSimpson([0 0.1 0.2 1], [0 0.1 0.2 1]), 'GharSafe:nonUniformGrid'), ...
    't = [0 0.1 0.2 1]');

c{end+1} = ghCheck('simpson rejects two points (GharSafe:invalidInput)', ...
    throwsWithId(@() integrateSimpson([0 1], [0 1]), 'GharSafe:invalidInput'), ...
    'one interval cannot run Simpson');

c{end+1} = ghCheck('simpson rejects length mismatch (GharSafe:invalidInput)', ...
    throwsWithId(@() integrateSimpson([0 1 2], [0 1]), 'GharSafe:invalidInput'), ...
    't has 3 points, X has 2');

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
