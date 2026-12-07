function [t, nSteps, hEff] = uniformGrid(t0, t1, h, relTol)
%UNIFORMGRID  Build a strictly uniform time grid, or reject the request.
%
%   [t, nSteps, hEff] = uniformGrid(t0, t1, h)
%   [t, nSteps, hEff] = uniformGrid(t0, t1, h, relTol)
%
%   GRID POLICY (contract v2.1, section 4)
%   A span that is NOT an integer multiple of h is REJECTED. It is never
%   trimmed, stretched, or silently adjusted, because every method in this
%   project must report the step size it actually used (hEff). If the caller
%   asks for an incompatible step, we throw an error and suggest two steps
%   that do divide the span exactly.
%
%   INPUTS
%     t0     : start time, finite real scalar
%     t1     : end time,   finite real scalar, t1 > t0
%     h      : requested step size, finite real scalar, h > 0, h <= span
%     relTol : relative tolerance for the divisibility test (default 1e-9)
%
%   OUTPUTS
%     t      : column vector, exactly uniform, t(1) = t0, t(end) = t1
%     nSteps : number of intervals, numel(t) - 1
%     hEff   : effective step, (t1 - t0) / nSteps
%
%   ERRORS (all identifiers start with GharSafe:)
%     invalidSpan        t0/t1 not finite scalars, or t1 <= t0
%     invalidStep        h not finite, h <= 0, or h > span
%     invalidRelTol      relTol not a positive finite scalar
%     stepCountTooLarge  more than 1e7 intervals (protects MATLAB Online)
%     gridMismatch       span is not an integer multiple of h
%
%   See also calculateError, errorSummary.

if nargin < 4 || isempty(relTol)
    relTol = 1e-9;
end

% ---- 1. validate the span ---------------------------------------------
if ~isnumeric(t0) || ~isscalar(t0) || ~isreal(t0) || ~isfinite(t0) || ...
        ~isnumeric(t1) || ~isscalar(t1) || ~isreal(t1) || ~isfinite(t1)
    error('GharSafe:invalidSpan', ...
        't0 and t1 must be finite real scalars.');
end
span = t1 - t0;
if span <= 0
    error('GharSafe:invalidSpan', ...
        'Span must be positive (t1 > t0). Received t0 = %g, t1 = %g.', t0, t1);
end

% ---- 2. validate the step ---------------------------------------------
if ~isnumeric(h) || ~isscalar(h) || ~isreal(h) || ~isfinite(h)
    error('GharSafe:invalidStep', 'h must be a finite real scalar.');
end
if h <= 0
    error('GharSafe:invalidStep', 'h must be positive. Received h = %g.', h);
end
if h > span
    error('GharSafe:invalidStep', ...
        'h (%g) must not exceed the span (%g).', h, span);
end

% ---- 3. validate the tolerance ----------------------------------------
if ~isnumeric(relTol) || ~isscalar(relTol) || ~isreal(relTol) || ...
        ~isfinite(relTol) || relTol <= 0
    error('GharSafe:invalidRelTol', ...
        'relTol must be a positive finite scalar.');
end

% ---- 4. divisibility policy -------------------------------------------
nSteps = round(span / h);

if nSteps < 1
    error('GharSafe:invalidStep', 'Span is too short for h = %g.', h);
end

maxSteps = 1e7;   % hard cap: protects MATLAB Online from a frozen tab
if nSteps > maxSteps
    error('GharSafe:stepCountTooLarge', ...
        'Requested %d steps; the limit is %.0f. Use a larger h.', nSteps, maxSteps);
end

residual = abs(span - nSteps * h);
if residual > relTol * max(1, abs(span))
    hLo = span / nSteps;          % fewer steps, slightly bigger step
    hHi = span / (nSteps + 1);    % more steps, slightly smaller step
    error('GharSafe:gridMismatch', ...
        ['Span [%g, %g] is not an integer multiple of h = %g ' ...
         '(residual %g). No grid was built. ' ...
         'Use h = %.12g for %d steps, or h = %.12g for %d steps.'], ...
        t0, t1, h, residual, hLo, nSteps, hHi, nSteps + 1);
end

% ---- 5. build the grid -------------------------------------------------
% linspace guarantees exactly uniform spacing and exact endpoints.
t = linspace(t0, t1, nSteps + 1).';
hEff = span / nSteps;

end
