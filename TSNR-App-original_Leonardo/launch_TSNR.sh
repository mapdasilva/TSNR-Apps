#!/bin/bash

cat sub_list.txt | xargs -n 1 -P 5 -I {} bash copy_files_for_app.sh {}

cat sub_list.txt | xargs -n 1 -P 20 -I {} bash calculateTSNR.sh {}

