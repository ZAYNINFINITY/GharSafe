function outPath = exportResults(resultsAll, outPath, paramConfig)
%EXPORTRESULTS Validate and atomically write GharSafe results.json.
%   outPath = exportResults(resultsAll, outPath)
%   outPath = exportResults(resultsAll, outPath, paramConfig)
%
% Phase 4 / Step 12. MATLAB is the only numerical engine.
% - Validates resultsAll with validateExport (schema rules + invariants).
% - C16: refuses export when any required scenario is unavailable/invalid.
% - Atomic write: writes <outPath>.tmp then moves into place.
% - Never fabricates values. NaN/Inf are sanitized to JSON null.
%
% Inputs:
%   resultsAll  - struct produced by genuine MATLAB scenario computations.
%   outPath     - destination results.json path.
%   paramConfig - optional struct with per-scenario provenance fields used by
%                 validateExport (course/illustrative audit).
%
% Output:
%   outPath - absolute/normalized path written on success.

if nargin < 3
    paramConfig = [];
end
if nargin < 2 || isempty(outPath)
    error('GharSafe:exportResults:missingPath', 'outPath is required.');
end
if ~ischar(outPath) && ~(isstring(outPath) && isscalar(outPath))
    error('GharSafe:exportResults:invalidPath', 'outPath must be a char path.');
end
outPath = char(outPath);

% Ensure metadata is present and generated at export time (never a literal).
resultsAll = applyMetaDefaults(resultsAll);

% Contract 11.3: the exporter owns status, derived only from provenance.
resultsAll = applyProvenanceStatus(resultsAll, paramConfig);

[ok, issues] = validateExport(resultsAll, paramConfig);
if ~ok
    msg = strjoin(issues, sprintf('\n - '));
    error('GharSafe:exportResults:invalidResults', ...
        'Export blocked: resultsAll failed validation. Existing file was not modified.\n - %s', msg);
end

% MATLAB's jsonencode collapses scalar cell/struct shapes. Shape only the
% encode boundary here; no computed value is changed. NaN becomes JSON null
% in sanitizeJson below, matching the v2.1 schema.
resultsAll = shapeForContract(resultsAll);

jsonText = jsonencode(resultsAll);
jsonText = sanitizeJson(jsonText);

% Final safety check: no NaN/Inf tokens may reach disk.
if ~isempty(regexp(jsonText, '(?<![A-Za-z0-9_])(NaN|-?Infinity)(?![A-Za-z0-9_])', 'once'))
    error('GharSafe:exportResults:nonFiniteJson', ...
        'Export blocked: sanitized JSON still contains NaN/Infinity token.');
end

outDir = fileparts(outPath);
if ~isempty(outDir) && ~exist(outDir, 'dir')
    mkdir(outDir);
end

tmpPath = [outPath '.tmp'];
fid = fopen(tmpPath, 'w', 'n', 'UTF-8');
if fid == -1
    error('GharSafe:exportResults:openFailed', 'Could not open temp file for writing: %s', tmpPath);
end
cleaner = onCleanup(@() safeClose(fid)); %#ok<NASGU>

fprintf(fid, '%s', jsonText);
fclose(fid);
clear cleaner;

[okMove, moveMsg, moveId] = movefile(tmpPath, outPath);
if ~okMove
    if exist(tmpPath, 'file')
        delete(tmpPath);
    end
    error(moveId, 'Atomic move failed: %s', moveMsg);
end

fprintf('GharSafe export wrote validated results to: %s\n', outPath);
end

function resultsAll = applyMetaDefaults(resultsAll)
if ~isstruct(resultsAll) || ~isscalar(resultsAll)
    return;
end
if ~isfield(resultsAll, 'meta') || ~isstruct(resultsAll.meta) || ~isscalar(resultsAll.meta)
    resultsAll.meta = struct();
end
m = resultsAll.meta;
if ~isfield(m, 'project'), m.project = 'GharSafe'; end
if ~isfield(m, 'schemaVersion'), m.schemaVersion = '2.1'; end
if ~isfield(m, 'generatedBy'), m.generatedBy = 'exportResults.m'; end
if ~isfield(m, 'simulated'), m.simulated = true; end
if ~isfield(m, 'matlabVersion'), m.matlabVersion = version; end
if ~isfield(m, 'disclaimer') || isempty(m.disclaimer)
    m.disclaimer = 'GharSafe is an academic simulation for MTH-307L (Numerical Computing). Results are MATLAB-computed from simplified models and illustrative parameters where noted; not for real-world safety, medical, or engineering decisions.';
end
% Always stamp actual UTC export time. Never a literal.
m.generatedAt = char(datetime('now', 'TimeZone', 'UTC', 'Format', 'yyyy-MM-dd''T''HH:mm:ss''Z'''));
resultsAll.meta = m;
end

function resultsAll = applyProvenanceStatus(resultsAll, paramConfig)
%APPLYPROVENANCESTATUS  Set export status from parameter provenance (§11.3).
% Unknown provenance is left untouched so validateExport reports the mismatch.
% An explicit 'unavailable' is also left untouched so C16 rejects it.
if ~isstruct(resultsAll) || ~isfield(resultsAll, 'scenarios') || ...
        ~isstruct(resultsAll.scenarios) || isempty(paramConfig) || ~isstruct(paramConfig)
    return
end

ids = {'water','medication','co','oil'};
for i = 1:numel(ids)
    id = ids{i};
    if ~isfield(resultsAll.scenarios, id) || ~isfield(paramConfig, id)
        continue
    end
    sc = resultsAll.scenarios.(id);
    if isfield(sc, 'status') && strcmp(sc.status, 'unavailable')
        continue
    end
    pc = paramConfig.(id);
    if ~isstruct(pc) || ~isfield(pc, 'provenance')
        continue
    end
    status = provenanceStatus(pc.provenance);
    if ~isempty(status)
        sc.status = status;
        resultsAll.scenarios.(id) = sc;
    end
end
end

function resultsAll = shapeForContract(resultsAll)
%SHAPEFORCONTRACT Restore v2.1 JSON array/null shapes lost by jsonencode.
%   MATLAB encodes a 1x1 struct as an object and a 1x1 cell as a scalar.
%   The schema requires arrays for assumptions, limitations, doses, segments
%   and sourceIndices, and null for empty scalar fields. This function changes
%   container shapes only; every computed number stays byte-for-byte intact.
if ~isstruct(resultsAll) || ~isscalar(resultsAll) || ...
        ~isfield(resultsAll, 'scenarios') || ~isstruct(resultsAll.scenarios)
    return
end

scenarios = resultsAll.scenarios;
ids = {'water', 'medication', 'co', 'oil'};
for i = 1:numel(ids)
    id = ids{i};
    if ~isfield(scenarios, id) || ~isstruct(scenarios.(id)) || ~isscalar(scenarios.(id))
        continue
    end
    sc = scenarios.(id);
    sc.assumptions = asStringArray(sc.assumptions);
    sc.limitations = asStringArray(sc.limitations);

    switch id
        case 'water'
            if isfield(sc, 'submodels') && isstruct(sc.submodels)
                subIds = {'volume', 'chlorine'};
                for j = 1:numel(subIds)
                    subId = subIds{j};
                    if ~isfield(sc.submodels, subId) || ...
                            ~isstruct(sc.submodels.(subId)) || ~isscalar(sc.submodels.(subId))
                        continue
                    end
                    sub = sc.submodels.(subId);
                    sub.assumptions = asStringArray(sub.assumptions);
                    sub.limitations = asStringArray(sub.limitations);
                    sub.threshold = shapeThreshold(sub.threshold);
                    sc.submodels.(subId) = sub;
                end
            end
        case 'medication'
            if isfield(sc, 'runs') && isstruct(sc.runs)
                runIds = {'normal', 'extraDose'};
                for j = 1:numel(runIds)
                    runId = runIds{j};
                    if ~isfield(sc.runs, runId) || ...
                            ~isstruct(sc.runs.(runId)) || ~isscalar(sc.runs.(runId))
                        continue
                    end
                    run = sc.runs.(runId);
                    run.doses = shapeDoseArray(run.doses);
                    run.segments = shapeObjectArray(run.segments);
                    run.assumptions = asStringArray(run.assumptions);
                    run.limitations = asStringArray(run.limitations);
                    run.threshold = shapeThreshold(run.threshold);
                    sc.runs.(runId) = run;
                end
            end
        otherwise
            sc.threshold = shapeThreshold(sc.threshold);
    end
    scenarios.(id) = sc;
end
resultsAll.scenarios = scenarios;
end

function th = shapeThreshold(th)
if ~isstruct(th) || ~isscalar(th)
    return
end
if isfield(th, 'initial') && isstruct(th.initial) && isscalar(th.initial)
    th.initial.tRisk = nullIfEmpty(th.initial.tRisk);
end
if isfield(th, 'firstRisk') && isstruct(th.firstRisk) && isscalar(th.firstRisk)
    th.firstRisk.time = nullIfEmpty(th.firstRisk.time);
end
if ~isfield(th, 'future') || ~isstruct(th.future) || ~isscalar(th.future)
    return
end
future = th.future;
future.tStar = nullIfEmpty(future.tStar);
if isfield(future, 'event') && isempty(future.event)
    future.event = NaN;
elseif isfield(future, 'event') && isstruct(future.event) && isscalar(future.event)
    future.event = shapeEventCrossing(future.event);
end
if isfield(future, 'continuous') && isstruct(future.continuous) && isscalar(future.continuous)
    cont = future.continuous;
    cont.tStar = nullIfEmpty(cont.tStar);
    cont.crossingDir = nullIfEmpty(cont.crossingDir);
    cont.segment = nullIfEmpty(cont.segment);
    cont.bracket = shapeBracket(cont.bracket);
    cont.residual = nullIfEmpty(cont.residual);
    if isfield(cont, 'bisection'), cont.bisection = shapeRootResult(cont.bisection); end
    if isfield(cont, 'newton'), cont.newton = shapeRootResult(cont.newton); end
    future.continuous = cont;
end
th.future = future;
end

function ev = shapeEventCrossing(ev)
if ~isstruct(ev) || ~isscalar(ev)
    return
end
names = {'time', 'doseIndex', 'before', 'after', 'deltaC'};
for i = 1:numel(names)
    name = names{i};
    if isfield(ev, name)
        ev.(name) = nullIfEmpty(ev.(name));
    end
end
end

function rr = shapeRootResult(rr)
if ~isstruct(rr) || ~isscalar(rr)
    return
end
if isfield(rr, 'iterations'), rr.iterations = nullIfEmpty(rr.iterations); end
if isfield(rr, 'residual'), rr.residual = nullIfEmpty(rr.residual); end
end

function out = shapeBracket(value)
% Nullable pairs must stay two-element JSON arrays; empty entries become null.
if iscell(value) && numel(value) == 2
    for i = 1:2
        if isempty(value{i})
            value{i} = NaN;
        end
    end
end
out = value;
end

function out = shapeDoseArray(value)
% Doses are a JSON array even when MATLAB holds a single scalar struct.
out = shapeObjectArray(value);
if ~iscell(out)
    return
end
for i = 1:numel(out)
    if isstruct(out{i}) && isscalar(out{i}) && isfield(out{i}, 'sourceIndices')
        out{i}.sourceIndices = asNumberArray(out{i}.sourceIndices);
    end
end
end

function out = shapeObjectArray(value)
% jsonencode makes a scalar struct an object; a cell makes it an array.
if isstruct(value)
    out = num2cell(value);
else
    out = value;
end
end

function out = asStringArray(value)
% Char/string scalars become 1-element JSON string arrays.
if ischar(value)
    out = {value};
elseif isstring(value)
    out = cellstr(value);
else
    out = value;
end
end

function out = asNumberArray(value)
% jsonencode makes a scalar number a JSON scalar; a cell makes it an array.
if isnumeric(value) && isscalar(value)
    out = {value};
else
    out = value;
end
end

function out = nullIfEmpty(value)
% Empty MATLAB placeholders encode as [] / "" / {}; schema wants null.
if (isnumeric(value) || ischar(value) || iscell(value) || isstruct(value)) && isempty(value)
    out = NaN;
else
    out = value;
end
end

function jsonText = sanitizeJson(jsonText)
% MATLAB jsonencode emits NaN/Infinity tokens for non-finite numbers.
% JSON has no NaN/Infinity; contract requires null.
jsonText = regexprep(jsonText, '(?<![A-Za-z0-9_])-?Infinity(?![A-Za-z0-9_])', 'null');
jsonText = regexprep(jsonText, '(?<![A-Za-z0-9_])NaN(?![A-Za-z0-9_])', 'null');
end

function safeClose(fid)
try
    if ~isempty(fid) && fid ~= -1
        openFids = fopen('all');
        if any(openFids == fid)
            fclose(fid);
        end
    end
catch
    % best-effort cleanup
end
end
