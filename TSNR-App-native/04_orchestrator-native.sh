#!/bin/bash
# Orchestrator script - each script handles its own parallelism

echo "Step 1: Copying files..."
cat sub_list.txt | xargs -P 5 -I {} bash 01_copy_files_for_app-native.sh {}

echo "Step 2: Calculating tSNR..."
cat sub_list.txt | xargs -P 20 -I {} bash 02_calculateTSNR-native.sh {}

echo "Step 3: Subsampling..."
bash 03_subsample-native.sh  # Don't use xargs - it already handles all subjects

echo "All done!"