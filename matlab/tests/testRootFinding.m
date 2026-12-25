function results = testRootFinding()
%TESTROOTFINDING  CP-1 checks for solveBisection and solveNewtonRaphson.
%
%   results = testRootFinding() returns a struct array with fields
%   name, passed, detail. runAllTests prints the PASS/FAIL lines.
%
%   Coverage: normal root, endpoint boundary, debug history, and every
%   contract section 6 failure status (bad_bracket, non_finite, max_iter,
%   derivative_zero, diverged) plus invalid-input guards.
%   No ode45, no fzero, no scenario model: f and df are supplied here.

c = {};

% ---- Bisection: normal root of x^2 - 2 ----------------------------------
fQuad = @(x) x .^ 2 - 2;
[tB, iterB, histB, statB, resB] = solveBisection(fQuad, 1, 2, 1e-10, 100);

c{end+1} = ghCheck('bisection finds sqrt(2) on [1,2]', ...
    strcmp(statB, 'found') && ghClose(tB, sqrt(2), 1e-8), ...
    sprintf('status=%s, tStar=%.17g', statB, tB));

c{end+1} = ghCheck('bisection residual is within tol', ...
    abs(resB) <= 1e-10, sprintf('residual=%.3g', resB));

c{end+1} = ghCheck('bisection took iterations and logged debug history', ...
    (iterB > 0) && (size(histB, 2) == 3) && (size(histB, 1) == iterB), ...
    sprintf('iter=%d, history=%dx%d', iterB, size(histB, 1), size(histB, 2)));

% ---- Bisection: endpoint boundary (both ends) ---------------------------
[tA, iterA, ~, statA, resA] = solveBisection(@(x) x - 1, 1, 3, 1e-10, 20);
c{end+1} = ghCheck('bisection endpoint a: found with iter = 0', ...
    strcmp(statA, 'found') && (iterA == 0) && ghClose(tA, 1, 0) && ghClose(resA, 0, 0), ...
    sprintf('status=%s, tStar=%.17g, iter=%d', statA, tA, iterA));

[tE, iterE, ~, statE, ~] = solveBisection(@(x) x - 3, 1, 3, 1e-10, 20);
c{end+1} = ghCheck('bisection endpoint b: found with iter = 0', ...
    strcmp(statE, 'found') && (iterE == 0) && ghClose(tE, 3, 0), ...
    sprintf('status=%s, tStar=%.17g, iter=%d', statE, tE, iterE));

% ---- Bisection: failure statuses ---------------------------------------
[~, ~, ~, statNoBracket, tBad] = solveBisection(@(x) x .^ 2 + 1, 1, 2, 1e-10, 20);
c{end+1} = ghCheck('bisection same-sign bracket -> bad_bracket, NaN tStar', ...
    strcmp(statNoBracket, 'bad_bracket') && isnan(tBad), ...
    sprintf('status=%s, tStar=%s', statNoBracket, num2str(tBad)));

[~, ~, ~, statNF, tNF] = solveBisection(@(x) 1 ./ (x - 1), 1, 2, 1e-10, 20);
c{end+1} = ghCheck('bisection non-finite f -> non_finite, NaN tStar', ...
    strcmp(statNF, 'non_finite') && isnan(tNF), ...
    sprintf('status=%s, tStar=%s', statNF, num2str(tNF)));

[tMI, iterMI, ~, statMI, resMI] = solveBisection(fQuad, 1, 2, 1e-15, 2);
c{end+1} = ghCheck('bisection max_iter keeps NaN root and residual', ...
    strcmp(statMI, 'max_iter') && (iterMI == 2) && isnan(tMI) && isnan(resMI), ...
    sprintf('status=%s, iter=%d, tStar=%s', statMI, iterMI, num2str(tMI)));

% ---- Bisection: invalid input guards -----------------------------------
c{end+1} = ghCheck('bisection rejects non-handle f (GharSafe:invalidInput)', ...
    throwsWithId(@() solveBisection(5, 1, 2, 1e-10, 20), 'GharSafe:invalidInput'), ...
    'f = 5');

c{end+1} = ghCheck('bisection rejects a >= b (GharSafe:invalidInput)', ...
    throwsWithId(@() solveBisection(fQuad, 2, 2, 1e-10, 20), 'GharSafe:invalidInput'), ...
    'a = b = 2');

c{end+1} = ghCheck('bisection rejects tol = 0 (GharSafe:invalidInput)', ...
    throwsWithId(@() solveBisection(fQuad, 1, 2, 0, 20), 'GharSafe:invalidInput'), ...
    'tol = 0');

% ---- Newton: normal root of x^2 - 2 ------------------------------------
fDQuad = @(x) 2 .* x;
[tN, iterN, histN, statN, resN] = solveNewtonRaphson(fQuad, fDQuad, 1, 1e-12, 50);

c{end+1} = ghCheck('newton finds sqrt(2) from x0 = 1', ...
    strcmp(statN, 'found') && ghClose(tN, sqrt(2), 1e-10), ...
    sprintf('status=%s, tStar=%.17g', statN, tN));

c{end+1} = ghCheck('newton residual is within tol', ...
    abs(resN) <= 1e-12, sprintf('residual=%.3g', resN));

c{end+1} = ghCheck('newton logs debug history with one row per step', ...
    (iterN > 0) && (size(histN, 2) == 3) && (size(histN, 1) == iterN), ...
    sprintf('iter=%d, history=%dx%d', iterN, size(histN, 1), size(histN, 2)));

% ---- Newton: endpoint boundary -----------------------------------------
[tN0, iterN0, ~, statN0, ~] = solveNewtonRaphson(fQuad, fDQuad, sqrt(2), 1e-12, 20);
c{end+1} = ghCheck('newton starting at root: found with iter = 0', ...
    strcmp(statN0, 'found') && (iterN0 == 0) && ghClose(tN0, sqrt(2), 0), ...
    sprintf('status=%s, tStar=%.17g, iter=%d', statN0, tN0, iterN0));

% ---- Newton: failure statuses ------------------------------------------
[~, ~, ~, statD0, tD0] = solveNewtonRaphson(fQuad, @(x) 0 .* x, 1, 1e-12, 20);
c{end+1} = ghCheck('newton zero derivative -> derivative_zero, NaN tStar', ...
    strcmp(statD0, 'derivative_zero') && isnan(tD0), ...
    sprintf('status=%s, tStar=%s', statD0, num2str(tD0)));

[~, ~, ~, statNFf, tNFf] = solveNewtonRaphson(@(x) log(x), @(x) 1 ./ x, 0, 1e-12, 20);
c{end+1} = ghCheck('newton non-finite f -> non_finite, NaN tStar', ...
    strcmp(statNFf, 'non_finite') && isnan(tNFf), ...
    sprintf('status=%s, tStar=%s', statNFf, num2str(tNFf)));

[~, ~, ~, statNFd, tNFd] = solveNewtonRaphson(fQuad, @(x) NaN .* x, 1, 1e-12, 20);
c{end+1} = ghCheck('newton non-finite df -> non_finite, NaN tStar', ...
    strcmp(statNFd, 'non_finite') && isnan(tNFd), ...
    sprintf('status=%s, tStar=%s', statNFd, num2str(tNFd)));

[~, ~, ~, statDiv, tDiv] = solveNewtonRaphson(@(x) x - 1e13, @(x) 1e-20 .* ones(size(x)), 0, 1e-8, 10);
c{end+1} = ghCheck('newton |x| > 1e12 -> diverged, NaN tStar', ...
    strcmp(statDiv, 'diverged') && isnan(tDiv), ...
    sprintf('status=%s, tStar=%s', statDiv, num2str(tDiv)));

% xNext = 2*x + 1 gives steps 1,2,4,8,16,32 ... (five growing steps).
[~, ~, ~, statGrow, tGrow] = solveNewtonRaphson(@(x) ones(size(x)), @(x) -1 ./ (x + 1), 0, 1e-8, 20);
c{end+1} = ghCheck('newton five growing steps -> diverged, NaN tStar', ...
    strcmp(statGrow, 'diverged') && isnan(tGrow), ...
    sprintf('status=%s, tStar=%s', statGrow, num2str(tGrow)));

[tNMI, iterNMI, ~, statNMI, resNMI] = solveNewtonRaphson(fQuad, fDQuad, 1, 1e-15, 1);
c{end+1} = ghCheck('newton max_iter keeps NaN root and residual', ...
    strcmp(statNMI, 'max_iter') && (iterNMI == 1) && isnan(tNMI) && isnan(resNMI), ...
    sprintf('status=%s, iter=%d, tStar=%s', statNMI, iterNMI, num2str(tNMI)));

% ---- Newton: invalid input guards --------------------------------------
c{end+1} = ghCheck('newton rejects non-handle df (GharSafe:invalidInput)', ...
    throwsWithId(@() solveNewtonRaphson(fQuad, 2, 1, 1e-12, 20), 'GharSafe:invalidInput'), ...
    'df = 2');

c{end+1} = ghCheck('newton rejects non-integer maxIter (GharSafe:invalidInput)', ...
    throwsWithId(@() solveNewtonRaphson(fQuad, fDQuad, 1, 1e-12, 2.5), 'GharSafe:invalidInput'), ...
    'maxIter = 2.5');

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
