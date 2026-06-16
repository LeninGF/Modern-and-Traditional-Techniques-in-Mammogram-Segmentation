% Evaluate Human in the Loop Zero Shot Med Sam Performance on 
% Pectoral Muscle Segmentation
%   This script evaluates the performance of the MedSam predicted pectoral
%   muscle segmentation tasks with respect to the ground truth labeled.
%   Since the order is not the same in both Medical Ground Truth Objects,
%   the name of each case is used to search the corresponding masks. The
%   Medical Ground Truth Objects are loaded and used as logical masks to
%   calculate the different performance scores.
% 
%   Coder: Lenin G. Falconi (lenin.falconi@epn.edu.ec)
%   Date 2025-11-27
%   Initial Script Deep Seek (reasoning model same date)
%   Adapted and corrected by author
% 
%   INPUTS
%       - GT : path to medical image labeler ground truth containing manual
%       labelling of pectoral muscle
%       - S : path to medical image labeler predicted mask
%   OUTPUTS
%       - segmentation_evaluation_results.mat : saves segmentation results to
%       .mat file including the results table, a summary of statistical
%       performance, dice scores, jaccard scores, precision, recall, f1 and 
%       hausdorfDistance scores 
%       - Produces comparative figures of the performance of MedSam wrt. manual
%       ground truth masks.
%           1. Segmentation Comparison Examples for worst, median and best
%           case scenario. Figure 4
%           2. Distribution of Segmenation Metrics. Figure 5.

% Load the ground truth data
GT = load("D:\entea\MATLAB Drive\MatLabProjects\PectoralMuscleSegmentation\mergedManualLabels\mergedGroundTruth.mat");
S = load("D:\entea\MATLAB Drive\MatLabProjects\PectoralMuscleSegmentation\ZeroShotMedicalSam\MedicalSamPectoralMuscle\groundTruthMed.mat");

manualGTruth = GT.gTruthMerged;
predictedGTruth = S.gTruthMed;

% Verify both objects have the same number of images
numImages = size(manualGTruth.LabelData, 1);
disp("Number of samples in Grount Truth:")
disp(numImages);
if size(predictedGTruth.LabelData, 1) ~= numImages
    error('Ground truth objects have different number of images');
end

% Initialize arrays to store metrics for each image
diceScores = zeros(numImages, 1);
jaccardScores = zeros(numImages, 1);
precisionScores = zeros(numImages, 1);
recallScores = zeros(numImages, 1);
hausdorffDistances = zeros(numImages, 1);

fprintf('Evaluating segmentation performance for Pectoral Muscle (PixelLabelID=1)\n');
fprintf('=====================================================================\n');

% Finding the PectoralMuscle Pixel Label ID
labelDefGT = manualGTruth.LabelDefinitions;
labelDefSAM = predictedGTruth.LabelDefinitions;
idx = find(strcmp(labelDefGT.Name, "PectoralMuscle"),1);
pixelLabel_PectoralMuscle_GT = labelDefGT.PixelLabelID(idx);
idx = find(strcmp(labelDefSAM.Name, "PectoralMuscle"),1);
pixelLabel_PectoralMuscle_SAM = labelDefSAM.PixelLabelID(idx);

for i_gt = 1:numImages
    % Check the File I am working in
    gt_sample = manualGTruth.LabelData{i_gt,1};
    % Find the idx in the predicted label by using name
    [~, gt_name, gt_ext] = fileparts(gt_sample);
    gt_filename  = [gt_name gt_ext];
    % some filenames in GT have a _1 in their name. Needs removal
    gt_filename_norm = regexprep(gt_name, "_1$", "");  % requires MATLAB R2016b+ for string + lookahead
    fprintf("Sample %d\n", i_gt);
    fprintf("Looking for file %s in MedSam Zero Shot\n", gt_filename_norm);
    % To find the corresponding file I need to get only basenames
    sam_files = string(predictedGTruth.LabelData);
    [~, sam_base_names, ~] = fileparts(sam_files);
    mask = sam_base_names == gt_filename_norm;
    i_sam = find(mask);
    
    if isempty(i_sam)
        warning('No corresponding file found for %s in MedSam Zero Shot', gt_filename_norm);
        continue; % Skip to the next iteration if no match is found
    end
    fprintf("Found corresponding mask %s in index %d\n", sam_base_names{i_sam}, i_sam);
    sam_sample = predictedGTruth.LabelData{i_sam,1};
        
    % Extract pixel label data for current image
    tmp_gt = load(gt_sample);
    gt_labels = tmp_gt.labels;
    manualMask = logical((gt_labels == pixelLabel_PectoralMuscle_GT));
    tmp_sam = load(sam_sample);
    sam_labels = tmp_sam.labels;
    predictedMask = logical((sam_labels == pixelLabel_PectoralMuscle_SAM));
    
    % Check the size of the Masks and adjust if necessary
    if ~isequal(size(manualMask), size(predictedMask))
        % 2-D case:
        predictedMask = imresize(predictedMask, size(manualMask), 'nearest');
        predictedMask = logical(predictedMask);
    end
       
    % Calculate metrics
    diceScores(i_gt) = dice(manualMask, predictedMask);
    jaccardScores(i_gt) = jaccard(manualMask, predictedMask);
    
    % Calculate precision and recall
    intersection = manualMask & predictedMask;
    truePositives = nnz(intersection);
    falsePositives = nnz(predictedMask & ~manualMask);
    falseNegatives = nnz(manualMask & ~predictedMask);
    
    precisionScores(i_gt) = truePositives / (truePositives + falsePositives + eps);
    recallScores(i_gt) = truePositives / (truePositives + falseNegatives + eps);
    
    % Calculate Hausdorff distance
    hausdorffDistances(i_gt) = calculateHausdorffDistance(manualMask, predictedMask);
    
    fprintf('Image %d: Dice=%.3f, IoU=%.3f, Precision=%.3f, Recall=%.3f, HD=%.3f\n', ...
            i_gt, diceScores(i_gt), jaccardScores(i_gt), precisionScores(i_gt), recallScores(i_gt), hausdorffDistances(i_gt));
end

% Calculate overall statistics
fprintf('\nOVERALL PERFORMANCE STATISTICS:\n');
fprintf('==============================\n');
fprintf('Dice Score:       Mean=%.3f ± %.3f, Median=%.3f\n', ...
        mean(diceScores), std(diceScores), median(diceScores));
fprintf('Jaccard (IoU):    Mean=%.3f ± %.3f, Median=%.3f\n', ...
        mean(jaccardScores), std(jaccardScores), median(jaccardScores));
fprintf('Precision:        Mean=%.3f ± %.3f, Median=%.3f\n', ...
        mean(precisionScores), std(precisionScores), median(precisionScores));
fprintf('Recall:           Mean=%.3f ± %.3f, Median=%.3f\n', ...
        mean(recallScores), std(recallScores), median(recallScores));
fprintf('Hausdorff Dist:   Mean=%.3f ± %.3f, Median=%.3f\n', ...
        mean(hausdorffDistances), std(hausdorffDistances), median(hausdorffDistances));

% Create comprehensive results table
resultsTable = table((1:numImages)', diceScores, jaccardScores, precisionScores, recallScores, hausdorffDistances, ...
    'VariableNames', {'ImageID', 'Dice', 'IoU', 'Precision', 'Recall', 'HausdorffDistance'});

statsMat = [ ...
    mean(diceScores),        std(diceScores),        median(diceScores),        min(diceScores),        max(diceScores); ...
    mean(jaccardScores),     std(jaccardScores),     median(jaccardScores),     min(jaccardScores),     max(jaccardScores); ...
    mean(precisionScores),   std(precisionScores),   median(precisionScores),   min(precisionScores),   max(precisionScores); ...
    mean(recallScores),      std(recallScores),      median(recallScores),      min(recallScores),      max(recallScores); ...
    mean(hausdorffDistances),std(hausdorffDistances),median(hausdorffDistances),min(hausdorffDistances),max(hausdorffDistances) ...
];

varNames = {'Mean','Std','Median','Min','Max'};                     % 5 variable names
rowNames = {'Dice','IoU','Precision','Recall','HausdorffDistance'}; % 5 row names

% Create table from matrix
summaryStats = array2table(statsMat, 'VariableNames', varNames, 'RowNames', rowNames);


fprintf('\nDetailed Summary Statistics:\n');
disp(summaryStats);

% Visualize some examples
visualizeExamples(manualGTruth, predictedGTruth, diceScores, 3);

% Helper function for Hausdorff distance calculation
function hd = calculateHausdorffDistance(mask1, mask2)
    % Get boundary points
    B1 = bwboundaries(mask1);
    B2 = bwboundaries(mask2);
    
    % If either mask is empty, return Inf
    if isempty(B1) || isempty(B2)
        hd = Inf;
        return;
    end
    
    % Extract boundary coordinates
    boundary1 = B1{1};
    boundary2 = B2{1};
    
    % Calculate pairwise distances
    D = pdist2(boundary1, boundary2);
    
    % Hausdorff distance
    d1 = max(min(D, [], 2));
    d2 = max(min(D, [], 1));
    hd = max(d1, d2);
end

% Helper function to visualize examples
% function visualizeExamples(manualGT, predictedGT, diceScores, numExamples)
%     [~, sortedIndices] = sort(diceScores);
% 
%     % Show worst, median, and best cases
%     indicesToShow = [sortedIndices(1), sortedIndices(round(length(diceScores)/2)), sortedIndices(end)];
% 
%     figure('Position', [100, 100, 1200, 400]);
% 
%     for i = 1:min(numExamples, length(indicesToShow))
%         idx = indicesToShow(i);
% 
%         % Extract masks
%         gt_sample = manualGT.LabelData{idx};
%         [~, gt_name, gt_ext] = fileparts(gt_sample);
%         gt_filename_norm = regexprep(gt_name, "_1$", "");
%         sam_files = string(predictedGT.LabelData);
%         [~, sam_base_names, ~] = fileparts(sam_files);
%         mask = sam_base_names == gt_filename_norm;
%         i_sam = find(mask);
%         sam_sample = predictedGT.LabelData{i_sam,1};
%         tmp_gt = load(gt_sample);
%         gt_labels = tmp_gt.labels;
%         manualMask = logical((gt_labels == 1));
%         tmp_sam = load(sam_sample);
%         sam_labels = tmp_sam.labels;
%         predictedMask = logical((sam_labels == 1));
% 
% 
% 
%         % Create overlay
%         overlay = zeros([size(manualMask), 3]);
%         overlay(:,:,1) = manualMask; % Red for manual
%         overlay(:,:,2) = predictedMask; % Green for MedSAM
% 
%         subplot(1, 3, i);
%         imshow(overlay);
% 
% 
%         % Determine case type
%         if i == 1
%             caseType = 'Worst';
%         elseif i == 2
%             caseType = 'Median';
%         else
%             caseType = 'Best';
%         end
% 
%         title(sprintf('%s Case (Image %d)\nDice: %.3f', caseType, idx, diceScores(idx)));
%         legend('Manual (Red)', 'MedSAM (Green)', 'Location', 'best'); % comment this to remove legend
%     end
% 
%     sgtitle('Segmentation Comparison Examples');
% end


function visualizeExamples(manualGT, predictedGT, diceScores, numExamples)
    [~, sortedIndices] = sort(diceScores);

    % Show worst, median, and best cases
    indicesToShow = [sortedIndices(1), sortedIndices(round(length(diceScores)/2)), sortedIndices(end)];

    figure('Position', [100, 100, 1200, 400]);

    for i = 1:min(numExamples, length(indicesToShow))
        idx = indicesToShow(i);

        % Extract masks
        gt_sample = manualGT.LabelData{idx};
        [~, gt_name, ~] = fileparts(gt_sample);
        gt_filename_norm = regexprep(gt_name, "_1$", "");
        sam_files = string(predictedGT.LabelData);
        [~, sam_base_names, ~] = fileparts(sam_files);
        mask = sam_base_names == gt_filename_norm;
        i_sam = find(mask, 1);
        sam_sample = predictedGT.LabelData{i_sam,1};

        % Load manual and predicted label structures
        tmp_gt = load(gt_sample);
        gt_labels = tmp_gt.labels;
        tmp_sam = load(sam_sample);
        sam_labels = tmp_sam.labels;

        % Convert to logical masks
        manualMask = logical(gt_labels == 1);
        predictedMask = logical(sam_labels == 1);

        % If original images are right - lateral oblique (mdb068rl_img_processed),
        % apply imrotate(...,-90) to both image and masks before visualization.
        % If original name of image are left - lateral oblique
        % (mdb247ll_img_processed), then flip image and rotate -90
        if contains(gt_name, "ll")
            % flip left-right then rotate
            manualMask = fliplr(manualMask);
            predictedMask = fliplr(predictedMask);
        end
        % Rotate masks to match orientation of rotated original images
        manualMask = imrotate(manualMask, -90);
        predictedMask = imrotate(predictedMask, -90);

        % If masks were logical, imrotate returns double; convert back
        manualMask = manualMask > 0.5;
        predictedMask = predictedMask > 0.5;

        % Create overlay (RGB)
        overlay = zeros([size(manualMask), 3]);
        overlay(:,:,1) = manualMask;      % Red for manual
        overlay(:,:,2) = predictedMask;   % Green for MedSAM

        ax = subplot(1, 3, i);
        imshow(overlay, 'Parent', ax);
        
        % Create invisible legend entries (colored rectangles)
        p1 = patch(ax, 'XData', -10, 'YData', -10, 'FaceColor', [1 0 0], 'EdgeColor', 'none');
        p2 = patch(ax, 'XData', -10, 'YData', -10, 'FaceColor', [0 1 0], 'EdgeColor', 'none');
        p1.DisplayName = 'Manual (Red)';
        p2.DisplayName = 'MedSAM (Green)';
        p1.Annotation.LegendInformation.IconDisplayStyle = 'on';
        p2.Annotation.LegendInformation.IconDisplayStyle = 'on';

        % Determine case type
        if i == 1
            caseType = 'Worst';
        elseif i == 2
            caseType = 'Median';
        else
            caseType = 'Best';
        end

        % title(ax, sprintf('%s Case (Image %d)\nDice: %.3f', caseType, idx, diceScores(idx))); % shows idx case
        % If gt_filelename_norm is a string or char vector:
        displayName = erase(gt_filename_norm, "_img_processed");
        title(ax, sprintf('%s %s\nDice: %.3f', caseType, displayName, diceScores(idx)), 'Interpreter', 'none');

        legend(ax, [p1 p2], 'Location', 'best');
    end

    sgtitle('Segmentation Comparison Examples');
end

% Save results
% save('segmentation_evaluation_results.mat', 'resultsTable', 'summaryStats', 'diceScores', 'jaccardScores', ...
     % 'precisionScores', 'recallScores', 'hausdorffDistances');

fprintf('\nResults saved to segmentation_evaluation_results.mat\n');

% Optional: Create box plot of metrics
figure;
metricsMatrix = [diceScores, jaccardScores, precisionScores, recallScores];
boxplot(metricsMatrix, 'Labels', {'Dice', 'IoU', 'Precision', 'Recall'});
ylabel('Score');
title('Distribution of Segmentation Metrics');
grid on;

% Optional: Correlation analysis between metrics
fprintf('\nCORRELATION ANALYSIS:\n');
fprintf('====================\n');
corrMatrix = corrcoef([diceScores, jaccardScores, precisionScores, recallScores, hausdorffDistances]);
corrTable = array2table(corrMatrix, ...
    'VariableNames', {'Dice', 'IoU', 'Precision', 'Recall', 'Hausdorff'}, ...
    'RowNames', {'Dice', 'IoU', 'Precision', 'Recall', 'Hausdorff'});
disp(corrTable);