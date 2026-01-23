% Preprocessing Script
%
%   This script produces the Image Enhancement Pipeline Figure of the paper
%   It shows how the MIAS original mammogram is improved by applying our
%   proposed methodology. By default, image index 5 is used. However, the
%   script allows to run on any random image from the MIAS dataset
% 
%
%   Inputs: 
%     - random_img_files: folder containing all *.pgm MIAS database images
%     - random_index: an index to point to an specific sample from MIAS
%     - baseProcessedFolder: points to the folder containing the
%     preprocessed images from MIAS. Our methodology adds
%     _img_processed.png to the original name to facilitate search.
%     Alternatively, instead of pointing to the preprocessed image store in
%     hard disk, it can be read from using the src.preprocessing_mias
%     function by recieving results.img_processed
%   Outputs / Side effects:
%     Produces a figure showing the 5 stages of the preprocessing pipeline.
%
%   Requirements:
%     - preprocessing_mias.m function stored in +src/
%
%   Author:
%     Lenin G. Falconi (lenin.falconi@epn.edu.ec) — 2025-12-05
%
%   See also: preprocessing_mias.m


random_img_files = dir('D:\Datasets\miasdbv1.21\MIASDBv1.21\*.pgm');
% random_index = randi(length(random_img_files));
% random_index = 292;
random_index = 5;
random_img_path = fullfile(random_img_files(random_index).folder, random_img_files(random_index).name);
file_name = random_img_files(random_index).name; 
disp(file_name);

baseProcessedFolder = 'D:\entea\MATLAB Drive\MatLabProjects\PectoralMuscleSegmentation\processedMias';

[~, name, ~] = fileparts(file_name);
newName = [name '_img_processed.png'];
processedPath = fullfile(baseProcessedFolder, newName);
disp(processedPath);

img1 = imread(processedPath);
img2 = imread(random_img_path);

% Rotate images to align vertically
img1_rotated = imrotate(img1, 90); % Rotate first image by 90 degrees
img2_rotated = imrotate(img2, 90); % Rotate second image by 90 degrees

results = src.preprocessing_mias(img2); % original image

binary_mask = imrotate(results.roi, 90);
roi_img = imrotate(results.img_roi, 90);
unsharp_mask = imrotate(results.B, 90);
% Display the images for comparison
figure;
subplot(1, 5, 1);
imshow(img2_rotated); % original image
title(sprintf('a) Original Image:\n%s', file_name));
subplot(1, 5, 2);
imshow(binary_mask);
title('b) Binary Mask');
subplot(1,5,3);
imshow(roi_img);
title('c) Region of Interest');
subplot(1,5,4);
imshow(unsharp_mask);
title("d) Laplacian Kernel")
subplot(1,5,5);
imshow(img1_rotated);
title('e) Enhanced Image');
