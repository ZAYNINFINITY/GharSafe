function status = provenanceStatus(provenance)
%PROVENANCESTATUS  Map parameter provenance to contract export status (§11.3).
%
%   status = provenanceStatus(provenance)
%
%   'course'       -> 'actual'
%   'illustrative' -> 'sample'
%   anything else  -> '' (unknown; export validation will reject it)
%
%   This is the only status mapping used by assembly and export. Callers must
%   not hardcode an export status at a scenario call site.

status = '';
if nargin < 1 || isempty(provenance)
    return
end
if ~ischar(provenance) && ~(isstring(provenance) && isscalar(provenance))
    return
end

switch char(provenance)
    case 'course'
        status = 'actual';
    case 'illustrative'
        status = 'sample';
end
end
