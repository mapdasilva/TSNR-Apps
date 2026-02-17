#!/bin/bash

# ============================
# Define root path manually
# ============================
SUBJECT_ID="$1"
ROOT_PATH="/mnt/f/MiguelWorkbench/00_raw_and_derivatives/01_fMRIprep/${SUBJECT_ID}/sub-${SUBJECT_ID}/func"

# ============================
# Check input
# ============================
if [ -z "$1" ]; then
    echo "Usage: $0 <SUBJECT_ID>"
    echo "Example: $0 BSCMR014"
    exit 1
fi

# ============================
# Find subject file
# ============================
input_file=$(find "${ROOT_PATH}" -type f -name "sub-${SUBJECT_ID}_task-ISC_space-MNI152NLin6Asym_res-2_desc-preproc_bold.nii.gz" | head -n 1)

echo ${input_file}

if [ -z "$input_file" ]; then
    echo "No preprocessed BOLD file found for subject ${SUBJECT_ID}"
    exit 1
fi

# ============================
# Prepare output names
# ============================
base=$(basename "$input_file" .nii.gz)
dir=$(dirname "$input_file")

mean_file="${dir}/${base}_mean.nii.gz"
std_file="${dir}/${base}_std.nii.gz"
tsnr_file="${dir}/${base}_tsnr.nii.gz"

# ============================
# Check destination FIRST
# ============================
dest_dir="/mnt/f/MiguelWorkbench/apps/TSNR-App-native/data_native"
dest_tsnr="${dest_dir}/${SUBJECT_ID}/$(basename ${tsnr_file})"

if [[ -f "$dest_tsnr" ]]; then
    echo "tSNR already exists for ${SUBJECT_ID} in destination"
    exit 0
fi

echo "Processing ${input_file}"

# ============================
# Compute tSNR
# ============================
fslmaths "$input_file" -Tmean "$mean_file"
fslmaths "$input_file" -Tstd "$std_file"
fslmaths "$mean_file" -div "$std_file" "$tsnr_file"

# Cleanup
rm -f "$mean_file" "$std_file"

[ ! -d "${dest_dir}/${SUBJECT_ID}" ] && mkdir -p "${dest_dir}/${SUBJECT_ID}"
mv "$tsnr_file"  "${dest_dir}/${SUBJECT_ID}"

echo "Done: ${dest_tsnr}"