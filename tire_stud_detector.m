%% Lab 9: Tire Stud Detector
clear; clc; close all;

lab9Folder = fileparts(mfilename('fullpath'));
imageFiles = {'studded_tire.jpeg', 'summer_tire.jpg'};

outputDir = fullfile(lab9Folder, 'screenshots');
if ~isfolder(outputDir)
    mkdir(outputDir);
end

% Starting settings for images resized to half their original size.
resizeScale = 0.5;
minBrightness = 0.50;
minLocalContrast = 0.08;
minArea = 4;
maxArea = 120;
minCircularity = 0.60;
maxEccentricity = 0.85;
minStudCount = 11;

for i = 1:numel(imageFiles)

    %% 1) Read and resize the image
    imagePath = fullfile(lab9Folder, imageFiles{i});
    if ~isfile(imagePath)
        error('Missing %s. Upload it beside tire_stud_detector.m.', ...
            imageFiles{i});
    end

    I = imresize(imread(imagePath), resizeScale);

    %% 2) Convert to grayscale
    if size(I, 3) == 3
        Igray = im2double(rgb2gray(I));
    else
        Igray = im2double(I);
    end

    %% 3) Isolate the dark tire area
    darkThreshold = graythresh(Igray);
    tireMask = Igray <= darkThreshold;

    % Join small gaps, keep the largest region, and fill interior holes.
    tireMask = imclose(tireMask, strel('disk', 4, 0));
    tireMask = bwareafilt(tireMask, 1);
    tireMask = imfill(tireMask, 'holes');

    % Exclude the edge of the mask to reduce background detections.
    tireMask = imerode(tireMask, strel('disk', 3, 0));
    if ~any(tireMask(:))
        error('No usable tire area found in %s.', imageFiles{i});
    end

    %% 4) Detect and clean bright candidates inside the tire
    localBackground = imgaussfilt(Igray, 4);
    localContrast = Igray - localBackground;

    cand = tireMask & (Igray >= minBrightness) & ...
        (localContrast >= minLocalContrast);

    cand = imfill(cand, 'holes') & tireMask;
    cand = bwareaopen(cand, minArea, 8);

    %% 5) Measure connected components
    CC = bwconncomp(cand, 8);
    stats = regionprops(CC, 'Area', 'Perimeter', 'Eccentricity');

    %% 6) Keep small, round components
    studMask = false(size(cand));
    studCount = 0;

    for k = 1:numel(stats)
        area = stats(k).Area;
        perimeter = stats(k).Perimeter;

        if area < minArea || area > maxArea || perimeter <= 0
            continue;
        end

        circularity = 4 * pi * area / perimeter^2;
        if circularity >= minCircularity && ...
                stats(k).Eccentricity <= maxEccentricity
            studMask(CC.PixelIdxList{k}) = true;
            studCount = studCount + 1;
        end
    end

    %% 7) Classify based on the number of accepted components
    if studCount >= minStudCount
        tireLabel = 'STUDDED TIRE';
    else
        tireLabel = 'NON-STUDDED TIRE';
    end

    fprintf('%s: %s | Detected studs: %d\n', ...
        imageFiles{i}, tireLabel, studCount);

    %% 8) Show and save the result
    fig = figure('Color', 'w', 'Position', [100 100 1250 450]);

    subplot(1,3,1);
    imshow(I);
    title(imageFiles{i}, 'Interpreter', 'none');

    subplot(1,3,2);
    imshow(cand);
    title('Candidate studs');

    subplot(1,3,3);
    imshow(I);
    hold on;
    if studCount > 0
        visboundaries(studMask, 'Color', 'g', 'LineWidth', 0.7);
    end
    title(sprintf('%s (%d detected)', tireLabel, studCount));
    hold off;

    [~, imageBaseName] = fileparts(imageFiles{i});
    exportgraphics(fig, fullfile(outputDir, [imageBaseName '_result.png']));
end

fprintf('Figures saved to %s\n', outputDir);