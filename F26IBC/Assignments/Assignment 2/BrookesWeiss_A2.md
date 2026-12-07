Assignment 2

#1 Loaded Dice

#1A Simulating the "fair" dice
sim_dice <- function(n = 1000000) {
  #Make 2 dice that have the same odds of landing on any of the six sides
  dice1 <- sample(1:6, size = n, replace = TRUE)
  dice2 <- sample(1:6, size = n, replace = TRUE)
  #Get the total/sum of each dice roll
  dice_sum <- dice1 + dice2
  #How frequent each total is (from 1 and 1 (2) to 6 and 6(12))
  frequency <- table(factor(dice_sum, levels = 2:12))
  #What's the probability of getting each of the sums
  probability <- frequency / n
  #Save results in vectors andformat into a data table when given
  results <- data.frame(
    Sum = 2:12,
    Frequency = as.vector(frequency),
    Probability = as.vector(probability)
  )
  #Get results
  return(results)
}
#Run the simulation for the data
sim_dice()

#1B Simulating the odds of over, under, exactly 7
sim_bets <- function(n = 1000000) {
  #Making the 2 equal odds dice again
  dice1 <- sample(1:6, n, replace = TRUE)
  dice2 <- sample(1:6, n, replace = TRUE)
  #Adding their sums
  dice_sum <- dice1 + dice2
  #Outcome options (over, under, exactly 7)
  outcomes <- c(
    More_than_7 = mean(dice_sum > 7),
    Less_than_7 = mean(dice_sum < 7),
    Exactly_7 = mean(dice_sum == 7)
  )
  #Get the results
  return(outcomes)
}
#Run the simulation
sim_bets()

#1C Winning Streak?
sim_streak <- function(n = 1000000) {
  #Set starting win number and simulating the wins
  wins <- 0
  for (i in 1:n) {
    #Taking the 2 equal dice and running them five times
    dice1 <- sample(1:6, 5, replace = TRUE)
    dice2 <- sample(1:6, 5, replace = TRUE)
    dice_sum <- dice1 + dice2
    #Check whether the winning sequence occurred
    if (all(dice_sum[1:3] < 7)) {
      if (all(dice_sum[4:5] == 7)) {
        #Add a win to the counter
        wins <- wins + 1
      }
    }
  }
  #Get probability    More=0.416652, Less=0.416785, Exactly=0.166563
  probs <- wins / n
  return(probs)
}
#Run simulation
sim_streak()     #0.002033

#2 Calculating Final Grades
#2A Single student's grade
calc_fg <- function(student) {
  #Average practical grade
  P <- mean(as.numeric(student[grep("^Practical_", names(student))]))
  # Average assignment grade
  A <- mean(as.numeric(student[grep("^Assignment_", names(student))]))
  #Average peer reviewing grade
  G <- mean(as.numeric(student[grep("^PeerGrading_", names(student))]))
  #Project grade with breakdown
  F <- 0.05 * as.numeric(student["Project_Topic"]) +
    0.10 * as.numeric(student["Project_Proposal_Pres"]) +
    0.425 * as.numeric(student["Project_Final_Report"]) +
    0.425 * as.numeric(student["Project_Final_Pres"])
#Trying to get these right was infuriating, () vs [] are harder than I thought
  #Final grade calculation
  Grade <- 0.40 * P +
    0.15 * A +
    0.15 * G +
    0.30 * F
  
  
  return(Grade)
}

#2B Loop and create column
grades <- read.csv("2214_Grades_sim.csv")
#Make new column
grades$Final_Grade <- NA
#Loop
for (i in 1:nrow(grades)) {
  grades$Final_Grade[i] <- calc_fg(grades[i, ])
}
print(grades)

#2C Vectorization
#Vectorized practical
P <- rowMeans(grades[, grep("^Practical_", names(grades))])
#Vectorized assignment
A <- rowMeans(grades[, grep("^Assignment_", names(grades))])
#Vectorized peer grading
G <- rowMeans(grades[, grep("^PeerGrading_", names(grades))])
# Vectorized final project
F <- 0.05 * grades$Project_Topic +
  0.10 * grades$Project_Proposal_Pres +
  0.425 * grades$Project_Final_Report +
  0.425 * grades$Project_Final_Pres
#All students' final grades
grades$Final_Grade_Vectorized <- 0.40 * P +
  0.15 * A +
  0.15 * G +
  0.30 * F

#Time execution
#Loop time
loop_time <- system.time({
  for (i in 1:nrow(grades)) {
    grades$Final_Grade_Loop[i] <- calc_fg(grades[i, ])
  }
})
#Vectorization time
vector_time <- system.time({
  P <- rowMeans(grades[, grep("^Practical_", names(grades))])
  A <- rowMeans(grades[, grep("^Assignment_", names(grades))])
  G <- rowMeans(grades[, grep("^PeerGrading_", names(grades))])
  F <- 0.05 * grades$Project_Topic +
    0.10 * grades$Project_Proposal_Pres +
    0.425 * grades$Project_Final_Report +
    0.425 * grades$Project_Final_Pres
  grades$Final_Grade_Vectorized <- 0.40 * P +
    0.15 * A +
    0.15 * G +
    0.30 * F
})
#See times
print(loop_time) #User:0.02, System:0.00, Elaspsed:0.02
print(vector_time) #User:0, System:0, Elapsed:0

#2D Number Grade to Letter Grade
letter_grade <- function(grade) {
  if (grade >= 93) {
    return("A")
  } else if (grade >= 90) {
    return("A-")
  } else if (grade >= 87) {
    return("B+")
  } else if (grade >= 83) {
    return("B")
  } else if (grade >= 80) {
    return("B-")
  } else if (grade >= 77) {
    return("C+")
  } else if (grade >= 73) {
    return("C")
  } else if (grade >= 70) {
    return("C-")
  } else if (grade >= 67) {
    return("D+")
  } else if (grade >= 63) {
    return("D")
  } else if (grade >= 60) {
    return("D-")
  } else {
    return("F")
  }
}
#Applying to the actual grades
grades$Letter_Grade <- sapply(grades$Final_Grade, letter_grade)
#Student number, numerical (like a percentage), and letter grade
print(grades[, c("Student", "Final_Grade", "Letter_Grade")])

#Student 	Final_Grade 	Letter_Grade
#1        1    79.47477           C+
#2        2    62.73705           D-
#3        3    72.38841           C-
#4        4    85.54977            B
#5        5    76.25614            C
#6        6    68.55705           D+
#7        7    93.01114            A
#8        8    67.40318           D+
#9        9    78.56091           C+
#10      10    89.01250           B+
#11      11    84.56614            B
#12      12    84.97000            B
#13      13    73.17068            C
#14      14    86.46591            B
#15      15    78.22341           C+
#16      16    84.84364            B

#3 Parallelize that!

#3A Log into Tinkercliffs
ssh indigobw@tinkercliffs.arc.vt.edu	#Inputed password and authenticated when prompted to
pwd #/home/indigobw
cd ../	#home
cd /scratch/marquezlab/BIOL2214

#3B Make your own folder within BIOL2214
mkdir IndigoBW
ls
cd IndigoBW

#3C Run the download_clean_qc.sh on each of the 58 accession numbers individually
nano command.sh #Created shell to run the script
#Inside the command.sh was this code:
#!/bin/bash
#sbatch --account=biol2214
	#It wouldn't just let me define the account in the loop for some reason
#Defining the location of the sample list and the processing script
Samp="/scratch/marquezlab/BIOL2214/SampleList.txt"
Script="/scratch/marquezlab/BIOL2214/download_clean_qc.sh"

#Use accession number from the sample list, trying to get the code to read the numbers since I can't
if [ -n "$1" ]; then
    export sample="$1"
    bash "$Script"
    exit
fi #I didn't know you ended if/then statements with fi, I had to look it up

#Do a single job with specific parameters each time
for sample in $(cat "$Samp")
do
    sbatch \
        --account=biol2214 \
        --job-name="$sample" \
        --time=01:00:00 \
        --cpus-per-task=2 \
        --mem=8G \
        --output="${sample}.log" \
        "$0" "$sample"
done
#Then I checked on the jobs running
squeue
squeue -u $USER
#Finally, I used ls to see what was contained in my folder
ls