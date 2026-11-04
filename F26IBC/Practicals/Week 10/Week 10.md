Week 10
#Import file and view
toads <- read.delim("C:/Users/VivaA/2214/IntroBiolComp-2026/R/DataFiles/Toad_Handedness.tsv")
toads
str(toads)

#Simulation settings
set.seed(123)
F <- 10000
simulate_handedness <- function(n, observed){
  sims <- rbinom(F, size = n, prob = 0.5)
  p_value <- (sum(abs(sims - n/2) >=
                    abs(observed - n/2)) + 1) /(F + 1)
  return(p_value)
}

#Simulate handedness of the toads
toads$p_value <- mapply(
  simulate_handedness,
  toads$N_trials,
  toads$N_rights
)

toads$Handedness <- ifelse(
  toads$p_value < 0.05 & toads$N_rights > toads$N_trials/2,
  "Right",
  ifelse(
    toads$p_value < 0.05 & toads$N_rights < toads$N_trials/2,
    "Left",
    "No preference"
  )
)

#Check results
toads[, c("Toad", "Sex", "N_rights", "N_trials", "p_value", "Handedness")]

table(toads$Handedness) #Left 3, None 4, Right 11

right <- sum(toads$Handedness == "Right")
left <- sum(toads$Handedness == "Left")
total <- right + left
binom.test(right, total, p = 0.5) #P-value 0.05737 - Not significant, can't reject the null

#Randomness testing variables
toads$Right <- ifelse(toads$Handedness == "Right", 1, 0)
male_prop <- mean(toads$Right[toads$Sex == "M"]) #0.66666667
female_prop <- mean(toads$Right[toads$Sex == "F"]) #0.5555556
observed_diff <- male_prop - female_prop
observed_diff #0.11111111

#Testing
set.seed(123)
n <- nrow(toads)
n_males <- sum(toads$Sex == "M")
assignments <- combn(n, n_males)

random_diffs <- apply(assignments, 2, function(male_indices) {
  female_indices <- setdiff(1:n, male_indices)
  mean(toads$Right[male_indices]) -
    mean(toads$Right[female_indices])
})
random_p <- mean(abs(random_diffs) >= abs(observed_diff))
random_p #1

#Results for each
table(toads$Handedness) #Left 3, None 4, Right 11
table(toads$Sex, toads$Handedness) 
#F Left 2, F None 2, F Right 5. M Left 1, M None 2, M Right 6

#Import data and view
jiang <- read.delim("C:/Users/VivaA/2214/IntroBiolComp-2026/R/DataFiles/Jiang2013_data.csv")
head(jiang)
names(jiang)

#Mean r
mean_r <- function(wanted_taxon) {
  taxon_data <- jiang$r[jiang$Taxon == wanted_taxon]
  return(mean(taxon_data, na.rm = TRUE))
}
mean_r("Fish") #0.3970901
mean_r("Amphibian") #0.1855282
mean_r("Bird") #0.1317567

#Is it especially high in fish?
set.seed(123)
fish_mean <- mean_r("Fish")
T <- 50000
simulated_means <- replicate(T, {
  random_sample <- sample(jiang$r, size = 37, replace = FALSE)
  mean(random_sample)
})

fish_p_value <- (sum(simulated_means >= fish_mean) + 1) / (T + 1)
fish_mean #0.3971901
fish_p_value #0.002799944
#We can reject the null hypothesis, fish have an unusually high mean r value

#Amphibian
set.seed(123)
amp_mean <- mean_r("Amphibian")
T <- 50000
simulated_means <- replicate(T, {
  random_sample <- sample(jiang$r, size = 143, replace = FALSE)
  mean(random_sample)
})

amp_p_value <- (sum(simulated_means >= amp_mean) + 1) / (T + 1)
amp_mean #0.1855282
amp_p_value #0.99996
#We can't reject the null, the p-value is too high

#Bird
set.seed(123)
bird_mean <- mean_r("Bird")
T <- 50000
simulated_means <- replicate(T, {
  random_sample <- sample(jiang$r, size = 52, replace = FALSE)
  mean(random_sample)
})

bird_p_value <- (sum(simulated_means >= bird_mean) + 1) / (T + 1)
bird_mean #0.1317567
bird_p_value #0.9998
#We can't reject the null because the p-value is too high