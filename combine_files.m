% =========================================================================
% Combine GB area measurements across timepoints into a single Excel file
%
% Description:
%   Collects glioblastoma (GB) area measurements from CSV files generated
%   during ImageJ image analysis. CSV files are organized into separate
%   folders according to timepoint, with each timepoint containing a
%   "Results" subfolder.
%
%   The script reads the first Area value from each CSV file, associates it
%   with the corresponding image name and timepoint, combines all measurements
%   into a single table, sorts the data, and exports the results to Excel.
%
% Folder structure expected:
%
%   baseFolder/
%   |-- Day 2/
%   |   |-- Results/
%   |   |   |-- Image_1.csv
%   |   |   |-- Image_2.csv
%   |-- Day 5/
%   |   |-- Results/
%   |   |   |-- Image_1.csv
%   |   |   |-- Image_2.csv
%   |-- Day 11/
%       |-- Results/
%           |-- Image_1.csv
%
% Expected CSV input:
%   Each CSV file should contain an "Area" column. The first value in this
%   column is used as the measurement for the corresponding image.
%
% Output:
%   Combined_All_Timepoints.xlsx
%
% Output columns:
%   Image       - Name of the image/measurement file
%   Area        - GB area measurement
%   Timepoint   - Name of the timepoint folder
%
% Author: Lotta
% Version: 12 November 2025
% =========================================================================


% --- USER INPUT -----------------------------------------------------------

% Main directory containing all timepoint folders and their Results folders.(CHANGE THIS PATH)
baseFolder = 'C:\Users\li430950\Desktop\Patient exp 9 invasion';

% Full path to the Excel file where the combined measurements will be saved.
% The output file is saved directly inside the main directory.
outputFile = fullfile(baseFolder, 'Combined_All_Timepoints.xlsx');

% -------------------------------------------------------------------------


% Identify all subfolders within the main directory.
% These folders are assumed to represent individual timepoints.
timepointDirs = dir(baseFolder);
timepointDirs = timepointDirs([timepointDirs.isdir]);

% Exclude folders that are not timepoints, such as the current directory,
% parent directory, and folders used for storing results or ROIs.
timepointDirs = timepointDirs(~ismember({timepointDirs.name}, ...
    {'.', '..', 'Results', 'ROIs'}));


% Initialize an empty table to store measurements from all timepoints.
% Each processed CSV file will contribute one row to this table.
combinedData = table();


% Loop through each timepoint folder.
for t = 1:numel(timepointDirs)

    % Extract the name of the current timepoint folder.
    timepointName = timepointDirs(t).name;

    % Define the path to the Results folder within the current timepoint.
    resultsFolder = fullfile(baseFolder, timepointName, 'Results');


    % Skip the current timepoint if the expected Results folder is missing.
    % This allows the script to continue processing other timepoints even
    % if the folder structure is incomplete.
    if ~isfolder(resultsFolder)
        fprintf('Skipping %s (no Results folder found)\n', timepointName);
        continue;
    end


    % Retrieve all CSV files from the current Results folder.
    csvFiles = dir(fullfile(resultsFolder, '*.csv'));

    % Skip the timepoint if no CSV files are available.
    if isempty(csvFiles)
        fprintf('No CSV files found in %s\n', resultsFolder);
        continue;
    end


    % Loop through each CSV file found in the current timepoint.
    for i = 1:numel(csvFiles)

        % Construct the full path to the current CSV file.
        filePath = fullfile(resultsFolder, csvFiles(i).name);


        % Read the CSV file into a MATLAB table.
        % If reading fails, display a warning and continue to the next file.
        try
            T = readtable(filePath);
        catch
            warning('Could not read file: %s', csvFiles(i).name);
            continue;
        end


        % Extract the image/sample name from the CSV filename.
        % The file extension is removed, and the remaining filename is used
        % as the image identifier in the combined dataset.
        [~, sampleName, ~] = fileparts(csvFiles(i).name);


        % Check whether the imported table contains the required Area column.
        % If the column is missing, the file cannot be processed and is
        % skipped.
        if ismember('Area', T.Properties.VariableNames)

            % Extract the first value from the Area column.
            % This assumes that each CSV contains the relevant measurement
            % in its first row.
            areaValue = T.Area(1);

        else

            % Display a warning if the required Area column is missing.
            warning('No Area column in %s', csvFiles(i).name);
            continue;

        end


        % Create a new table row containing the image name, area
        % measurement, and corresponding timepoint.
        newRow = table({sampleName}, areaValue, {timepointName}, ...
                       'VariableNames', {'Image', 'Area', 'Timepoint'});


        % Append the new measurement to the combined dataset.
        combinedData = [combinedData; newRow];

    end
end


% Sort the combined dataset by timepoint and image name.
% This makes the output easier to navigate and compare across measurements.
combinedData = sortrows(combinedData, {'Timepoint', 'Image'});


% Export the combined table to an Excel file.
% If the output file already exists, it will be overwritten.
writetable(combinedData, outputFile);


% Display a confirmation message including the location of the output file.
fprintf('Combined data from all timepoints saved to:\n%s\n', outputFile);