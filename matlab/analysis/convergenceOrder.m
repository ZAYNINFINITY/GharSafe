function order = convergenceOrder(dtVec, errVec)
%CONVERGENCEORDER  Estimate the observed convergence order from a step study.
%
%   order = convergenceOrder(dtVec, errVec)
%
%   Contract v2.1, section 2 (Step 1b). The slope of log(error) versus
%   log(step) is the observed order: Euler ~1, Heun ~2, RK4 ~4.
%   Base MATLAB polyfit only; no toolboxes, no curve-fitting app.
%
%   INPUTS
%     dtVec  real numeric vector of positive step sizes
%     errVec real numeric vector of positive errors, same length as dtVec
%
%   OUTPUT
%     order  estimated slope; NaN when the data cannot define a slope
%
%   HONEST NaN RULES (no fabricated order):
%     - fewer than two points
%     - any non-finite, zero or negative dt or error
%     - a genuine size clash throws GharSafe:sizeMismatch
%     - a non-real or non-numeric input throws GharSafe:invalidInput
%
%   See also calculateError, errorSummary.

% ---- 1. validate inputs -------------------------------------------------
if nargin < 2
    error('GharSafe:invalidInput', 'convergenceOrder needs dtVec and errVec.');
end
if ~isnumeric(dtVec) || ~isreal(dtVec) || ~isvector(dtVec) || ...
   ~isnumeric(errVec) || ~isreal(errVec) || ~isvector(errVec)
    error('GharSafe:invalidInput', 'dtVec and errVec must be real numeric vectors.');
end

dtVec = dtVec(:);
errVec = errVec(:);
if numel(dtVec) ~= numel(errVec)
    error('GharSafe:sizeMismatch', ...
        'dtVec and errVec must have the same length (got %d and %d).', ...
        numel(dtVec), numel(errVec));
end

% ---- 2. return NaN instead of guessing ---------------------------------
order = NaN;
if numel(dtVec) < 2
    return
end
if any(~isfinite(dtVec)) || any(~isfinite(errVec))
    return
end
if any(dtVec <= 0) || any(errVec <= 0)
    return
end

% ---- 3. log-log straight-line slope ------------------------------------
coefficients = polyfit(log10(dtVec), log10(errVec), 1);
order = coefficients(1);
end
