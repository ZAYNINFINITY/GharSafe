function r = ghCheck(name, passed, detail)
%GHCHECK  One test-result record for the GharSafe test runner.
%
%   r = ghCheck(name, passed, detail)
%
%   Base MATLAB only, no toolboxes, no unittest framework. Keeping the
%   records as plain structs means runAllTests can print a simple PASS/FAIL
%   table that a student can paste into the report.
%
%   Fields: name (char), passed (logical scalar), detail (char, for FAIL).

if nargin < 3
    detail = '';
end
if ~isscalar(passed) || ~(islogical(passed) || isnumeric(passed))
    error('GharSafe:invalidCheck', 'passed must be a logical scalar.');
end

r = struct('name', char(name), 'passed', logical(passed), 'detail', char(detail));

end
