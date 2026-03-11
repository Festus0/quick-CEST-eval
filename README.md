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

## Overview

The quick-CEST-eval toolbox is designed for researchers and clinicians working with Chemical Exchange Saturation Transfer (CEST) MRI data. It provides a set of MATLAB scripts and functions to facilitate the analysis and visualisation of CEST MRI data, allowing for efficient evaluation of Z-spectra and saturation transfer effects.

## Installation

To use this toolbox, ensure you have MATLAB installed on your system. Clone this repository to your local machine using the following command:

```bash
git clone <repository-url>
```

Navigate to the cloned directory and add it to your MATLAB path:

```matlab
addpath(genpath('<path-to-cloned-repository>'))
```

## Expected Bruker Input Structure

The toolbox expects the input data to be organised in a specific Bruker format. The directory should contain the following files:

- `2dseq`: The main image data file.
- `method`: Contains metadata about the acquisition method.
- `acqp`: Contains acquisition parameters.
- `reco`: Contains reconstruction parameters.
- `visu_pars`: Contains visualisation parameters.

Ensure these files are present in the directory you select during the analysis process.

## Step-by-Step Usage

1. **Open MATLAB**: Start MATLAB on your computer.

2. **Run the Main Script**: Execute the main analysis script by typing the following command in the MATLAB command window:
   ```matlab
   CEST_analysis
   ```

3. **Select Acquisition Directory**: When prompted, select the directory containing your Bruker CEST MRI data.

4. **Choose Transfer Sign**: Decide whether to use a positive or negative transfer sign based on your experimental setup.

5. **Set R2 and Regularisation Factors**: Input the R2 factor to suppress noisy Z-spectra and the regularisation factor for smoothing.

6. **Morphological Reference**: If available, select the directory containing the anatomical reference image.

7. **ROI Selection**: Choose whether to use a pre-existing ROI file or manually select ROIs for analysis.

8. **Analysis and Visualisation**: The script will process the data and generate visualisations of Z-spectra and saturation transfer maps.

9. **Save Results**: The results, including figures and statistical data, will be saved in a 'Results' directory within your selected acquisition directory.

## Future Improvements

- Modularise the main analysis script (`CEST_analysis.m`) to separate data loading, processing, and visualisation into distinct functions.
- Enhance error handling and user input validation across scripts.
- Add unit tests for critical functions to ensure robustness.
