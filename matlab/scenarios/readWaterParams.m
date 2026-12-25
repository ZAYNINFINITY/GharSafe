function q = readWaterParams(p, required)
%READWATERPARAMS  Validate Water-module parameters in a single place.
%
%   q = readWaterParams(p, required)
%
%   INPUTS
%     p        : scalar struct supplied by the scenario runner
%     required : cell array of required field names, e.g.
%                {'V0','Qin','Qout','Vthreshold','t0','t1'}
%
%   OUTPUT
%     q : struct holding only the validated required fields, plus
%         q.direction ('below' by default, validated to below/above).
%
%   ERRORS
%     GharSafe:invalidParameter  p not a scalar struct, a required field is
%                                missing or is not a finite real scalar, or
%                                direction is not 'below'/'above'.
%
%   Why one helper: both water submodels must reject bad input the same way.
%   Nothing is defaulted to a guessed number - a missing or invalid value is
%   an error, never an invented parameter.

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

% Direction is optional. 'below' means low values are unsafe (the default
% for both water submodels); 'above' means high values are unsafe.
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
