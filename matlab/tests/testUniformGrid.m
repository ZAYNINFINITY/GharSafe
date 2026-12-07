function results = testUniformGrid()
%TESTUNIFORMGRID  Step 1 checks for the strict uniform grid policy.
%
%   results = testUniformGrid() returns a struct array with fields
%   name, passed, detail. runAllTests prints the PASS/FAIL lines.
%
%   Test IDs follow docs/contract.md, section 6.

c = {};

% ---- T-26: accepted span, exact geometry ------------------------------
[t, n, hEff] = uniformGrid(0, 1, 0.25);

okSize = (n == 4) && (numel(t) == 5) && iscolumn(t);
c{end+1} = ghCheck('T-26 geometry 0->1, h=0.25 (n=4, 5 points, column)', ...
    okSize, sprintf('n=%d, numel(t)=%d, iscolumn=%d', n, numel(t), iscolumn(t)));

deviation = max(abs(diff(t) - 0.25));
okUniform = (abs(hEff - 0.25) < 1e-12) && (t(1) == 0) && (t(end) == 1) && ...
    (deviation < 1e-12);
c{end+1} = ghCheck('T-26 grid exactly uniform with exact endpoints', ...
    okUniform, sprintf('hEff=%.17g, t(1)=%.17g, t(end)=%.17g, max deviation=%.3g', ...
    hEff, t(1), t(end), deviation));

% ---- T-25: rejected span and a useful message ------------------------
[okId, msg] = throwsWithId(@() uniformGrid(0, 1, 0.3), 'GharSafe:gridMismatch');
c{end+1} = ghCheck('T-25 reject 0->1 with h=0.3 (GharSafe:gridMismatch)', okId, msg);

c{end+1} = ghCheck('T-25 message suggests a compatible step (0.25)', ...
    contains(msg, '0.25'), msg);

% ---- suggested h is accepted -----------------------------------------
[t3, n3, h3] = uniformGrid(0, 1, 1/3);
c{end+1} = ghCheck('suggested h=1/3 is accepted (n=3)', ...
    (n3 == 3) && (abs(h3 - 1/3) < 1e-12), ...
    sprintf('n=%d, hEff=%.17g', n3, h3));

% ---- negative time origin --------------------------------------------
[tn, nn] = uniformGrid(-2, 2, 1);
okNeg = (nn == 4) && isequal(tn, (-2:1:2).');
c{end+1} = ghCheck('negative origin -2..2 with h=1', okNeg, ...
    sprintf('t = [%s]', num2str(tn.')));

% ---- input validation ------------------------------------------------
c{end+1} = ghCheck('reject t1 == t0 (GharSafe:invalidSpan)', ...
    throwsWithId(@() uniformGrid(1, 1, 0.1), 'GharSafe:invalidSpan'), 't1 == t0');

c{end+1} = ghCheck('reject t1 < t0 (GharSafe:invalidSpan)', ...
    throwsWithId(@() uniformGrid(2, 1, 0.1), 'GharSafe:invalidSpan'), 't1 < t0');

c{end+1} = ghCheck('reject h = 0 (GharSafe:invalidStep)', ...
    throwsWithId(@() uniformGrid(0, 1, 0), 'GharSafe:invalidStep'), 'h = 0');

c{end+1} = ghCheck('reject h > span (GharSafe:invalidStep)', ...
    throwsWithId(@() uniformGrid(0, 1, 2), 'GharSafe:invalidStep'), 'h = 2 on span 1');

c{end+1} = ghCheck('reject infinite t1 (GharSafe:invalidSpan)', ...
    throwsWithId(@() uniformGrid(0, Inf, 0.1), 'GharSafe:invalidSpan'), 't1 = Inf');

c{end+1} = ghCheck('reject NaN h (GharSafe:invalidStep)', ...
    throwsWithId(@() uniformGrid(0, 1, NaN), 'GharSafe:invalidStep'), 'h = NaN');

c{end+1} = ghCheck('reject absurd step count (GharSafe:stepCountTooLarge)', ...
    throwsWithId(@() uniformGrid(0, 1e8, 1), 'GharSafe:stepCountTooLarge'), ...
    '100 million steps');

% ---- tidy output -----------------------------------------------------
results = [c{:}].';
results = results(:);

end

% ---------------------------------------------------------------------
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
