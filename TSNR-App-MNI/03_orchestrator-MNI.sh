#!/bin/bash
#orchestrator script to launch the copy files and tsnr calculation scripts for all subjects in sub_list.txt

cat sub_list.txt | xargs -n 1 -P 5 -I {} bash 01_copy_files_app-MNI.sh {}

cat sub_list.txt | xargs -n 1 -P 20 -I {} bash 02_calculateTSNR-MNI.sh {}

