function setupPath()
%SETUPPATH  Add every GharSafe MATLAB folder to the path.
%
%   setupPath
%
%   Run once per MATLAB session from anywhere:
%       cd('<repo>/matlab'); setupPath; runAllTests
%
%   genpath also pulls in matlab/tests, which is what lets runAllTests find
%   the individual test functions.

here = fileparts(mfilename('fullpath'));
addpath(genpath(here));
fprintf('GharSafe path added: %s\n', here);

end
