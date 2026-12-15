#!/bin/bash

#Download the genome and rename it
curl -o GCF_VMU_Ajub.fna.gz https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/027/475/565/GCF_027475565.1_VMU_Ajub_asm_v1.0/GCF_027475565.1_VMU_Ajub_asm_v1.0_genomic.fna.gz

#Uncompress the file
gunzip GCF_VMU_Ajub.fna.gz

#Load module BWA
module load BWA

#Use BWA
bwa index GCF_VMU_Ajub.fna
