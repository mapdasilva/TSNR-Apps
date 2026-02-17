#!/bin/bash


SUB_ID=$1

root="/mnt/f/MiguelWorkbench/00_raw_and_derivatives/01_fMRIprep"

T1w_DIR="${root}/${SUB_ID}/sub-${SUB_ID}/anat"

T1w_image_MNI=${T1w_DIR}/sub-${SUB_ID}_space-MNI152NLin6Asym_res-2_desc-preproc_T1w.nii.gz
T1w_mask_MNI=${T1w_DIR}/sub-${SUB_ID}_space-MNI152NLin6Asym_res-2_desc-brain_mask.nii.gz
segmentation_MNI=${T1w_DIR}/sub-${SUB_ID}_space-MNI152NLin6Asym_res-2_dseg.nii.gz


confounds=${root}/${SUB_ID}/sub-${SUB_ID}/func/sub-${SUB_ID}_task-ISC_desc-confounds_timeseries.tsv

carpet_plot=${root}/${SUB_ID}/sub-${SUB_ID}/figures/sub-${SUB_ID}_task-ISC_desc-carpetplot_bold.svg

dest_dir="/mnt/f/MiguelWorkbench/apps/TSNR-App-MNI/data_MNI"
[ ! -d "${dest_dir}/${SUB_ID}" ] && mkdir -p "${dest_dir}/${SUB_ID}"

cp ${T1w_image_MNI} "${dest_dir}/${SUB_ID}"
cp ${T1w_mask_MNI} "${dest_dir}/${SUB_ID}"
cp ${carpet_plot} "${dest_dir}/${SUB_ID}"
cp ${segmentation_MNI} "${dest_dir}/${SUB_ID}"
cp ${confounds} "${dest_dir}/${SUB_ID}"