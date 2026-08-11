
rm(list = ls())
graphics.off()
set.seed(123)  # for reproducibility 

library(lme4)
library(lmerTest)
library(BayesFactor)
library(dplyr)
library(effectsize)
library(performance)   # assumption checks (normality, heteroscedasticity, outliers)
library(clubSandwich)  # cluster-robust (sandwich) SEs, for the heteroscedasticity robustness check

# path
path_notch <- "/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/notch/table/Notch_tone_lapse.csv"

DataNotch <- read.csv(path_notch)
DataNotch$notchCat <- factor(DataNotch$condition)
DataNotch$group    <- factor(DataNotch$group)
DataNotch$ID       <- factor(DataNotch$ID)
DataNotch$matchnum <- factor(DataNotch$matchnum)

# THRESHOLDS: group x notch width

# scatter plot
dataEB <- DataNotch[DataNotch$group == "EB", ]
dataSC <- DataNotch[DataNotch$group == "SC", ]

par(mfrow = c(1, 2))
plot(dataEB$condition, dataEB$thresh, col = rgb(1, 0, 0, .4), pch = 16, ylim = c(-10, 50))
plot(dataSC$condition, dataSC$thresh, col = rgb(0, 0, 1, .4), pch = 16, ylim = c(-10, 50))

# mixed model
NotchModelInteraction <- lmer(thresh ~ notchCat * group + (1 | matchnum) + (1 | ID),
                               data = DataNotch)
print(anova(NotchModelInteraction))

# effect sizes with CIs 
print(eta_squared(NotchModelInteraction, partial = TRUE, ci = 0.95))

# assumption checks
print(shapiro.test(resid(NotchModelInteraction)))

# Q-Q plot: visual check to accompany the Shapiro-Wilk test above.
qqnorm(resid(NotchModelInteraction),
       main = "Q-Q plot: thresh ~ notchCat * group residuals")
qqline(resid(NotchModelInteraction), col = "red", lwd = 2)

print(check_normality(NotchModelInteraction))
print(check_normality(NotchModelInteraction, effects = "random"))
print(check_heteroscedasticity(NotchModelInteraction))
print(check_outliers(NotchModelInteraction))
print(check_singularity(NotchModelInteraction))

# --- Heteroscedasticity-robust refit ---
NotchModelNested <- lmer(thresh ~ notchCat * group + (1 | matchnum / ID), data = DataNotch)
print(anova(NotchModelNested)) # should be consistent with above

print(coef_test(NotchModelNested, vcov = "CR2", cluster = DataNotch$matchnum))

cat("\n-- Cluster-robust (CR2) joint Wald tests (robust equivalent of the omnibus F-tests) --\n")
cat("\nGroup main effect:\n")
print(Wald_test(NotchModelNested, constraints = constrain_zero("groupSC"),
                 vcov = "CR2", cluster = DataNotch$matchnum))
cat("\nnotchCat main effect:\n")
print(Wald_test(NotchModelNested,
                 constraints = constrain_zero(c("notchCat0.1", "notchCat0.25",
                                                 "notchCat0.63", "notchCat1.6")),
                 vcov = "CR2", cluster = DataNotch$matchnum))
cat("\nnotchCat:group interaction:\n")
print(Wald_test(NotchModelNested,
                 constraints = constrain_zero(c("notchCat0.1:groupSC", "notchCat0.25:groupSC",
                                                 "notchCat0.63:groupSC", "notchCat1.6:groupSC")),
                 vcov = "CR2", cluster = DataNotch$matchnum))

# Bayesian mixed model
bfFull       <- lmBF(thresh ~ notchCat * group + ID + matchnum,
                      whichRandom = c("ID", "matchnum"), data = DataNotch)
bfNoInteract <- lmBF(thresh ~ notchCat + group + ID + matchnum,
                      whichRandom = c("ID", "matchnum"), data = DataNotch)
bfNoGroup    <- lmBF(thresh ~ notchCat + ID + matchnum,
                      whichRandom = c("ID", "matchnum"), data = DataNotch)

BF_interaction <- bfFull / bfNoInteract      # full vs. no-interaction
BF_group       <- bfNoInteract / bfNoGroup   # no-interaction vs. no-group

cat("\n-- Interaction (notchCat:group) --\n")
print(BF_interaction)
cat("BF01 (evidence for NO interaction):",
    1 / as.numeric(as.vector(BF_interaction)), "\n")

cat("\n-- Main effect of group --\n")
print(BF_group)
cat("BF01 (evidence for NO group effect):",
    1 / as.numeric(as.vector(BF_group)), "\n")

# LAPSE RATES: EB vs. SC
subject_lapse_avg <- DataNotch %>%
  group_by(ID, group) %>%
  summarize(mean_lapse = mean(lapse, na.rm = TRUE), .groups = "drop")

# assumption check
print(shapiro.test(subject_lapse_avg$mean_lapse[subject_lapse_avg$group == "EB"]))
print(shapiro.test(subject_lapse_avg$mean_lapse[subject_lapse_avg$group == "SC"]))

# Q-Q plots, one per group
par(mfrow = c(1, 2))
qqnorm(subject_lapse_avg$mean_lapse[subject_lapse_avg$group == "EB"],
       main = "Q-Q plot: lapse rate, EB")
qqline(subject_lapse_avg$mean_lapse[subject_lapse_avg$group == "EB"], col = "red", lwd = 2)
qqnorm(subject_lapse_avg$mean_lapse[subject_lapse_avg$group == "SC"],
       main = "Q-Q plot: lapse rate, SC")
qqline(subject_lapse_avg$mean_lapse[subject_lapse_avg$group == "SC"], col = "red", lwd = 2)

cat("\n===== Frequentist: Wilcoxon rank-sum on lapse rate =====\n")
wilcox_test <- wilcox.test(mean_lapse ~ group, data = subject_lapse_avg)
print(wilcox_test)

# effect size with CI: rank-biserial correlation 
cat("\n-- Rank-biserial correlation (95% CI) --\n")
print(rank_biserial(mean_lapse ~ group, data = as.data.frame(subject_lapse_avg)))

# summary
group_lapse_summary <- subject_lapse_avg %>%
  group_by(group) %>%
  summarize(mean_group_lapse = mean(mean_lapse), sd_lapse = sd(mean_lapse), n = n())
print(group_lapse_summary)


