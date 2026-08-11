
rm(list = ls())
graphics.off()

library(lme4)
library(car)
library(broom.mixed)

# paths
DataDur <- read.csv("/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/pitch/table/PitchData_R_Dur.csv")
DataDur$matchnum <- factor(DataDur$matchnum)
DataDurLog <- within(DataDur, { duration <- log(duration) })

# brms needs counts, not proportions, for the binomial() + trials() family
DataDurLog$successes <- round(DataDurLog$pcorrect * DataDurLog$trials)

# models
ctrl <- glmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 100000))
m_full    <- glmer(pcorrect ~ group * duration + (1|matchnum) + (1|subID),
                   data = DataDurLog, family = binomial, weights = trials, control = ctrl)
m_noint   <- glmer(pcorrect ~ group + duration + (1|matchnum) + (1|subID),
                   data = DataDurLog, family = binomial, weights = trials, control = ctrl)
m_nogroup <- glmer(pcorrect ~ duration + (1|matchnum) + (1|subID),
                   data = DataDurLog, family = binomial, weights = trials, control = ctrl)
m_nodur   <- glmer(pcorrect ~ group + (1|matchnum) + (1|subID),
                   data = DataDurLog, family = binomial, weights = trials, control = ctrl)

# Sanity check: these LRT chi-squares should be close to the Type II Wald
# chi-squares already reported by car::Anova(m_full) 
cat("\n--- LRT sanity checks (compare to car::Anova(m_full)) ---\n")
print(anova(m_nodur, m_noint))    # ~ duration main effect
print(anova(m_nogroup, m_noint))  # ~ group main effect
print(anova(m_noint, m_full))     # ~ group x duration interaction

car::Anova(m_full)

# odds ratios with 95% CI 
cat("\n--- Odds ratios (full model) ---\n")
or_table <- broom.mixed::tidy(m_full, effects = "fixed",
                              exponentiate = TRUE, conf.int = TRUE)
print(or_table)
# Report e.g.: "OR = 1.42, 95% CI [1.05, 1.92]"

# Type III Wald chi square test
DataDurLog$dur_log2   <- log2(exp(DataDurLog$duration))
DataDurLog$dur_log2_c <- DataDurLog$dur_log2 - mean(DataDurLog$dur_log2)

DataDurLog$group <- factor(DataDurLog$group)
contrasts(DataDurLog$group) <- contr.sum(2)

m_full_c3 <- glmer(pcorrect ~ group * dur_log2_c + (1|matchnum) + (1|subID),
                   data = DataDurLog, family = binomial, weights = trials,
                   control = ctrl)
cat("\n--- Type III Wald chi-square tests (duration) ---\n")
print(car::Anova(m_full_c3, type = 3))

cat("\n--- Odds ratios (centered, log2 duration, sum-coded group) ---\n")
or_table_dur_c3 <- broom.mixed::tidy(m_full_c3, effects = "fixed",
                                     exponentiate = TRUE, conf.int = TRUE)
print(or_table_dur_c3)

