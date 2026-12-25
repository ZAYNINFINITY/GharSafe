function yes = isRiskDirection(crossDir, riskDirection)
%ISRISKDIRECTION  Shared risk-direction predicate for threshold blocks.
%
%   yes = isRiskDirection(crossDir, riskDirection)
%
%   Contract section 5 defines one risk predicate:
%     direction 'below' -> risk when value <= threshold (entering risk: 'down')
%     direction 'above' -> risk when value >= threshold (entering risk: 'up')
%
%   This helper is the single implementation used by resolveThreshold and by
%   the medication event-crossing branch. It performs no numerical search.

yes = false;
if nargin < 2 || ~ischar(crossDir) || ~ischar(riskDirection) || isempty(crossDir)
    return
end

if strcmp(riskDirection, 'below') && strcmp(crossDir, 'down')
    yes = true;
end
if strcmp(riskDirection, 'above') && strcmp(crossDir, 'up')
    yes = true;
end
end
