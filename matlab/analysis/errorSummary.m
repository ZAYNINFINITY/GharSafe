function s = errorSummary(num, ref)
%ERRORSUMMARY  Scenario-level error metrics built on calculateError.
%
%   s = errorSummary(num, ref)
%
%   The full error arrays are useful inside MATLAB, but exporting them would
%   add tens of thousands of numbers to results.json. The scenarios therefore
%   export this summary instead (contract v2.1, section 3.7).
%
%   OUTPUT FIELDS
%     maxAbsErr     max |num - ref|                     (NaN if no defined value)
%     maxRelErr     max relative error                  (NaN if all refs are 0)
%     rmsErr        root mean square of the absolute error
%     finalAbsErr   last defined absolute error (end of the series)
%     zeroRefCount  number of reference points that are exactly zero
%     nPoints       numel(num)
%
%   NaN values are ignored by the aggregates, but they are never replaced by
%   zero: an undefined metric stays NaN and is exported as null.
%
%   See also calculateError.

[Ea, Er] = calculateError(num, ref);

s = struct();
s.maxAbsErr    = maxOmitNaN(Ea);
s.maxRelErr    = maxOmitNaN(Er);
s.rmsErr       = rmsOmitNaN(Ea);
s.finalAbsErr  = lastOmitNaN(Ea);
s.zeroRefCount = nnz(ref(:) == 0);
s.nPoints      = numel(num);

end

% ---------------------------------------------------------------------
function m = maxOmitNaN(x)
%MAXOMITNAN  Largest defined value; NaN when there is nothing to compare.
if isempty(x)
    m = NaN;
else
    m = max(x(:), [], 'omitnan');
end
end

% ---------------------------------------------------------------------
function m = rmsOmitNaN(x)
%RMSOMITNAN  Root mean square of the defined values only.
v = x(:);
v = v(~isnan(v));
if isempty(v)
    m = NaN;
else
    m = sqrt(mean(v.^2));
end
end

% ---------------------------------------------------------------------
function m = lastOmitNaN(x)
%LASTOMITNAN  Last defined value in reading order (end of the series).
v = x(:);
idx = find(~isnan(v), 1, 'last');
if isempty(idx)
    m = NaN;
else
    m = v(idx);
end
end
