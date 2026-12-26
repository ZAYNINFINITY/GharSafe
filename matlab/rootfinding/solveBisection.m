function [tStar, iter, history, status, residual] = solveBisection(f, a, b, tol, maxIter)
%SOLVEBISECTION  Bisection root finder for a continuous scalar function.
%
%   [tStar, iter, history, status, residual] = solveBisection(f, a, b, tol, maxIter)
%
%   Contract v2.1, section 6. Plain base MATLAB: one loop, one bracket, no
%   fzero and no toolboxes. The caller supplies f; this file never models a
%   scenario and never decides what a crossing means.
%
%   INPUTS
%     f       function handle f(x) -> finite real scalar
%     a, b    bracket endpoints with a < b
%     tol     stopping tolerance on |f(x)| (strictly positive)
%     maxIter maximum number of midpoint evaluations (positive integer)
%
%   OUTPUTS
%     tStar    root estimate; NaN unless status = 'found'
%     iter     midpoint iterations used (0 for an endpoint root)
%     history  debug rows [iteration, x, f(x)]. It is never exported to JSON:
%              contract section 11.6 forbids exporting iteration histories.
%     status   'found' | 'bad_bracket' | 'non_finite' | 'max_iter'
%     residual f(tStar); NaN unless status = 'found'
%
%   ERRORS
%     GharSafe:invalidInput  bad handle, bad scalar, a >= b, tol <= 0,
%                            maxIter not a positive integer
%
%   See also solveNewtonRaphson, uniformGrid.

% ---- 1. validate inputs -------------------------------------------------
if nargin < 5
    error('GharSafe:invalidInput', 'solveBisection needs f, a, b, tol and maxIter.');
end
if ~isa(f, 'function_handle')
    error('GharSafe:invalidInput', 'f must be a function handle.');
end
if ~isnumeric(a) || ~isreal(a) || ~isscalar(a) || ~isfinite(a) || ...
   ~isnumeric(b) || ~isreal(b) || ~isscalar(b) || ~isfinite(b)
    error('GharSafe:invalidInput', 'a and b must be finite real scalars.');
end
if ~isnumeric(tol) || ~isreal(tol) || ~isscalar(tol) || ~isfinite(tol) || tol <= 0
    error('GharSafe:invalidInput', 'tol must be a finite positive real scalar.');
end
if ~isnumeric(maxIter) || ~isreal(maxIter) || ~isscalar(maxIter) || ...
   ~isfinite(maxIter) || maxIter < 1 || maxIter ~= floor(maxIter)
    error('GharSafe:invalidInput', 'maxIter must be a positive integer.');
end
if a >= b
    error('GharSafe:invalidInput', 'Bisection needs a < b.');
end

% ---- 2. honest defaults -------------------------------------------------
tStar = NaN;
iter = 0;
history = zeros(0, 3);
status = 'max_iter';
residual = NaN;

% ---- 3. evaluate the bracket -------------------------------------------
fa = f(a);
fb = f(b);
if ~isnumeric(fa) || ~isreal(fa) || ~isscalar(fa) || ~isfinite(fa) || ...
   ~isnumeric(fb) || ~isreal(fb) || ~isscalar(fb) || ~isfinite(fb)
    status = 'non_finite';
    return
end

% An endpoint root costs no iterations (contract section 6).
if abs(fa) <= tol
    tStar = a;
    residual = fa;
    status = 'found';
    return
end
if abs(fb) <= tol
    tStar = b;
    residual = fb;
    status = 'found';
    return
end

% Same sign at both ends: this bracket cannot contain a root.
sameSign = (fa > 0 && fb > 0) || (fa < 0 && fb < 0);
if sameSign
    status = 'bad_bracket';
    return
end

% ---- 4. bisect until tol or maxIter ------------------------------------
for iter = 1:maxIter
    mid = (a + b) / 2;
    fmid = f(mid);
    if ~isnumeric(fmid) || ~isreal(fmid) || ~isscalar(fmid) || ~isfinite(fmid)
        status = 'non_finite';
        tStar = NaN;
        residual = NaN;
        return
    end
    history = [history; iter, mid, fmid]; %#ok<AGROW> small, debug only

    if abs(fmid) <= tol
        tStar = mid;
        residual = fmid;
        status = 'found';
        return
    end

    % Keep the half that still straddles zero.
    if (fa > 0 && fmid < 0) || (fa < 0 && fmid > 0)
        b = mid;
    else
        a = mid;
        fa = fmid;
    end
end

% Loop ended without meeting tol: iter stays at maxIter, no fabricated root.
status = 'max_iter';
end
