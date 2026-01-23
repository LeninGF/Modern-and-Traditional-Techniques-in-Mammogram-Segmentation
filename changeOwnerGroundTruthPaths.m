% % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % 
% Updates the paths of the labelled data delivered by researchers
% Uncomment to apply
% Update directory paths correspondingly
% Coder: Lenin GF
% This script uses function updateGroundTruthPaths
% % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % 


% changing paths for owner1
% groundTruthFilePath = fullfile(matlabdrive, "MatLabProjects\PectoralMuscleSegmentation\labelOwner1\groundTruthMed.mat"); 
% newDirSource = fullfile(matlabdrive, "MatLabProjects\PectoralMuscleSegmentation\labelOwner1\label_Owner1_data");
% newDirLabel = fullfile(matlabdrive, "MatLabProjects\PectoralMuscleSegmentation\labelOwner1\LabelData");
% unresolvedPathsOw1 = src.updateGroundTruthPaths(groundTruthFilePath, newDirSource, newDirLabel);

% changing paths for owner2

% groundTruthFilePath = fullfile(matlabdrive, "MatLabProjects\PectoralMuscleSegmentation\labelOwner2\groundTruthMed_Owner2.mat"); 
% newDirSource = fullfile(matlabdrive, "MatLabProjects\PectoralMuscleSegmentation\labelOwner2\label_Owner2_data");
% newDirLabel = fullfile(matlabdrive, "MatLabProjects\PectoralMuscleSegmentation\labelOwner2\LabelData");
% unresolvedPathsOw2 = src.updateGroundTruthPaths(groundTruthFilePath, newDirSource, newDirLabel);

% changing paths for owner3
% groundTruthFilePath = fullfile(matlabdrive, "MatLabProjects\PectoralMuscleSegmentation\labelOwner3\groundTruthMed_owner3.mat"); 
% newDirSource = fullfile(matlabdrive, "MatLabProjects\PectoralMuscleSegmentation\labelOwner3\label_Owner3_data");
% newDirLabel = fullfile(matlabdrive, "MatLabProjects\PectoralMuscleSegmentation\labelOwner3\LabelData");
% unresolvedPathsOw3 = src.updateGroundTruthPaths(groundTruthFilePath, newDirSource, newDirLabel);

% changing paths for owner4
groundTruthFilePath = fullfile(matlabdrive, "MatLabProjects\PectoralMuscleSegmentation\labelOwner4\groundTruthMed.mat"); 
newDirSource = fullfile(matlabdrive, "MatLabProjects\PectoralMuscleSegmentation\labelOwner4\label_Owner4_data");
newDirLabel = fullfile(matlabdrive, "MatLabProjects\PectoralMuscleSegmentation\labelOwner4\LabelData");
unresolvedPathsOw4 = src.updateGroundTruthPaths(groundTruthFilePath, newDirSource, newDirLabel);

% Verificar que la variable unresolvedPathOwX devuelva 0x0 string para
% confirmar que los cambios fueron correctos
