#!/bin/bash

#module load Miniconda3
#source activate bioinf

module load SRA-Toolkit
module load FastQC

# Set sample name, number of threads, and maximum memory
sample=ERR16926657
#sample=$sample
threads=8
mem=8G

# Download data
prefetch --max-size 100G $sample
fasterq-dump -m $mem -e $threads $sample

## Filter out low-quality data
/scratch/marquezlab/BIOL2214/software/skewer/skewer -o $sample -t $threads -q 30 -l 36 "$sample"_1.fastq "$sample"_2.fastq

gzip "$sample"-trimmed-pair1.fastq & gzip "$sample"-trimmed-pair2.fastq

## Use fastqc to get quality statistics

fastqc --threads $threads "$sample"-trimmed-pair*.fastq.gz

## Clean up intermediate files

rm "$sample"_?.fastq
