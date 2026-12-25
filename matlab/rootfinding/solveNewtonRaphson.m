function [tStar, iter, history, status, residual] = solveNewtonRaphson(f, df, x0, tol, maxIter)
%SOLVENEWTONRAPHSON  Newton-Raphson root finder for a differentiable function.
%
%   [tStar, iter, history, status, residual] = solveNewtonRaphson(f, df, x0, tol, maxIter)
%
%   Contract v2.1, section 6. Plain base MATLAB: one loop, caller-supplied
%   derivative, no fzero and no toolboxes. It never models a scenario.
%
%   INPUTS
%     f       function handle f(x) -> finite real scalar
%     df      function handle df(x) -> finite real scalar derivative
%     x0      finite real starting guess
%     tol     stopping tolerance on |f(x)| (strictly positive)
%     maxIter maximum number of steps (positive integer)
%
%   OUTPUTS
%     tStar    root estimate; NaN unless status = 'found'
%     iter     steps used (0 when x0 already satisfies tol)
%     history  debug rows [iteration, x, f(x)]. Never exported (section 11.6).
%     status   'found' | 'derivative_zero' | 'non_finite' | 'diverged' |
%              'max_iter'
%     residual f(tStar); NaN unless status = 'found'
%
%   DIVERGENCE (contract section 6): |x| > 1e12 or five consecutive steps
%   that grow in size. Both return 'diverged' with NaN tStar and residual.
%
%   ERRORS
%     GharSafe:invalidInput  bad handles, bad scalar, tol <= 0,
%                            maxIter not a positive integer
%
%   See also solveBisection.

% ---- 1. named limits (no magic numbers) ---------------------------------
DIVERGENCE_LIMIT = 1e12;
GROW_STREAK = 5;

% ---- 2. validate inputs -------------------------------------------------
if nargin < 5
    error('GharSafe:invalidInput', 'solveNewtonRaphson needs f, df, x0, tol and maxIter.');
end
if ~isa(f, 'function_handle') || ~isa(df, 'function_handle')
    error('GharSafe:invalidInput', 'f and df must be function handles.');
end
if ~isnumeric(x0) || ~isreal(x0) || ~isscalar(x0) || ~isfinite(x0)
    error('GharSafe:invalidInput', 'x0 must be a finite real scalar.');
end
if ~isnumeric(tol) || ~isreal(tol) || ~isscalar(tol) || ~isfinite(tol) || tol <= 0
    error('GharSafe:invalidInput', 'tol must be a finite positive real scalar.');
end
if ~isnumeric(maxIter) || ~isreal(maxIter) || ~isscalar(maxIter) || ...
   ~isfinite(maxIter) || maxIter < 1 || maxIter ~= floor(maxIter)
    error('GharSafe:invalidInput', 'maxIter must be a positive integer.');
end

% ---- 3. honest defaults -------------------------------------------------
tStar = NaN;
iter = 0;
history = zeros(0, 3);
status = 'max_iter';
residual = NaN;

% ---- 4. check the starting guess first ---------------------------------
x = x0;
fx = f(x);
if ~isnumeric(fx) || ~isreal(fx) || ~isscalar(fx) || ~isfinite(fx)
    status = 'non_finite';
    return
end
if abs(fx) <= tol
    tStar = x0;
    residual = fx;
    status = 'found';
    return
end

% ---- 5. iterate with divergence guards ---------------------------------
prevStep = Inf;
growCount = 0;

for iter = 1:maxIter
    d = df(x);
    if ~isnumeric(d) || ~isreal(d) || ~isscalar(d) || ~isfinite(d)
        status = 'non_finite';
        tStar = NaN;
        residual = NaN;
        return
    end
    if d == 0
        status = 'derivative_zero';
        tStar = NaN;
        residual = NaN;
        return
    end

    xNext = x - fx / d;
    if ~isfinite(xNext) || abs(xNext) > DIVERGENCE_LIMIT
        status = 'diverged';
        tStar = NaN;
        residual = NaN;
        return
    end

    step = abs(xNext - x);
    if step > prevStep
        growCount = growCount + 1;
    else
        growCount = 0;
    end
    prevStep = step;
    if growCount >= GROW_STREAK
        status = 'diverged';
        tStar = NaN;
        residual = NaN;
        return
    end

    fxNext = f(xNext);
    if ~isnumeric(fxNext) || ~isreal(fxNext) || ~isscalar(fxNext) || ~isfinite(fxNext)
        status = 'non_finite';
        tStar = NaN;
        residual = NaN;
        return
    end
    history = [history; iter, xNext, fxNext]; %#ok<AGROW> small, debug only

    if abs(fxNext) <= tol
        tStar = xNext;
        residual = fxNext;
        status = 'found';
        return
    end

    x = xNext;
    fx = fxNext;
end

% Loop ended without meeting tol: no fabricated root.
status = 'max_iter';
end
