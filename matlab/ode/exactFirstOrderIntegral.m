function I = exactFirstOrderIntegral(T, S, k, X0)
%EXACTFIRSTORDERINTEGRAL Closed-form integral of dX/dt = S-kX over [0,T].
%
%   k ~= 0 : I = (S/k)*T + (X0-S/k)*(-expm1(-k*T))/k
%   k == 0 : I = X0*T + S*T^2/2

if ~isnumeric(T) || ~isreal(T) || ~isscalar(T) || ~isfinite(T) || T < 0
    error('GharSafe:invalidInput', 'T must be a finite real non-negative scalar.');
end
if ~isnumeric(S) || ~isreal(S) || ~isscalar(S) || ~isfinite(S) || ...
   ~isnumeric(k) || ~isreal(k) || ~isscalar(k) || ~isfinite(k) || k < 0 || ...
   ~isnumeric(X0) || ~isreal(X0) || ~isscalar(X0) || ~isfinite(X0)
    error('GharSafe:invalidInput', 'S, k and X0 must be finite real scalars; k >= 0.');
end

if k == 0
    I = X0 * T + S * T^2 / 2;
else
    I = (S / k) * T + (X0 - S / k) * (-expm1(-k * T)) / k;
end
end
