rm(list = ls())
graphics.off()
set.seed(123)  # for reproducibility 

library(lme4)
library(lmerTest)
library(BayesFactor)
library(bayestestR)
library(effectsize)

# path
path_audiogram <- "/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/notch/table/audiogram_thresholds_EB_SC.csv"

T <- read.csv(path_audiogram)
T$Group     <- factor(T$Group)
T$ID        <- factor(T$ID)
T$Ear       <- factor(T$Ear)
T$Frequency <- factor(T$Frequency_Hz)

# analysis (Threshold ~ Group * Ear * Frequency + (1|ID))
lme_full <- lmer(Threshold_dB_HL ~ Group * Ear * Frequency + (1 | ID), data = T)
print(anova(lme_full))
print(eta_squared(lme_full, partial = TRUE, ci = 0.95))

# bayesian
bf_full_space <- anovaBF(Threshold_dB_HL ~ Group * Ear * Frequency + ID,
                         whichRandom = "ID", data = T, whichModels = "withmain")
incl_full <- bayesfactor_inclusion(bf_full_space)
print(incl_full)

incl_df <- as.data.frame(incl_full)
incl_df$Inclusion_BF <- exp(incl_df$log_BF)
incl_df$BF01 <- 1 / incl_df$Inclusion_BF
print(incl_df[, c("p_prior", "p_posterior", "Inclusion_BF", "BF01")])

