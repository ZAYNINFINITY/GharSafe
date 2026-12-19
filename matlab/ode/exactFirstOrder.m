function X = exactFirstOrder(t, S, k, X0)
%EXACTFIRSTORDER  Closed-form solution of dX/dt = S - k*X, X(0) = X0.
%
%   X = exactFirstOrder(t, S, k, X0)
%
%   This is the analytical reference used to check Euler, Heun and RK4.
%   It evaluates the formula element-wise and preserves the shape of t
%   (row stays row, column stays column), matching calculateError.
%
%   INPUTS
%     t  : real numeric array of times (scalar, row or column)
%     S  : finite real scalar constant source
%     k  : finite real scalar decay rate (k >= 0 in our models, but any
%          finite real k is accepted by the formula)
%     X0 : finite real scalar initial state at t = 0
%
%   OUTPUT
%     X  : array with the same size as t
%
%   FORMULA (contract v2.1, section 11.7)
%     k ~= 0 : X(t) = S/k + (X0 - S/k)*exp(-k*t)
%     k == 0 : X(t) = X0 + S*t        <-- exact branch, no division by zero
%
%   The state form above is used directly. For small k*t, exp(-k*t) is close
%   to 1 and no subtraction of nearly equal numbers happens here, so no
%   expm1 rewrite is needed for the state solution (see contract 11.7).
%
%   ERRORS
%     GharSafe:invalidInput  t not real numeric, or S/k/X0 not finite real
%                            scalars
%
%   See also solveEuler, solveHeun, solveRK4, calculateError.

% ---- 1. validate inputs ------------------------------------------------
if ~isnumeric(t) || ~isreal(t)
    error('GharSafe:invalidInput', 't must be a real numeric array.');
end
if ~isnumeric(S) || ~isreal(S) || ~isscalar(S) || ~isfinite(S) || ...
        ~isnumeric(k) || ~isreal(k) || ~isscalar(k) || ~isfinite(k) || ...
        ~isnumeric(X0) || ~isreal(X0) || ~isscalar(X0) || ~isfinite(X0)
    error('GharSafe:invalidInput', ...
        'S, k and X0 must be finite real scalars.');
end

% ---- 2. evaluate the correct branch, preserving the shape of t ---------
X = zeros(size(t));
if k == 0
    X = X0 + S * t;                       % constant-source limit, exact
else
    steady = S / k;
    X = steady + (X0 - steady) * exp(-k * t);
end

end
