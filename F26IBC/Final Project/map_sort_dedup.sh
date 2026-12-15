#!/bin/bash

module load BWA SAMtools

threads=24

sample=$sample
#ref=/path/to/ref
ref=$ref
readPath=$readPath

bwa mem -t $threads $ref "$readPath"/"$sample"-trimmed-pair1.fastq.gz "$readPath"/"$sample"-trimmed-pair2.fastq.gz | samtools fixmate -m - - | samtools sort -m 1G -@ `echo $((threads/2))` - | samtools markdup -@ $threads -O bam - "$sample".sort.mkdup.bam

samtools index -c "$sample".sort.mkdup.bam
samtools flagstat -@ $threads "$sample".sort.mkdup.bam > $sample.flagstat


