# Lab 9 — Tire Stud Detection

**Mahir Foysol Chowdhury**  
Mathematical Algorithms (DSP) — Image Processing Labs

## Run the detector

Keep `tire_stud_detector.m`, `studded_tire.jpeg`, and `summer_tire.jpg`
in the same folder. Open the script in MATLAB with Image Processing
Toolbox and click Run.

## Preprocessing and segmentation

The script resizes each image to half its original dimensions and
converts it to grayscale. It uses Otsu's threshold to find dark pixels,
keeps the largest dark region, and fills holes to form the tire mask.
A small erosion reduces detections along the mask boundary.

## Candidate detection and counting

The script looks for bright pixels inside the tire mask that are also
brighter than their local Gaussian-smoothed background. It fills small
holes in the candidate mask and removes tiny components. For each
remaining component, it uses area, circularity, and eccentricity to
check whether the component resembles a stud.

## Results

The script classifies a tire as studded when it detects at least
11 qualifying components. Green outlines show accepted detections.

| Image | Detected studs | Predicted class |
| --- | ---: | --- |
| `studded_tire.jpeg` | [count] | [class] |
| `summer_tire.jpg` | [count] | [class] |

![Studded tire detection](screenshots/studded_tire_result.png)

![Summer tire detection](screenshots/summer_tire_result.png)

## Limitation

Small, round reflections can resemble studs. Worn or shadowed studs
can be too dim to detect. The area limits are measured after resizing,
so changing the resize scale can change the count.
