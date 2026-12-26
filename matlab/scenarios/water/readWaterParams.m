function q = readWaterParams(p, required)
% Checks the water parameters and returns them in a struct q.
% required is a cell array of field names, for example {'V0', 'Qin'}.

if ~isstruct(p) || ~isscalar(p)
    error('GharSafe:invalidParameter', 'Parameters must be a scalar struct.');
end
if ~iscell(required) || isempty(required)
    error('GharSafe:invalidParameter', ...
        'required must be a non-empty cell array of field names.');
end

q = struct();
for i = 1:numel(required)
    name = required{i};
    if ~ischar(name) || ~isfield(p, name)
        error('GharSafe:invalidParameter', 'Missing required parameter ''%s''.', ...
            name);
    end
    value = p.(name);
    if ~isnumeric(value) || ~isreal(value) || ~isscalar(value) || ~isfinite(value)
        error('GharSafe:invalidParameter', ...
            'Parameter ''%s'' must be a finite real scalar.', name);
    end
    q.(name) = value;
end

direction = 'below';
if isfield(p, 'direction') && ~isempty(p.direction)
    direction = p.direction;
end
if ~ischar(direction) || ~ismember(direction, {'below', 'above'})
    error('GharSafe:invalidParameter', ...
        'direction must be ''below'' or ''above''.');
end
q.direction = direction;

end
