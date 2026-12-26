function s = errorSummary(num, ref)
% Error comparison with undefined relative errors kept as NaN.
[Ea, Er] = calculateError(num, ref);
a = Ea(:);
a = a(~isnan(a));
r = Er(:);
r = r(~isnan(r));

s = struct();
s.maxAbsErr = NaN;
s.maxRelErr = NaN;
s.rmsErr = NaN;
s.finalAbsErr = NaN;
if ~isempty(a)
    s.maxAbsErr = max(a);
    s.rmsErr = sqrt(mean(a.^2));
    s.finalAbsErr = a(end);
end
if ~isempty(r)
    s.maxRelErr = max(r);
end
s.zeroRefCount = nnz(ref(:) == 0);
s.nPoints = numel(num);
end
