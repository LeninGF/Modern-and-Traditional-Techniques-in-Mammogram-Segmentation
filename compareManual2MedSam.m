% compareManual2MedSam
%
%   This script produces the second image of our paper. It compares the 
%   manual segmentation obtained with Medical Image Labeler from MATLAB
%   to the predicted Mask using MedSAM in Medical Image Labeler.
%   The case used is mdb048rm
% %
%   Inputs (optional):
%     - gt_path : path to the manually labelled pectoral muscle image in
%       png. It is recommended to export from Medical Image Labeller as
%       png.
%     - predicted_path : path the exported segmentation mask of the 
%       pectoral muscle for the same case.
%     - forced_name : if not detected correctly name of mammogram case can
%     be input manually
%
%   Outputs / Side effects:
%     - Produces 3 Figures: they only differ in their titles. Figure 3 was
%     used in the paper.
%
%   Requirements:
%     - MATLAB release or toolbox dependencies (e.g., Image Processing Toolbox).
%
%   Author:
%     Lenin Falconi (lenin.falconi@epn.edu.ec) — 2025-12-05
%
%   

% Load path to case 48 ground truth and predicted mask
gt_path = "D:\entea\ArticlesWriting\CSI2838\presentation\figures_ppt\case48_GT.png";
predicted_path = "D:\entea\ArticlesWriting\CSI2838\presentation\figures_ppt\case48_medSAM.png";

img1 = imread(gt_path);
img2 = imread(predicted_path);

 % Check the size of the Masks and adjust if necessary
if ~isequal(size(img1), size(img2))
    % 2-D case:
    img2 = imresize(img2, size(img1), 'nearest');
end
% 
[~,name,~] = fileparts(gt_path);
forced_name = "mdb048rm";
% Rotate images to align vertically
img1_rotated = imrotate(img1, -90); % Rotate first image by 90 degrees
img2_rotated = imrotate(img2, -90); % Rotate second image by 90 degrees
% 
% % Display the images for comparison
figure;
subplot(1, 2, 1);
imshow(img1_rotated); % original image
title(sprintf('a) Manual Segmentation Mask of %s', forced_name));
subplot(1, 2, 2);
imshow(img2_rotated);
title('b) MedSAM prediction');
figure;
imshowpair(img1_rotated, img2_rotated,'montage');
title('Manual Segmentation Mask (left) and MedSAM predicted Mask in ZSL (right)');
figure;
imshowpair(img1_rotated, img2_rotated,'montage');
title('Visual Comparison of Manual Segmentation Mask and MedSAM predicted Mask');

