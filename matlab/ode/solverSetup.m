function [t, nSteps, hEff, fSafe] = solverSetup(f, tspan, X0, h)
%SOLVERSETUP  Validate inputs and build the shared uniform grid for ODE solvers.
%
%   [t, nSteps, hEff, fSafe] = solverSetup(f, tspan, X0, h)
%
%   Called by solveEuler, solveHeun and solveRK4. Keeping this check in one
%   place means the three methods cannot drift on input rules or grid geometry.
%   The grid itself comes from uniformGrid (contract v2.1, section 3), so a
%   step that does not divide the span exactly is rejected, never adjusted.
%
%   INPUTS
%     f      : function handle with signature f(t, X) -> finite real scalar
%     tspan  : two-element real vector [t0 t1], either row or column
%     X0     : finite real scalar initial state
%     h      : requested step size (validated by uniformGrid)
%
%   OUTPUTS
%     t      : column vector of time points (from uniformGrid)
%     nSteps : number of intervals
%     hEff   : effective step actually used
%     fSafe  : wrapper that validates every derivative value
%
%   ERRORS
%     GharSafe:invalidFunction     f is not a function handle
%     GharSafe:invalidTspan        tspan is not a two-element finite real vector
%     GharSafe:invalidInitial      X0 is not a finite real scalar
%     GharSafe:invalidDerivative   f(t, X) is not a finite real scalar
%
%   Errors from uniformGrid (invalidSpan, invalidStep, gridMismatch, ...) are
%   passed through unchanged.

% ---- 1. validate the derivative function -------------------------------
if nargin ~= 4
    error('GharSafe:invalidFunction', 'solverSetup expects four inputs.');
end
if ~isa(f, 'function_handle')
    error('GharSafe:invalidFunction', 'f must be a function handle f(t, X).');
end

% ---- 2. validate the time span ----------------------------------------
if ~isnumeric(tspan) || ~isreal(tspan) || numel(tspan) ~= 2 || ...
        ~all(isfinite(tspan(:)))
    error('GharSafe:invalidTspan', ...
        'tspan must be a two-element finite real vector [t0 t1].');
end

% ---- 3. validate the initial state ------------------------------------
if ~isnumeric(X0) || ~isreal(X0) || ~isscalar(X0) || ~isfinite(X0)
    error('GharSafe:invalidInitial', 'X0 must be a finite real scalar.');
end

% ---- 4. build the grid (uniformGrid validates t0, t1 and h) ------------
[t, nSteps, hEff] = uniformGrid(tspan(1), tspan(2), h);

% ---- 5. wrap f so every derivative is checked before use ---------------
% Capture an explicit handle to the local function so the wrapper stays
% valid after solverSetup returns.
checkFcn = @checkedDerivative;
fSafe = @(tt, xx) checkFcn(f, tt, xx);

end

% -----------------------------------------------------------------------
function d = checkedDerivative(f, tt, xx)
%CHECKEDDERIVATIVE  Call f(t, X) once and reject non-finite or non-scalar output.
d = f(tt, xx);
if ~isnumeric(d) || ~isreal(d) || ~isscalar(d) || ~isfinite(d)
    error('GharSafe:invalidDerivative', ...
        'f(t, X) must return a finite real scalar; got a %s value.', class(d));
end
end
