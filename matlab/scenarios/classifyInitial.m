function state = classifyInitial(value, threshold, direction)
%CLASSIFYINITIAL  Initial risk state for one risk predicate (contract §5).
%
%   state = classifyInitial(value, threshold, direction)
%
%   direction = 'below' : risk when value <= threshold (low is bad)
%   direction = 'above' : risk when value >= threshold (high is bad)
%
%   OUTPUT (char)
%     'unsafe'       clearly on the risky side
%     'at_threshold' exactly on the boundary - this IS risk (contract §5.1)
%     'safe'         clearly on the safe side
%
%   Callers must treat 'unsafe' and 'at_threshold' as risk and must never
%   report an already-risky start as 'no_crossing' (contract §5.2).

if strcmp(direction, 'below')
    if value < threshold
        state = 'unsafe';
    elseif value == threshold
        state = 'at_threshold';
    else
        state = 'safe';
    end
else
    if value > threshold
        state = 'unsafe';
    elseif value == threshold
        state = 'at_threshold';
    else
        state = 'safe';
    end
end

end
