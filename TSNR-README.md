# TSNR App Suite

This repository contains scripts and apps to calculate **Temporal Signal-to-Noise Ratio (TSNR)** for structural MRI data, and to perform **manual QC of skull-stripping**.

---

## App Versions

### 1. **TSNR-App-original (Leonardo)**
- Original setup by Leonardo.
- Depends on `sub_list.txt` for generating `QC_summary.csv`.
- Calculates TSNR on the provided dataset.
- May crash with high-resolution native-space images (0.5mm voxel).
- But is set to process only MNI images

---

### 2. **TSNR-App-MNI (Miguel tweaks)**
- Adjusted version of the original app.
- Still outputs the same results as the original TSNR calculation.
- Minor changes:
  - Auto-discovers subjects inside the `data_MNI/` folder.
  - Checks for subjects in `QC_summary_MNI.csv`, skips those already done, adds those not done.
  - The R script includes an exclusion function to exclude outliers from the visualization e.g., BSCMR075
  - Removed dependency on `sub_list.txt`.

---

### 3. **TSNR-App-native (Recommended)**
- Designed for **manual QC of skull-stripping** in native-space images.
- Uses **subsampled images** to avoid crashing due to large file sizes (subsamp2 - from 0.5mm becomes 1mm res).
- Displays **T1w native + brain mask native overlay**:
  - Grey = T1w MRI
  - Orange = brain mask
  - The mask should fully cover the brain.
- Automatically:
  - Discovers all subjects from `data_native/`
  - Generates `QC_summary_native.csv` on every run
  - Shows progress messages for subjects found vs processed
  - Fixes SVG path handling (`^.*data_native/`)
  - TSNR(MNI) is overlaid on MNI T1w+brain mask (same TSNR output as original_Leonardo app)

---

## Installation

1. Make sure R (>= 4.x) is installed.
2. Install required packages:

```r
install.packages(c("shiny", "tidyverse", "plotly"))
# Optional for NIfTI handling:
install.packages("RNifti")
