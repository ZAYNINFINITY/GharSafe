function [ok, issues] = validateExport(resultsAll, paramConfig)
%VALIDATEEXPORT Validate a GharSafe results struct before JSON export.
%   [ok, issues] = validateExport(resultsAll)
%   [ok, issues] = validateExport(resultsAll, paramConfig)
%
% Enforces rules that docs/schema.json cannot express (contract §7/§11.2):
% - required top-level/meta/scenario structure
% - meta constants and UTC RFC3339 generatedAt (ends with Z)
% - C16: all 4 scenarios present with status actual/sample (no unavailable)
% - equal series lengths and strictly increasing finite t
% - no Inf/-Inf numeric values (NaN is treated as a null sentinel and will be
%   converted to JSON null by exportResults; the exported file must not contain
%   NaN/Inf tokens)
% - threshold status/time consistency and at most one initial risk (time==0)
% - provenance audit when paramConfig is supplied
%
% Returns:
%   ok     - true when no issues were found
%   issues - cell array of char issue messages

if nargin < 2
    paramConfig = [];
end

issues = {};
issues = requireStruct(resultsAll, 'resultsAll', issues);
if ~isempty(issues)
    ok = false;
    return;
end

issues = checkMeta(resultsAll, issues);
issues = checkScenarios(resultsAll, paramConfig, issues);
issues = checkNoInf(resultsAll, '', issues);
ok = isempty(issues);
end

function issues = checkMeta(resultsAll, issues)
if ~isfield(resultsAll, 'meta') || ~isstruct(resultsAll.meta) || ~isscalar(resultsAll.meta)
    issues{end+1} = '/meta must be a struct scalar'; %#ok<AGROW>
    return;
end
m = resultsAll.meta;
issues = reqChar(m, 'project', '/meta.project', issues);
issues = reqChar(m, 'schemaVersion', '/meta.schemaVersion', issues);
issues = reqChar(m, 'generatedBy', '/meta.generatedBy', issues);
issues = reqChar(m, 'generatedAt', '/meta.generatedAt', issues);
issues = reqChar(m, 'matlabVersion', '/meta.matlabVersion', issues);
issues = reqChar(m, 'disclaimer', '/meta.disclaimer', issues);

if ~isfield(m, 'simulated') || ~islogical(m.simulated) || ~isscalar(m.simulated)
    issues{end+1} = '/meta.simulated must be a logical scalar'; %#ok<AGROW>
elseif m.simulated ~= true
    issues{end+1} = '/meta.simulated must be true'; %#ok<AGROW>
end
if isfield(m, 'project') && ischar(m.project) && ~strcmp(m.project, 'GharSafe')
    issues{end+1} = '/meta.project must be "GharSafe"'; %#ok<AGROW>
end
if isfield(m, 'schemaVersion') && ischar(m.schemaVersion) && ~strcmp(m.schemaVersion, '2.1')
    issues{end+1} = '/meta.schemaVersion must be "2.1"'; %#ok<AGROW>
end
if isfield(m, 'generatedBy') && ischar(m.generatedBy) && ~strcmp(m.generatedBy, 'exportResults.m')
    issues{end+1} = '/meta.generatedBy must be "exportResults.m"'; %#ok<AGROW>
end
if isfield(m, 'generatedAt') && ischar(m.generatedAt)
    if isempty(regexp(m.generatedAt, '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$', 'once'))
        issues{end+1} = '/meta.generatedAt must be UTC RFC3339 like 2026-12-07T02:14:07Z'; %#ok<AGROW>
    end
end
end

function issues = checkScenarios(resultsAll, paramConfig, issues)
if ~isfield(resultsAll, 'scenarios') || ~isstruct(resultsAll.scenarios) || ~isscalar(resultsAll.scenarios)
    issues{end+1} = '/scenarios must be a struct scalar'; %#ok<AGROW>
    return;
end
s = resultsAll.scenarios;
ids = {'water', 'medication', 'co', 'oil'};
for i = 1:numel(ids)
    id = ids{i};
    if ~isfield(s, id) || ~isstruct(s.(id))
        issues{end+1} = ['/scenarios/' id ' must be a struct']; %#ok<AGROW>
    end
end

for i = 1:numel(ids)
    id = ids{i};
    if isfield(s, id) && isstruct(s.(id))
        issues = checkScenarioStatus(s.(id), ['/scenarios/' id], id, paramConfig, issues);
    end
end

initialRiskPaths = {};
if isfield(s, 'water') && isstruct(s.water)
    [issues, initialRiskPaths] = checkWater(s.water, issues, initialRiskPaths);
end
if isfield(s, 'medication') && isstruct(s.medication)
    [issues, initialRiskPaths] = checkMedication(s.medication, issues, initialRiskPaths);
end
if isfield(s, 'co') && isstruct(s.co)
    [issues, initialRiskPaths] = checkIntegration(s.co, 'co', issues, initialRiskPaths);
end
if isfield(s, 'oil') && isstruct(s.oil)
    [issues, initialRiskPaths] = checkIntegration(s.oil, 'oil', issues, initialRiskPaths);
end

if numel(initialRiskPaths) > 1
    issues{end+1} = sprintf('at most one risk entry may occur at time 0 (found %d)', numel(initialRiskPaths)); %#ok<AGROW>
end
end

function issues = checkScenarioStatus(sc, path, expectedId, paramConfig, issues)
if ~isfield(sc, 'id') || ~ischar(sc.id) || ~strcmp(sc.id, expectedId)
    issues{end+1} = [path '/id must be "' expectedId '"']; %#ok<AGROW>
end
if ~isfield(sc, 'status') || ~ischar(sc.status)
    issues{end+1} = [path '/status must be a char']; %#ok<AGROW>
    return;
end
if strcmp(sc.status, 'unavailable')
    issues{end+1} = [path '/status is unavailable but C16 requires all four scenarios to succeed before export']; %#ok<AGROW>
    return;
end
if ~(strcmp(sc.status, 'actual') || strcmp(sc.status, 'sample'))
    issues{end+1} = [path '/status must be "actual" or "sample"']; %#ok<AGROW>
    return;
end
if ~isempty(paramConfig) && isstruct(paramConfig) && isfield(paramConfig, expectedId)
    pc = paramConfig.(expectedId);
    if isstruct(pc) && isfield(pc, 'provenance') && ischar(pc.provenance)
        if strcmp(sc.status, 'actual') && ~strcmp(pc.provenance, 'course')
            issues{end+1} = [path '/status is actual but param provenance is not "course"']; %#ok<AGROW>
        end
        if strcmp(sc.status, 'sample') && ~strcmp(pc.provenance, 'illustrative')
            issues{end+1} = [path '/status is sample but param provenance is not "illustrative"']; %#ok<AGROW>
        end
    end
end
end

function [issues, initialRiskPaths] = checkWater(sc, issues, initialRiskPaths)
path = '/scenarios/water';
if ~isfield(sc, 'submodels') || ~isstruct(sc.submodels)
    issues{end+1} = [path '/submodels must be a struct']; %#ok<AGROW>
    return;
end
subs = {'volume', 'chlorine'};
for i = 1:numel(subs)
    name = subs{i};
    sp = [path '/submodels/' name];
    if ~isfield(sc.submodels, name) || ~isstruct(sc.submodels.(name))
        issues{end+1} = [sp ' must be a struct']; %#ok<AGROW>
        continue;
    end
    block = sc.submodels.(name);
    issues = checkSeries(sp, block, issues);
    [issues, initialRiskPaths] = checkThreshold(sp, block, issues, initialRiskPaths);
end
end

function [issues, initialRiskPaths] = checkMedication(sc, issues, initialRiskPaths)
path = '/scenarios/medication';
if ~isfield(sc, 'runs') || ~isstruct(sc.runs)
    issues{end+1} = [path '/runs must be a struct']; %#ok<AGROW>
    return;
end
runs = {'normal', 'extraDose'};
for i = 1:numel(runs)
    name = runs{i};
    rp = [path '/runs/' name];
    if ~isfield(sc.runs, name) || ~isstruct(sc.runs.(name))
        issues{end+1} = [rp ' must be a struct']; %#ok<AGROW>
        continue;
    end
    run = sc.runs.(name);
    issues = checkSeries(rp, run, issues);
    [issues, initialRiskPaths] = checkThreshold(rp, run, issues, initialRiskPaths);
end
end

function [issues, initialRiskPaths] = checkIntegration(sc, id, issues, initialRiskPaths)
path = ['/scenarios/' id];
issues = checkSeries(path, sc, issues);
[issues, initialRiskPaths] = checkThreshold(path, sc, issues, initialRiskPaths);
end

function issues = checkSeries(path, block, issues)
if ~isfield(block, 'series') || ~isstruct(block.series)
    issues{end+1} = [path '/series must be a struct']; %#ok<AGROW>
    return;
end
series = block.series;
if ~isfield(series, 't')
    issues{end+1} = [path '/series.t is required']; %#ok<AGROW>
    return;
end
t = toVector(series.t);
n = numel(t);
for i = 1:n
    if ~isFiniteNumber(t(i))
        issues{end+1} = sprintf('%s/series.t[%d] must be finite', path, i-1); %#ok<AGROW>
    end
    if i > 1 && isFiniteNumber(t(i)) && isFiniteNumber(t(i-1)) && ~(t(i) > t(i-1))
        issues{end+1} = sprintf('%s/series.t[%d] must be greater than t[%d]', path, i-1, i-2); %#ok<AGROW>
    end
end
methods = {'exact', 'euler', 'heun', 'rk4'};
for k = 1:numel(methods)
    m = methods{k};
    if isfield(series, m)
        v = toVector(series.(m));
        if numel(v) ~= n
            issues{end+1} = sprintf('%s/series.%s length %d must equal t length %d', path, m, numel(v), n); %#ok<AGROW>
        end
    end
end
end

function [issues, initialRiskPaths] = checkThreshold(path, block, issues, initialRiskPaths)
if ~isfield(block, 'threshold') || ~isstruct(block.threshold)
    issues{end+1} = [path '/threshold must be a struct']; %#ok<AGROW>
    return;
end
th = block.threshold;
if isfield(th, 'future') && isstruct(th.future)
    f = th.future;
    if isfield(f, 'status') && ischar(f.status)
        found = strcmp(f.status, 'found');
        if found
            if ~isfield(f, 'tStar') || ~isFiniteNumber(f.tStar)
                issues{end+1} = [path '/threshold.future.tStar must be a finite number when status is "found"']; %#ok<AGROW>
            end
        else
            if isfield(f, 'tStar') && isFiniteNumber(f.tStar)
                issues{end+1} = [path '/threshold.future.tStar must be null when status is "' f.status '"']; %#ok<AGROW>
            end
        end
    end
end

if isfield(th, 'firstRisk') && isstruct(th.firstRisk)
    fr = th.firstRisk;
    if isfield(fr, 'time') && isFiniteNumber(fr.time) && fr.time == 0
        initialRiskPaths{end+1} = path; %#ok<AGROW>
    end
    if isfield(fr, 'status') && ischar(fr.status)
        if strcmp(fr.status, 'initial')
            if ~(isfield(fr, 'time') && isFiniteNumber(fr.time) && fr.time == 0)
                issues{end+1} = [path '/threshold.firstRisk.time must be 0 when status is "initial"']; %#ok<AGROW>
            end
        end
        if strcmp(fr.status, 'no_crossing')
            if isfield(fr, 'time') && isFiniteNumber(fr.time)
                issues{end+1} = [path '/threshold.firstRisk.time must be null when status is "no_crossing"']; %#ok<AGROW>
            end
        end
        if strcmp(fr.status, 'found') || strcmp(fr.status, 'event_crossing')
            if ~(isfield(fr, 'time') && isFiniteNumber(fr.time))
                issues{end+1} = [path '/threshold.firstRisk.time must be finite when status is "' fr.status '"']; %#ok<AGROW>
            end
        end
    end
end
end

function issues = checkNoInf(value, path, issues)
if isnumeric(value)
    flat = value(:);
    for i = 1:numel(flat)
        v = flat(i);
        if isinf(v)
            issues{end+1} = sprintf('%s contains Inf/-Inf (use NaN/null for missing, never Inf)', pathLabel(path)); %#ok<AGROW>
            return;
        end
    end
    return;
end
if isstruct(value)
    names = fieldnames(value);
    for i = 1:numel(value)
        for k = 1:numel(names)
            name = names{k};
            childPath = [path '/' name];
            if numel(value) > 1
                childPath = sprintf('%s[%d]/%s', path, i-1, name);
            end
            issues = checkNoInf(value(i).(name), childPath, issues);
        end
    end
    return;
end
if iscell(value)
    for i = 1:numel(value)
        issues = checkNoInf(value{i}, sprintf('%s[%d]', path, i-1), issues);
    end
end
end

function out = pathLabel(path)
if isempty(path)
    out = '/';
else
    out = path;
end
end

function tf = isFiniteNumber(v)
tf = isnumeric(v) && isscalar(v) && isfinite(v);
end

function v = toVector(x)
if isnumeric(x)
    v = x(:).';
else
    v = [];
end
end

function issues = reqChar(s, field, path, issues)
if ~isfield(s, field) || ~ischar(s.(field)) || isempty(s.(field))
    issues{end+1} = [path ' must be a non-empty char']; %#ok<AGROW>
end
end

function issues = requireStruct(v, name, issues)
if ~isstruct(v) || ~isscalar(v)
    issues{end+1} = [name ' must be a struct scalar']; %#ok<AGROW>
end
end
