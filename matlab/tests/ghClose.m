function ok = ghClose(a, b, tol)
%GHCLOSE  True when |a - b| <= tol element-wise and the sizes match.
%
%   ok = ghClose(a, b)
%   ok = ghClose(a, b, tol)      % tol defaults to 1e-12
%
%   NaN never compares equal, which is what we want: a NaN result is only
%   accepted by an explicit isnan check inside the test.

if nargin < 3
    tol = 1e-12;
end

ok = isequal(size(a), size(b)) && all(abs(a(:) - b(:)) <= tol);

end
