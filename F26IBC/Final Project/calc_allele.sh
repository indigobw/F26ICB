#!/bin/bash

module load Miniconda3
source /apps/common/software/Miniconda3/25.11.1-1/etc/profile.d/conda.sh
conda activate /scratch/indigobw/angsd_new

sample=$sample

env LD_LIBRARY_PATH="/scratch/indigobw/angsd_new/lib:${LD_LIBRARY_PATH:-}" 

angsd -i $sample -anc /scratch/indigobw/Final/GCF_VMU_Ajub.fna -GL 1 -doSaf 1 -out $sample || exit 1

realSFS "$sample.saf.idx" -fold 1 > "$sample.counts.txt" || exit 1
