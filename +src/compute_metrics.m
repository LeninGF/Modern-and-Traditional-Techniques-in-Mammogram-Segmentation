function [dice, jaccard, precision, recall, f1_score] = compute_metrics(gt, pred)
% compute_metrics
% This function calculates main segmentation matrics like dice, jaccard,
% precision, recall and f1 score between the manual segmentation of
% pectoral muscle and the predicted mask using zero shot learning with
% MedSam with human in the loop
% 
% INPUTS: 
%   gt : logical grount truth mask of pectoral muscle. 
%   pred : logical predicted mask of pectoral muscle.
%
%   
% RESULTS - A scalar struct with the processing results.
%
% 
%
%--------------------------------------------------------------------------
% Author: 
%   - Maria G. Perez (maria.perez@epn.edu.ec)
%   - Lenin G. Falconi (lenin.falconi@epn.edu.ec)
%
%--------------------------------------------------------------------------
    
%pasamos greound truth (gt), y la imagen pred
% verificar binarización
    gt = logical(gt);
    pred = logical(pred);

    TP = sum(pred(:) & gt(:));
    FP = sum(pred(:) & ~gt(:));
    FN = sum(~pred(:) & gt(:));

    % calculamos Dice
    dice = (2 * TP) / (2 * TP + FP + FN + eps);

    % Calculamos IoU (Jaccard)
    jaccard = TP / (TP + FP + FN + eps);

    % calculamos Precision
    precision = TP / (TP + FP + eps);

    % Calculamos Recall
    recall = TP / (TP + FN + eps);

    % Calculamos F1 Score
    f1_score = 2 * (precision * recall) / (precision + recall + eps);
end