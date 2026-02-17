TSNR-App-original_Leonardo: the app as it was set-up initially by Leonardo
TSNR-App-MNI: set up by Miguel and with some tweaks, but should give the same output

TSNR-App-native: what we actually want to use to check skull stripping manually, as in the T1w+mask viewer we still have the skull and the overlay of the brain mask - these should align and the mask (orange) should cover the brain (grey MRI image). As the native images were subsampled, due to the large size of the original files with 0.5mm voxel resolution, and the fact that they made the app crash.

The app is designed to copy the needed files into a data folder,
Calculate TSNR
and,
in the -native case, subsample to reduce file size.


TSNR_original - for the R script it was dependent on the sub_list.txt to generate the QC_summary.csv - for the TSNR_MNI i changed that so that it just looks at the subjects inside the data folder, and always regenerates the QC_summary regardless if it's already done.

Also, I will removed the subject name from the plot, so that we can see better.

✅ Auto-discovers all subjects from data_native/ directory
✅ Always regenerates QC_summary_native.csv on every run
✅ Removed dependency on sub_list.txt
✅ Added progress messages showing subjects found vs. successfully processed
✅ Fixed SVG path to use "^.*data_native/" instead of the dynamic pattern