# quick-CEST-eval

A MATLAB toolbox for quick evaluation of Chemical Exchange Saturation Transfer (CEST) MRI data. This toolbox provides scripts and functions to process and analyse CEST MRI data efficiently.

## Files Overview

- **CEST_analysis.m**: The main script for analysing CEST MRI data. It guides the user through data loading, processing, and visualisation.
- **readBruker.m**: A function to load Bruker format MRI data.
- **thresh_tool.m**: A GUI tool for interactively selecting intensity levels for image thresholding.
- **distinguishable_colors.m**: A utility to generate a set of perceptually distinct colours for plotting.
- **freezeColors.m**: A function to lock the colours of an image to the current colormap, useful for displaying multiple images with different colormaps in the same figure.
- **find_newline.m**: A helper function to find the newline character in a string.
- **cest_colormap.mat**: Contains the colormap used for CEST data visualisation.
- **iopa_pH_map.mat**: Contains pH mapping data for analysis.

## Usage Instructions

1. Open MATLAB.
2. Run the main analysis script by executing:
   ```matlab
   CEST_analysis
   ```
3. Follow the on-screen prompts to select directories and input parameters for your analysis.

## Future Improvements

- Modularise the main analysis script (`CEST_analysis.m`) to separate data loading, processing, and visualisation into distinct functions.
- Enhance error handling and user input validation across scripts.
- Add unit tests for critical functions to ensure robustness.
