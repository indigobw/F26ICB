\#Downloading the files using their Run Numbers.

\#To do this, create a txt file containing all the accession numbers. I called it "raw\_ancient\_PRJNA1301910.txt" and "raw\_present\_PRJEB110820.txt". Then I took the file cleaner used in assignment 2 and customized it to my project. I called that "cleaner.sh".



\#Contained in "raw\_ancient\_PRJNA1005947.txt":

SRR34870256

SRR34870257

SRR34870258



\#Contained in "raw\_present\_PRJEB110820.txt":

ERR16926657

ERR16926658

ERR16926659

ERR16926660



\#Contained in cleaner.sh is the code adapted from "download\_clean\_qc.sh":

\#!/bin/bash



\#module load Miniconda3

\#source activate bioinf



module load SRA-Toolkit

module load FastQC



\# Set sample name, number of threads, and maximum memory

sample=$sample

threads=8

mem=24G



\# Download data

prefetch --max-size 100G $sample

fasterq-dump -m $mem -e $threads $sample



\## Filter out low-quality data

/scratch/marquezlab/BIOL2214/software/skewer/skewer -o $sample -t $threads -q 30 -l 36 "$sample"\_1.fastq "$sample"\_2.fastq



gzip "$sample"-trimmed-pair1.fastq \& gzip "$sample"-trimmed-pair2.fastq



\## Use fastqc to get quality statistics



fastqc --threads $threads "$sample"-trimmed-pair\*.fastq.gz



\#I ran the two raw data sets through the cleaner using:

for sample in $(cat raw\_data.txt); do; sbatch --account biol2214 --time 12:00:00 --cpus-per-task 8 --mem 24G --export=sample=$sample cleaner.sh



\#The raw\_data.txt is either the raw\_ancient or raw\_present data .txt file



\#This gave me six .html files, a forward and reverse from each sample. These need to be compared to the actual Acinonyx jubatus genome to figure out where on the genome each strand of DNA is coming from. In order to do this, the cheetah genome must be indexed so that read-mapping (what comes from where) can be performed. To do this, I wrote a script that would download the genome from the NCBI website, decompress the file using "gunzip", and use bwa to index it. I called the script "index.sh"



\#Contained in index.sh:

\#!/bin/bash



\#Download the genome and rename it

curl -o GCF\_VMU\_Ajub.fna.gz https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/027/475/565/GCF\_027475565.1\_VMU\_Ajub\_asm\_v1.0/GCF\_027475565.1\_VMU\_Ajub\_asm\_v1.0\_genomic.fna.gz



\#Uncompress the file

gunzip GCF\_VMU\_Ajub.fna.gz



\#Load module BWA

module load BWA



\#Use BWA

bwa index GCF\_VMU\_Ajub.fna



\#After this, I used a script provided to me to do actually have genome mapping happen. By defining the vairables that were already prewritten into the script ($sample, $readPath, %ref), and exporting them together, I was able to get each of the files mapped back to the genome. Before doing this, I had to move all .html files into a folder (the $readPath variable). I made two new folders and put the ancient and present cheetah DNA together.



scp \~/2214/F26ICB/Final \\Project/map\_sort\_dedup.sh indigobw@tinkercliffs.arc.vt.edu:/scratch/indigobw/Final



mkdir Reads

mkdir R2



sbatch --account biol2214 --time 12:00:00 --mem 48G --cpus-per-task 24 --export=sample=SRR34870256,ref=/scratch/indigobw/Final/GCF\_VMU\_Ajub.fna,readPath=/scratch/indigobw/Final/Reads/ map\_sort\_dedup.sh



\#Contained in map\_sort\_dedup.sh:

\#!/bin/bash



module load BWA SAMtools



threads=24



sample=$sample

\#ref=/path/to/ref

ref=$ref

readPath=$readPath



bwa mem -t $threads $ref "$readPath"/"$sample"-trimmed-pair1.fastq.gz "$readPath"/"$sample"-trimmed-pair2.fastq.gz | samtools fixmate -m - - | samtools sort -m 1G -@ `echo $((threads/2))` - | samtools markdup>



samtools index -c "$sample".sort.mkdup.bam

samtools flagstat -@ $threads "$sample".sort.mkdup.bam > $sample.flagstat



\#From this, three files were created, #.sort.mkdup.bam, #.sort.mkdup.bam.csi, and #.flagstat. Contained in the flagstat file is the percentage of the DNA from the sample that mapped back to the original genome.



\#Next, I had to download a module with a program called ANGSD. I did this through Miniconda3

module load Miniconda3

conda create --prefix /scratch/indigobw/Final python=3.13

source activate /scratch/indigobw/Final

conda install bioconda::angsd



\#Using a reference code provided to me, I created a script that would be able to run through the #.sort.mkdup.bam files and calculate the number of homozygous and heterozygous alleles contained in each of the DNA samples. I named this "calc.allele.sh"



\#Contained in "calc.allele.sh":

\#!/bin/bash



module load Miniconda3

source /apps/common/software/Miniconda3/25.11.1-1/etc/profile.d/conda.sh

conda activate /scratch/indigobw/angsd\_new



sample=$sample



env LD\_LIBRARY\_PATH="/scratch/indigobw/angsd\_new/lib:${LD\_LIBRARY\_PATH:-}"



angsd -i $sample -anc /scratch/indigobw/Final/GCF\_VMU\_Ajub.fna -GL 1 -doSaf 1 -out $sample



realSFS "$sample.saf.idx" -fold 1 > "$sample.counts.txt"



sbatch --account biol2214 --time 6:00:00 -mem 128G --cpus-per-task 8 --export=$sample=ERR16926657.sort.mkdup.bam calc.allele.sh

\#ERR16926657 was slowly replaced with all accession numbers due to each having issues when running



\#This script was modified many times, specifically, the placement of the -fold 1 and the env LD\_LIBRARY\_PATH. Due to. Installing the angsd and realSFS programs had to be done twice, due to the automatic versions that were downloaded not being compatible with what the cluster wanted. I had to look up how to set up and get the computers to read the old versions. -fold 1 had to be moved do to an error message that told me the the version of angsd I was using needed -fold to be applied during the realSFS section of the script:

\#-> The folding has been moved from main angsd to realSFS subfunction.

&#x20;       #-> Remove -fold when doing -dosaf but apply it in realSFS

\#After the jobs had finished, I took the values from the .sort.mkdup.bam.counts.txt files and put them into a spreadsheet to run calculations on and create graphs to visually represent the data. This is done in R and on my local computer rather than the cluster.

\#I read my .csv file in R (file can be found in "Final Project" folder), assigned which rows were ancient vs modern, found the mean and standard deviation of each, and created a bar plot that would show the differences between the two samples.



data <- read.csv("C:/Users/VivaA/2214/F26IBC/Final Project/Calchet.csv")

ancient <- data\[1:3, ]

modern <- data\[4:7, ]



mean\_ancient <- mean(ancient$Het)

mean\_modern <- mean(modern$Het)

means <- c(mean\_ancient, mean\_modern)



sdv\_ancient <- sd(ancient$Het)

sdv\_modern <- sd(modern$Het)

sdvs <- c(sd\_ancient, sd\_modern)



bp <- barplot(

&#x20; means,

&#x20; names.arg = c("Ancient Cheetah", "Modern Cheetah"),

&#x20; col = c("burlywood1", "tan"),

&#x20; ylab = "Heterozygosity Rate",

&#x20; xlab = "Cheetah Type",

&#x20; main = "Ancient vs Modern Cheetah Heterozygosity Rate",

&#x20; ylim = c(0, max(means) \* 1.3),

)



\#I also ran a T-test to see check the data. It didn't come back statistically significant, but that's not surprising considering there's only 7 samples. I then made a scatter plot to compare all the samples to each other. I color coded the dots to signify if they were modern or ancient, and added error bars based on the sdv values. I also added a legend, though it's a little weirdly formatted.



t.test(

&#x20; ancient$Het,

&#x20; modern$Het

)



\#Welch Two Sample t-test

\#data:  ancient$Het and modern$Het

\#t = 1.2923, df = 2.0002, p-value = 0.3254

\#alternative hypothesis: true difference in means is not equal to 0

\#95 percent confidence interval:

\# -0.01173017  0.02180289

\#sample estimates:

\#   mean of x    mean of y 

\#0.0055772460 0.0005408862 



rates <- data$Het

samples <- 1:7



colors <- c(

&#x20; rep("burlywood1", 3),

&#x20; rep("tan", 4)

)

&#x20; 

plot(

&#x20; samples, rates,

&#x20; pch = 19,

&#x20; col = colors,

&#x20; cex = 1.5,

&#x20; xaxt = "n",

&#x20; xlim = c(0.5, 7.5),

&#x20; ylim = c(0, max(rates) \* 1.2),

&#x20; xlab = "Individual Cheetah",

&#x20; ylab = "Heterozygosity Rate",

&#x20; main = "Heterozygosity in Ancient and Modern Cheetahs"

)



axis(1, at = 1:7, labels = 1:7)

points(c(2, 5.5), means, pch = 18, cex = 2, col = "black")



arrows(

&#x20; x0 = c(2, 5.5),

&#x20; y0 = means - sds,

&#x20; x1 = c(2, 5.5),

&#x20; y1 = means + sds,

&#x20; angle = 90,

&#x20; code = 3,

&#x20; length = 0.1,

&#x20; lwd = 2

)



legend(

&#x20; "topright",

&#x20; legend = c("Ancient", "Modern", "Group mean"),

&#x20; col = c("burlywood1", "tan", "black"),

&#x20; pch = c(19, 19, 18)

)

