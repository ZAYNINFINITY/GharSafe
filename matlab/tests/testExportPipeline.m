function results = testExportPipeline()
%TESTEXPORTPIPELINE  Step 12 checks for exportResults + validateExport.
%
%   results = testExportPipeline() returns a struct array with fields
%   name, passed, detail.
%
% This test uses synthetic in-memory structs only (no MATLAB scenario
% computation and no fake scientific results). It verifies contract/IO
% behavior: validation, C16 all-or-nothing, provenance audit, NaN->null
% sanitization, atomic write, and "existing file preserved on failure".

c = {};

% ---- happy path: valid minimal contract-shaped struct ----------------
valid = minimalValidResults();
[ok, issues] = validateExport(valid.resultsAll, valid.paramConfig);
c{end+1} = ghCheck('validateExport accepts minimal valid results', ok, strjoin(issues, '; '));

tmpDir = tempname;
mkdir(tmpDir);
cleanup = onCleanup(@() safeRmdir(tmpDir)); %#ok<NASGU>
outPath = fullfile(tmpDir, 'results.json');
exportResults(valid.resultsAll, outPath, valid.paramConfig);
txt = fileread(outPath);
c{end+1} = ghCheck('exportResults writes results.json', exist(outPath, 'file') == 2, outPath);
c{end+1} = ghCheck('exported JSON has no NaN token', isempty(regexp(txt, '(?<![A-Za-z0-9_])NaN(?![A-Za-z0-9_])', 'once')), 'NaN token found');
c{end+1} = ghCheck('exported JSON has no Infinity token', isempty(regexp(txt, '(?<![A-Za-z0-9_])-?Infinity(?![A-Za-z0-9_])', 'once')), 'Infinity token found');
decoded = jsondecode(txt);
c{end+1} = ghCheck('exported meta.generatedAt is UTC RFC3339', ...
    isfield(decoded.meta, 'generatedAt') && ~isempty(regexp(decoded.meta.generatedAt, '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$', 'once')), ...
    safeField(decoded.meta, 'generatedAt'));
hasNullMetric = isfield(decoded.scenarios.water.submodels.volume.errors.euler, 'maxRelErr') && ...
    isempty(decoded.scenarios.water.submodels.volume.errors.euler.maxRelErr);
c{end+1} = ghCheck('NaN error metric becomes JSON null', hasNullMetric, 'expected null/empty from NaN');

% ---- provenance-to-status mapping is centralized in the exporter --------
c{end+1} = ghCheck('provenanceStatus maps course/illustrative correctly', ...
    strcmp(provenanceStatus('course'), 'actual') && ...
    strcmp(provenanceStatus('illustrative'), 'sample') && ...
    isempty(provenanceStatus('unknown')), ...
    'expected course->actual, illustrative->sample');

mapped = valid;
mapIds = {'water','medication','co','oil'};
for i = 1:numel(mapIds)
    mapped.paramConfig.(mapIds{i}).provenance = 'illustrative';
end
mappedPath = fullfile(tmpDir, 'mapped.json');
exportResults(mapped.resultsAll, mappedPath, mapped.paramConfig);
decodedMapped = jsondecode(fileread(mappedPath));
mappedStatuses = cell(1, numel(mapIds));
for i = 1:numel(mapIds)
    mappedStatuses{i} = decodedMapped.scenarios.(mapIds{i}).status;
end
c{end+1} = ghCheck('exportResults derives scenario status from provenance', ...
    all(strcmp(mappedStatuses, 'sample')), strjoin(mappedStatuses, ', '));

% ---- invalid generatedAt ---------------------------------------------
badDate = valid;
badDate.resultsAll.meta.generatedAt = '2026-12-07 02:14:07';
[okBadDate, issuesBadDate] = validateExport(badDate.resultsAll, badDate.paramConfig);
c{end+1} = ghCheck('validateExport rejects non-RFC3339 generatedAt', ~okBadDate && contains(strjoin(issuesBadDate, ' | '), 'generatedAt'), strjoin(issuesBadDate, '; '));

% ---- C16 unavailable scenario ----------------------------------------
badC16 = valid;
badC16.resultsAll.scenarios.co.status = 'unavailable';
[okC16, issuesC16] = validateExport(badC16.resultsAll, badC16.paramConfig);
c{end+1} = ghCheck('validateExport rejects unavailable scenario (C16)', ~okC16 && contains(strjoin(issuesC16, ' | '), 'C16'), strjoin(issuesC16, '; '));

% ---- provenance mismatch ---------------------------------------------
badProv = valid;
badProv.paramConfig.water.provenance = 'illustrative'; % results say actual
[okProv, issuesProv] = validateExport(badProv.resultsAll, badProv.paramConfig);
c{end+1} = ghCheck('validateExport rejects provenance/status mismatch', ~okProv && contains(strjoin(issuesProv, ' | '), 'provenance'), strjoin(issuesProv, '; '));

% ---- series length mismatch ------------------------------------------
badLen = valid;
badLen.resultsAll.scenarios.co.series.exact = [1 2];  % t has 3 points; 2 values is a real mismatch
[okLen, issuesLen] = validateExport(badLen.resultsAll, badLen.paramConfig);
c{end+1} = ghCheck('validateExport rejects series length mismatch', ~okLen && contains(strjoin(issuesLen, ' | '), 'length'), strjoin(issuesLen, '; '));

% ---- non-increasing t -----------------------------------------------
badT = valid;
badT.resultsAll.scenarios.oil.series.t = [0 2 2 4];
[okT, issuesT] = validateExport(badT.resultsAll, badT.paramConfig);
c{end+1} = ghCheck('validateExport rejects non-increasing time', ~okT && contains(strjoin(issuesT, ' | '), 'greater than'), strjoin(issuesT, '; '));

% ---- firstRisk status/time inconsistency -----------------------------
badRisk = valid;
badRisk.resultsAll.scenarios.water.submodels.volume.threshold.firstRisk.status = 'initial';
badRisk.resultsAll.scenarios.water.submodels.volume.threshold.firstRisk.time = 1;
[okRisk, issuesRisk] = validateExport(badRisk.resultsAll, badRisk.paramConfig);
c{end+1} = ghCheck('validateExport rejects initial risk with nonzero time', ~okRisk && contains(strjoin(issuesRisk, ' | '), 'firstRisk.time must be 0'), strjoin(issuesRisk, '; '));

% ---- failed export preserves existing file (atomic/all-or-nothing) ----
outPath2 = fullfile(tmpDir, 'keep.json');
fid = fopen(outPath2, 'w'); fprintf(fid, '{"sentinel":true}'); fclose(fid);
before = fileread(outPath2);
threw = false;
try
    exportResults(badC16.resultsAll, outPath2, badC16.paramConfig);
catch
    threw = true;
end
after = fileread(outPath2);
c{end+1} = ghCheck('exportResults throws on invalid input', threw, 'expected error');
c{end+1} = ghCheck('failed export leaves existing file untouched', strcmp(before, after), 'file changed on failed export');

results = [c{:}];
end

function pack = minimalValidResults()
% Synthetic contract-shaped data for export-pipeline tests only.
meta = struct( ...
    'project', 'GharSafe', ...
    'schemaVersion', '2.1', ...
    'generatedBy', 'exportResults.m', ...
    'generatedAt', char(datetime('now', 'TimeZone', 'UTC', 'Format', 'yyyy-MM-dd''T''HH:mm:ss''Z''')), ...
    'matlabVersion', 'test', ...
    'simulated', true, ...
    'disclaimer', 'Test fixture for export pipeline only; not MATLAB scenario output.');

err = struct('maxAbsErr', 0, 'maxRelErr', NaN, 'rmsErr', 0, 'finalAbsErr', 0, 'zeroRefCount', 1, 'nPoints', 3);
odeErr = struct('euler', err, 'heun', err, 'rk4', err);
intErr = struct('trapezoidal', err, 'simpson', err);
series = struct('t', [0 1 2], 'exact', [1 1 1], 'euler', [1 1 1], 'heun', [1 1 1], 'rk4', [1 1 1]);
grid = struct('hRequested', 1, 'hEffective', 1, 'steps', 2);
threshold = makeThreshold();

waterSub = struct('model', 'test', 'params', struct(), 'units', struct('state', 'u', 'time', 'h'), ...
    'direction', 'below', 'series', series, 'grid', grid, 'errors', odeErr, 'stepStudy', emptyStepStudy(), ...
    'threshold', threshold, 'assumptions', {{'a'}}, 'limitations', {{'l'}}, 'interpretation', 'i');
water = struct('id', 'water', 'name', 'Water', 'student', 'Student 1', 'status', 'actual', ...
    'submodels', struct('volume', waterSub, 'chlorine', waterSub), ...
    'assumptions', {{'a'}}, 'limitations', {{'l'}}, 'interpretation', 'i');

run = struct('doses', emptyDose(), 'series', series, 'segments', emptySeg(), 'errors', odeErr, ...
    'threshold', threshold, 'assumptions', {{'a'}}, 'limitations', {{'l'}}, 'interpretation', 'i');
med = struct('id', 'medication', 'name', 'Medication', 'student', 'Student 1', 'status', 'actual', ...
    'params', struct(), 'units', struct('concentration', 'mg/L', 'time', 'h'), ...
    'doseConversionNote', 'test note', 'runs', struct('normal', run, 'extraDose', run), ...
    'assumptions', {{'a'}}, 'limitations', {{'l'}}, 'interpretation', 'i');

integration = struct('exact', 2, 'trapezoidal', struct('value', 2, 'nIntervals', 2), ...
    'simpson', struct('value', 2, 'nIntervals', 2, 'adjusted', false));
co = struct('id', 'co', 'name', 'CO', 'student', 'Student 2', 'status', 'actual', 'model', 'test', ...
    'params', struct(), 'units', struct('state', 'ppm', 'time', 'h'), 'series', series, 'grid', grid, ...
    'integration', integration, 'errors', intErr, 'threshold', threshold, ...
    'assumptions', {{'a'}}, 'limitations', {{'l'}}, 'interpretation', 'i');
oil = co; oil.id = 'oil'; oil.name = 'Oil'; oil.units = struct('state', 'index', 'time', 'h');

resultsAll = struct('meta', meta, 'scenarios', struct('water', water, 'medication', med, 'co', co, 'oil', oil));
paramConfig = struct( ...
    'water', struct('provenance', 'course'), ...
    'medication', struct('provenance', 'course'), ...
    'co', struct('provenance', 'course'), ...
    'oil', struct('provenance', 'course'));

pack = struct('resultsAll', resultsAll, 'paramConfig', paramConfig);
end

function threshold = makeThreshold()
threshold = struct( ...
    'threshold', 0, ...
    'value0', 1, ...
    'direction', 'below', ...
    'initial', struct('state', 'safe', 'risk', false, 'tRisk', [], 'source', 'initial'), ...
    'future', struct( ...
        'status', 'no_crossing', ...
        'tStar', [], ...
        'crossingDir', [], ...
        'source', 'none', ...
        'continuous', struct( ...
            'status', 'no_crossing', ...
            'tStar', [], ...
            'crossingDir', [], ...
            'segment', [], ...
            'bracket', {{[], []}}, ...
            'residual', [], ...
            'bisection', struct('iterations', [], 'status', 'no_crossing', 'residual', []), ...
            'newton', struct('iterations', [], 'status', 'no_crossing', 'residual', [])), ...
        'event', []), ...
    'firstRisk', struct('status', 'no_crossing', 'time', [], 'source', 'none'));
end

function s = emptyStepStudy()
s = struct('h', {}, 'eulerErr', {}, 'heunErr', {}, 'rk4Err', {});
end
function s = emptyDose()
s = struct('time', {}, 'amountMg', {}, 'deltaC', {}, 'mergedCount', {}, 'sourceIndices', {});
end
function s = emptySeg()
s = struct('t0', {}, 't1', {}, 'hSeg', {}, 'Xstart', {}, 'Xend', {});
end
function out = safeField(s, name)
if isstruct(s) && isfield(s, name)
    out = char(string(s.(name)));
else
    out = '(missing)';
end
end
function safeRmdir(p)
if exist(p, 'dir')
    try, rmdir(p, 's'); catch, end
end
end
