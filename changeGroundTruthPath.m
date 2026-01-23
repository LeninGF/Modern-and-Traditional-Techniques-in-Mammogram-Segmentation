% CHANGEGROUNDTRUTHPATH
%   Description:
%   This script was used to write the basic logic and test the correct
%   functioning of the steps to update the paths of a Medical Ground Truth
%   Object. This logic was implemented and extended in
%   updateGroundTruthPaths.m function which is used in 
%   changeOwnerGroundTruthPaths.m to update the paths from the Medical 
%   Ground Truth Objects of each collaborators to the Master File

groundTruthFilePath = fullfile(matlabdrive, "MatLabProjects\PectoralMuscleSegmentation\segmentationLabels\PectoralMuscleLabelingSession\groundTruthMed.mat"); 
newDirSource = fullfile(matlabdrive, "MatLabProjects\PectoralMuscleSegmentation\processedMias");
newDirLabel = fullfile(matlabdrive, "MatLabProjects\PectoralMuscleSegmentation\segmentationLabels\PectoralMuscleLabelingSession\LabelData");
% unresolvedPaths = updateGroundTruthPaths(groundTruthFilePath, newDirSource, newDirLabel);

% Load the ground truth object
load(groundTruthFilePath, 'gTruthMed');

% Display old paths
sourcePaths = gTruthMed.DataSource.Source;
disp('Source paths:');
disp(sourcePaths);

labelPaths = gTruthMed.LabelData;
disp('Label paths:');
disp(labelPaths);

[currentPathDataSource, ~,~] = fileparts(sourcePaths{1});
currentPathDataSource = string(currentPathDataSource);
newPathDataSource = fullfile(newDirSource);
alternativePaths = [currentPathDataSource newPathDataSource];

unresolvedPaths = changeFilePaths(gTruthMed,alternativePaths);
disp('Source Paths Unresolved');
disp(unresolvedPaths);

[currentPathPixels, ~,~] = fileparts(labelPaths{1});
currentPathPixels = string(currentPathPixels);
newPathPixels = fullfile(newDirLabel);

alternativePaths = [currentPathPixels newPathPixels];
unresolvedPaths = changeFilePaths(gTruthMed, alternativePaths);
disp('Label Paths Unresolved');
disp(unresolvedPaths);

save(groundTruthFilePath, 'gTruthMed');