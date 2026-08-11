
rm(list = ls())
graphics.off()

library(lme4)
library(car)
library(broom.mixed)

# paths
DataFreq <- read.csv("/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/pitch/table/PitchData_R_Freq.csv")
DataFreq$matchnum <- factor(DataFreq$matchnum)
DataFreqLog <- within(DataFreq, { freq <- log(freq) })

# brms needs counts, not proportions, for the binomial() + trials() family
DataFreqLog$successes <- round(DataFreqLog$pcorrect * DataFreqLog$trials)

# models
ctrl <- glmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 100000))
m_full    <- glmer(pcorrect ~ group * freq + (1|matchnum) + (1|subID),
                   data = DataFreqLog, family = binomial, weights = trials, control = ctrl)
m_noint   <- glmer(pcorrect ~ group + freq + (1|matchnum) + (1|subID),
                   data = DataFreqLog, family = binomial, weights = trials, control = ctrl)
m_nogroup <- glmer(pcorrect ~ freq + (1|matchnum) + (1|subID),
                   data = DataFreqLog, family = binomial, weights = trials, control = ctrl)
m_nofreq  <- glmer(pcorrect ~ group + (1|matchnum) + (1|subID),
                   data = DataFreqLog, family = binomial, weights = trials, control = ctrl)

# LRT chi-squares should be close to the Type II Wald chi squares
cat("\n--- LRT sanity checks (compare to car::Anova(m_full)) ---\n")
print(anova(m_nofreq, m_noint))    # ~ frequency main effect
print(anova(m_nogroup, m_noint))   # ~ group main effect
print(anova(m_noint, m_full))      # ~ group x frequency interaction

car::Anova(m_full)

# odds ratios with 95% CI (centered + log2 predictor) 
DataFreqLog$freq_log2   <- log2(exp(DataFreqLog$freq))   # undo the natural log, redo in log2
DataFreqLog$freq_log2_c <- DataFreqLog$freq_log2 - mean(DataFreqLog$freq_log2)

m_full_c <- glmer(pcorrect ~ group * freq_log2_c + (1|matchnum) + (1|subID),
                  data = DataFreqLog, family = binomial, weights = trials, control = ctrl)

cat("\n--- Odds ratios (centered, log2 freq) ---\n")
or_table_c <- broom.mixed::tidy(m_full_c, effects = "fixed",
                                exponentiate = TRUE, conf.int = TRUE)
print(or_table_c)

# Sanity check: this refit should NOT change the interaction's significance
# or magnitude relative to m_full (centering/rescaling a continuous predictor
# doesn't change slopes' significance, just the intercept/group-coefficient
# interpretation)
print(car::Anova(m_full_c))

# Type 3 chi square test to compare average group difference (and not forcing shared slope)
DataFreqLog$group <- factor(DataFreqLog$group)
contrasts(DataFreqLog$group) <- contr.sum(2)

m_full_c3 <- glmer(pcorrect ~ group * freq_log2_c + (1|matchnum) + (1|subID),
                   data = DataFreqLog, family = binomial, weights = trials, control = ctrl)

print(car::Anova(m_full_c3, type = 3))

# effect size
or_table_c3 <- broom.mixed::tidy(m_full_c3, effects = "fixed",
                                 exponentiate = TRUE, conf.int = TRUE)
print(or_table_c3)

# semi-partial (delta) R2 and Cohen's f2 for each effect 
r2m <- function(model) performance::r2_nakagawa(model)$R2_marginal

R2m_full    <- r2m(m_full)
R2m_noint   <- r2m(m_noint)
R2m_nogroup <- r2m(m_nogroup)
R2m_nofreq  <- r2m(m_nofreq)

dR2_interaction <- R2m_full  - R2m_noint
dR2_group       <- R2m_noint - R2m_nogroup
dR2_freq        <- R2m_noint - R2m_nofreq

f2 <- function(dR2, R2_full) dR2 / (1 - R2_full)

effect_size_table <- data.frame(
  effect    = c("group", "freq", "group:freq"),
  delta_R2m = c(dR2_group, dR2_freq, dR2_interaction),
  cohens_f2 = c(f2(dR2_group, R2m_full),
                f2(dR2_freq, R2m_full),
                f2(dR2_interaction, R2m_full))
)
cat("\n--- Semi-partial R2 / Cohen's f2 ---\n")
print(effect_size_table)
# Cohen's f2 benchmarks (Cohen, 1988): 0.02 small, 0.15 medium, 0.35 large
