% UPDATEGROUNDTRUTHPATHS Update stored file paths inside a ground-truth MAT file.
%   Coder: LeninGF
%   unresolvedPaths = updateGroundTruthPaths(groundTruthFile, newDirSource, newDirLabel)
%
%   Description:
%   Load the ground-truth object variable gTruthMed from groundTruthFile, attempt
%   to remap image (DataSource) and label (LabelData) file paths using the
%   original root and the provided new directories, display any unresolved paths,
%   and save the (possibly updated) gTruthMed back to groundTruthFile.
%
%   Inputs:
%     groundTruthFile  - Path to .mat file containing variable gTruthMed (char or string).
%     newDirSource     - New directory to use as root for source/image files (char or string).
%     newDirLabel      - New directory to use as root for label/pixel files (char or string).
%
%   Output:
%     unresolvedPaths  - Cell array (or string array) of paths that could not be resolved
%                        by changeFilePaths for the last update. Nonempty entries require
%                        manual correction.
%
%   Notes:
%   - The function inspects only the first stored path to determine the original root.
%   - Make a backup of groundTruthFile before running; the MAT file is overwritten.
%   - Use fullfile to provide portable directory inputs.

function unresolvedPaths = updateGroundTruthPaths(groundTruthFile, newDirSource, newDirLabel)
   
    % OldSource: "D:\entea\MatLabProjects\PectoralMuscleSegmentation\processedMias\mdb001lm_img_processed.png"
    % newDir_Source: D:\entea\MATLAB Drive\MatLabProjects\PectoralMuscleSegmentation\processedMias
    % OldLabel : "D:\entea\MatLabProjects\PectoralMuscleSegmentation\segmentationLabels\PectoralMuscleLabelingSession\LabelData\mdb133lx_img_processed.mat"
    % newDir_label: D:\entea\MATLAB Drive\MatLabProjects\PectoralMuscleSegmentation\segmentationLabels\PectoralMuscleLabelingSession\LabelData
    % groundTruth object path: "segmentationLabels\PectoralMuscleLabelingSession\groundTruthMed.mat"
    
   % Load the ground truth object
    load(groundTruthFile, 'gTruthMed');
    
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
    
    save(groundTruthFile, 'gTruthMed');

end