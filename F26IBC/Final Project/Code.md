\#!/bin/bash



\#Downloading the files using their Run Numbers. 

&#x09;#To do this, create a txt file containing all the numbers. I called it "raw\_data\_PRJNA1005947.txt". Then I took the file cleaner used in assignment 2. I called that "download\_cleaned.sh". Finally, I made a shell script called clean.sh based on the code I made to take each Run Sample and run them through the cleaner individually.

\#Contained in raw\_data\_PRJNA1005947: 

\#SRR25655347

\#SRR25655348

\#SRR25655349

\#SRR25655350

\#SRR25655352

\#SRR25655353

\#SRR25655354

\#SRR25655355

\#SRR25655356

\#SRR25655357

\#SRR25655358

\#SRR25655359

\#SRR25655360

\#SRR25655361

\#SRR25655363



\#Contained in download\_cleaned.sh is the code from "download\_clean\_qc.sh":

\#!/bin/bash



\#module load Miniconda3

\#source activate bioinf



module load SRA-Toolkit

module load FastQC



\# Set sample name, number of threads, and maximum memory

sample=$sample

threads=2

mem=8G



\# Download data

prefetch --max-size 100G $sample

fasterq-dump -m $mem -e $threads $sample



\## Filter out low-quality data

/scratch/marquezlab/BIOL2214/software/skewer/skewer -o $sample >



gzip "$sample"-trimmed-pair1.fastq \& gzip "$sample"-trimmed-pai>



\## Use fastqc to get quality statistics



fastqc --threads $threads "$sample"-trimmed-pair\*.fastq.gz



\## Clean up intermediate files



rm "$sample"\_?.fastq



\#Contained in "clean.sh" is code adapted from my assignment 2:

\#!/bin/bash

\#SBATCH --account=biol2214



\#Defining the location of the files that are being used (sample>

Raw="/scratch/indigobw/Final/raw\_data\_PRJNA1005947.txt"

Script="/scratch/indigobw/Final/download\_cleaned.sh"



\#Taking each Run Number from the list and defining it

if \[ -n "$1" ]; then

&#x20;   export sample="$1"

&#x20;   bash "$Script"

&#x20;   exit

fi



\#Submitting each raw data sample on its own to be cleaned

for sample in $(cat "$Raw")

do

&#x20;   sbatch \\

&#x20;       --account=biol2214 \\

&#x20;       --job-name="$sample" \\

&#x20;       --time=01:00:00 \\

&#x20;       --cpus-per-task=2 \\

&#x20;       --mem=8G \\

&#x20;       --output="${sample}.log" \\

&#x20;       "$0" "$sample"

done



\#Then I attempted to run the job

sbatch clean.sh



\#I checked up on the jobs periodically

squeue





