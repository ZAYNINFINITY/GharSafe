function state = classifyInitial(value, threshold, direction)
% Initial state: 'unsafe', 'at_threshold' or 'safe'.
% direction 'below' means a low value is bad, 'above' means a high value is bad.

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
