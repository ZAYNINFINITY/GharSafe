function results = testCalculateError()
%TESTCALCULATEERROR  Step 1 checks for calculateError and errorSummary.
%
%   results = testCalculateError() returns a struct array with fields
%   name, passed, detail. runAllTests prints the PASS/FAIL lines.
%
%   Test IDs follow docs/contract.md, section 6.

c = {};

% ---- T-10: scalar case against pi ------------------------------------
[Ea, Er, Ep] = calculateError(3.14, pi);

c{end+1} = ghCheck('T-10 scalar Ea for 3.14 vs pi', ...
    ghClose(Ea, 0.00159265358979312, 1e-12), sprintf('Ea=%.17g', Ea));

c{end+1} = ghCheck('T-10 scalar Ep is about 0.0507 percent', ...
    ghClose(Ep, 5.0695e-2, 1e-4), sprintf('Ep=%.6g', Ep));

c{end+1} = ghCheck('T-10 scalar Er equals Ep/100', ...
    ghClose(Er, Ep / 100, 1e-15), sprintf('Er=%.6g', Er));

% ---- T-11: zero reference --------------------------------------------
[Ea0, Er0, Ep0] = calculateError(5, 0);

c{end+1} = ghCheck('T-11 zero reference keeps Ea defined', ...
    ghClose(Ea0, 5, 0), sprintf('Ea=%.6g', Ea0));

c{end+1} = ghCheck('T-11 zero reference gives NaN for Er and Ep', ...
    isnan(Er0) && isnan(Ep0), ...
    sprintf('Er=%s, Ep=%s', num2str(Er0), num2str(Ep0)));

% ---- vector case with a zero element ---------------------------------
[EaV, ErV, EpV] = calculateError([1 2 3], [1 0 2]);

c{end+1} = ghCheck('vector Ea = [0 2 1]', ...
    isequal(EaV, [0 2 1]), sprintf('Ea = [%s]', num2str(EaV)));

c{end+1} = ghCheck('vector Er = [0 NaN 0.5] (NaN only at the zero ref)', ...
    isequaln(ErV, [0 NaN 0.5]), sprintf('Er = [%s]', num2str(ErV)));

c{end+1} = ghCheck('vector Ep = [0 NaN 50]', ...
    isequaln(EpV, [0 NaN 50]), sprintf('Ep = [%s]', num2str(EpV)));

% ---- scalar reference broadcasts -------------------------------------
[EaB, ErB, EpB] = calculateError([1 2 3], 2);
okBroadcast = isequal(EaB, [1 0 1]) && isequal(ErB, [0.5 0 0.5]) && ...
    isequal(EpB, [50 0 50]);
c{end+1} = ghCheck('scalar ref broadcasts against a vector', okBroadcast, ...
    sprintf('Ea = [%s], Ep = [%s]', num2str(EaB), num2str(EpB)));

% ---- shapes are preserved -------------------------------------------
c{end+1} = ghCheck('row inputs give row outputs', ...
    isequal(size(EaV), [1 3]), sprintf('size(Ea) = %dx%d', size(EaV, 1), size(EaV, 2)));

[EaC] = calculateError([1; 2; 3], [1; 0; 2]);
c{end+1} = ghCheck('column inputs give column outputs', ...
    isequal(size(EaC), [3 1]), sprintf('size(Ea) = %dx%d', size(EaC, 1), size(EaC, 2)));

% ---- genuine size clash is rejected ---------------------------------
c{end+1} = ghCheck('reject mismatched non-scalar sizes (GharSafe:sizeMismatch)', ...
    throwsWithId(@() calculateError([1 2], [1 2 3]), 'GharSafe:sizeMismatch'), ...
    'num 1x2 vs ref 1x3');

% ---- empty input is legal and stays empty ---------------------------
[EaE, ErE, EpE] = calculateError([], []);
c{end+1} = ghCheck('empty input returns empty outputs', ...
    isempty(EaE) && isempty(ErE) && isempty(EpE), ...
    sprintf('sizes %dx%d, %dx%d', size(EaE, 1), size(EaE, 2), size(ErE, 1), size(ErE, 2)));

% ---- errorSummary field contract ------------------------------------
s = errorSummary([1 2 3], [1 0 2]);
expected = {'finalAbsErr', 'maxAbsErr', 'maxRelErr', 'nPoints', 'rmsErr', 'zeroRefCount'};
c{end+1} = ghCheck('errorSummary exposes exactly the six contract fields', ...
    isequal(sort(fieldnames(s)), expected(:)), ...
    strjoin(fieldnames(s).', ', '));

% ---- errorSummary values, mixed reference ---------------------------
c{end+1} = ghCheck('summary maxAbsErr = 2 and maxRelErr = 0.5', ...
    ghClose(s.maxAbsErr, 2, 1e-12) && ghClose(s.maxRelErr, 0.5, 1e-12), ...
    sprintf('maxAbsErr=%.6g, maxRelErr=%.6g', s.maxAbsErr, s.maxRelErr));

c{end+1} = ghCheck('summary rmsErr = sqrt(5/3) and finalAbsErr = 1', ...
    ghClose(s.rmsErr, sqrt(5/3), 1e-12) && ghClose(s.finalAbsErr, 1, 1e-12), ...
    sprintf('rmsErr=%.6g, finalAbsErr=%.6g', s.rmsErr, s.finalAbsErr));

c{end+1} = ghCheck('summary counts points and zero references', ...
    (s.nPoints == 3) && (s.zeroRefCount == 1), ...
    sprintf('nPoints=%d, zeroRefCount=%d', s.nPoints, s.zeroRefCount));

% ---- T-42: every relative error undefined ---------------------------
sAllNaN = errorSummary([1 2], [0 0]);
c{end+1} = ghCheck('T-42 all-zero reference: maxRelErr is NaN, maxAbsErr survives', ...
    isnan(sAllNaN.maxRelErr) && ghClose(sAllNaN.maxAbsErr, 2, 1e-12), ...
    sprintf('maxRelErr=%s, maxAbsErr=%.6g', num2str(sAllNaN.maxRelErr), sAllNaN.maxAbsErr));

% ---- summary of an empty series -------------------------------------
sEmpty = errorSummary([], []);
c{end+1} = ghCheck('summary of an empty series is NaN, not an error', ...
    isnan(sEmpty.maxAbsErr) && isnan(sEmpty.maxRelErr) && isnan(sEmpty.rmsErr) && ...
    isnan(sEmpty.finalAbsErr) && (sEmpty.nPoints == 0) && (sEmpty.zeroRefCount == 0), ...
    sprintf('nPoints=%d, maxAbsErr=%s', sEmpty.nPoints, num2str(sEmpty.maxAbsErr)));

% ---- invalid types ---------------------------------------------------
c{end+1} = ghCheck('reject complex input (GharSafe:invalidInput)', ...
    throwsWithId(@() calculateError(1 + 2i, 1), 'GharSafe:invalidInput'), 'complex num');

c{end+1} = ghCheck('reject text input (GharSafe:invalidInput)', ...
    throwsWithId(@() errorSummary('abc', 1), 'GharSafe:invalidInput'), 'char num');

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
