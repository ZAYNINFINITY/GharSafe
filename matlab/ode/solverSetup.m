function [t, nSteps, hEff, fSafe] = solverSetup(f, tspan, X0, h)
% Checks the inputs and builds the grid for Euler, Heun and RK4.

if nargin ~= 4
    error('GharSafe:invalidFunction', 'solverSetup expects four inputs.');
end
if ~isa(f, 'function_handle')
    error('GharSafe:invalidFunction', 'f must be a function handle f(t, X).');
end

if ~isnumeric(tspan) || ~isreal(tspan) || numel(tspan) ~= 2 || ...
        ~all(isfinite(tspan(:)))
    error('GharSafe:invalidTspan', ...
        'tspan must be a two-element finite real vector [t0 t1].');
end

if ~isnumeric(X0) || ~isreal(X0) || ~isscalar(X0) || ~isfinite(X0)
    error('GharSafe:invalidInitial', 'X0 must be a finite real scalar.');
end

[t, nSteps, hEff] = uniformGrid(tspan(1), tspan(2), h);

checkFcn = @checkedDerivative;
fSafe = @(tt, xx) checkFcn(f, tt, xx);

end

function d = checkedDerivative(f, tt, xx)
% Calls f once and rejects a value that is not a finite real scalar.
d = f(tt, xx);
if ~isnumeric(d) || ~isreal(d) || ~isscalar(d) || ~isfinite(d)
    error('GharSafe:invalidDerivative', ...
        'f(t, X) must return a finite real scalar; got a %s value.', class(d));
end
end
