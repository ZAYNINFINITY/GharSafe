function [Ea, Er, Ep] = calculateError(num, ref)
%CALCULATEERROR  Absolute, relative and percentage error, element by element.
%
%   [Ea, Er, Ep] = calculateError(num, ref)
%
%   Works for scalars and for arrays of the same size. A scalar reference is
%   broadcast against a non-scalar numerical result (and vice versa), which is
%   what the scenario runners need when they compare a whole series against a
%   single reference value.
%
%   DEFINITIONS (contract v2.1, section 3)
%     Ea = |num - ref|              always defined
%     Er = Ea ./ |ref|              NaN exactly where ref == 0
%     Ep = 100 .* Er                NaN exactly where ref == 0
%
%   A zero reference is genuinely undefined for relative error, so we report
%   NaN instead of dividing by zero or silently adding eps.
%
%   ERRORS
%     GharSafe:invalidInput   num or ref not real numeric
%     GharSafe:sizeMismatch   both non-scalar and different sizes
%
%   See also errorSummary, uniformGrid.

% ---- 1. validate types -------------------------------------------------
if ~isnumeric(num) || ~isreal(num) || ~isnumeric(ref) || ~isreal(ref)
    error('GharSafe:invalidInput', ...
        'num and ref must be real numeric arrays.');
end

% ---- 2. broadcast a scalar, reject a genuine size clash ----------------
if isscalar(ref) && ~isscalar(num)
    ref = repmat(ref, size(num));
elseif isscalar(num) && ~isscalar(ref)
    num = repmat(num, size(ref));
elseif ~isequal(size(num), size(ref))
    error('GharSafe:sizeMismatch', ...
        'num and ref must be the same size (or one of them scalar). Got %dx%d and %dx%d.', ...
        size(num, 1), size(num, 2), size(ref, 1), size(ref, 2));
end

% ---- 3. element-wise error metrics -------------------------------------
Ea = abs(num - ref);          % shape follows num/ref, never flattened

denominator = abs(ref);
Er = nan(size(Ea));           % NaN everywhere by default
defined = denominator ~= 0;   % NaN denominators stay NaN (comparison is false)
Er(defined) = Ea(defined) ./ denominator(defined);

Ep = 100 .* Er;

end
