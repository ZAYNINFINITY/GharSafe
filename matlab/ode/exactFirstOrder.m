function X = exactFirstOrder(t, S, k, X0)
% Exact solution of dX/dt = S - k*X with X(0) = X0.

if ~isnumeric(t) || ~isreal(t)
    error('GharSafe:invalidInput', 't must be a real numeric array.');
end
if ~isnumeric(S) || ~isreal(S) || ~isscalar(S) || ~isfinite(S) || ...
        ~isnumeric(k) || ~isreal(k) || ~isscalar(k) || ~isfinite(k) || ...
        ~isnumeric(X0) || ~isreal(X0) || ~isscalar(X0) || ~isfinite(X0)
    error('GharSafe:invalidInput', ...
        'S, k and X0 must be finite real scalars.');
end

if k == 0
    X = X0 + S * t;
else
    steady = S / k;
    X = steady + (X0 - steady) * exp(-k * t);
end

end
