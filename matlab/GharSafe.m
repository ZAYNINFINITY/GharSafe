function GharSafe(outPath)
% One common menu. MATLAB performs every numerical calculation.
clc; close all;
setupPath;
if nargin < 1 || isempty(outPath)
    here = fileparts(mfilename('fullpath'));
    webData = fullfile(here,'..','web','public','data');
    if exist(webData,'dir')
        outPath = fullfile(webData,'results.json');
    else
        outPath = fullfile(here,'results.json');
    end
end

ids = {'water','medication','co','oil'};
names = {'Water','Medication','Indoor CO','Cooking Oil'};
defaults = struct('water',pWater(),'medication',pMedicine(), ...
    'co',pCO(),'oil',pOil());
config = defaults;
fprintf('GharSafe | Academic simulation only (not safety or dosing advice).\n');

while true
    fprintf('\n1. Water (Volume and Chlorine Decay)\n');
    fprintf('2. Medication (Normal and Extra Dose)\n');
    fprintf('3. Indoor CO\n4. Cooking Oil\n5. Run All Scenarios\n6. Exit\n');
    choice = str2double(input('Select option: ','s'));
    if choice == 6
        return
    end
    if ~ismember(choice,1:5)
        fprintf('Enter a number from 1 to 6.\n');
        continue
    end

    try
        next = config;
        if choice == 5
            selected = 1:4;
        else
            selected = choice;
        end
        for i = selected
            fprintf('\n%s\n',names{i});
            next.(ids{i}) = askParams(defaults.(ids{i}),ids{i});
        end
        % Compute one complete snapshot, then display only selected scenarios.
        [resultsAll,paramConfig] = assembleResults(next);
        for i = selected
            showScenario(resultsAll.scenarios.(ids{i}));
        end
        config = next;
        % Export failures must not prevent an independent MATLAB demonstration.
        try
            exportResults(resultsAll,outPath,paramConfig);
            fprintf('Refresh the web dashboard after the new results.json is synced.\n');
        catch err
            fprintf('MATLAB computation completed; dashboard export failed: %s\n',err.message);
            fprintf('The previous dashboard snapshot has not been replaced.\n');
        end
    catch err
        fprintf('Unable to run this selection: %s\n',err.message);
        fprintf('Previous parameters retained. Try again.\n');
    end
end
end

function p = askParams(p,id)
while true
    mode = strtrim(input('1 = default values, 2 = custom values [1]: ','s'));
    if isempty(mode) || strcmp(mode,'1')
        return
    elseif strcmp(mode,'2')
        break
    end
    fprintf('Enter 1 or 2.\n');
end

switch id
    case 'water'
        fprintf('Tank volume: V0, inflow, outflow, volume limit, step (h).\n');
        fields = {'V0','Qin','Qout','Vthreshold','volumeDirection','volumeDt', ...
            'X0','k','threshold','direction','t0','tEnd','dtDefault'};
        fprintf('Chlorine X0 and threshold are mg/L; k is per hour.\n');
    case 'medication'
        fprintf('Illustrative concentration only. X0 is the initial post-dose concentration.\n');
        fields = {'X0','k','Vd','doseMg','threshold','direction','t0','tEnd', ...
            'dtDefault','extraDoseTime','extraDoseMg','extraThreshold','extraDirection'};
    case 'co'
        fprintf('Concentration in ppm; time in minutes.\n');
        fields = {'X0','S','k','threshold','direction','tEnd','dtDefault'};
    otherwise
        fprintf('Quality index (0 to 1); time in heating cycles.\n');
        fields = {'X0','k','threshold','direction','tEnd','dtDefault'};
end
fprintf('Press Enter to keep the displayed default.\n');
for i = 1:numel(fields)
    name = fields{i};
    old = p.(name);
    while true
        if ischar(old)
            entry = lower(strtrim(input(sprintf('%s [%s]: ',name,old),'s')));
            if isempty(entry), break; end
            if ismember(entry,{'above','below'})
                p.(name) = entry;
                break
            end
            fprintf('Enter above or below.\n');
        else
            entry = strtrim(input(sprintf('%s [%g]: ',name,old),'s'));
            if isempty(entry), break; end
            value = str2double(entry);
            if isreal(value) && isfinite(value)
                p.(name) = value;
                break
            end
            fprintf('Enter a finite real number.\n');
        end
    end
end
end
