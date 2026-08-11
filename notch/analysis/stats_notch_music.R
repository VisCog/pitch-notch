
rm(list = ls())
graphics.off()
set.seed(123)  # for reproducibility of the Monte Carlo-sampled Bayes factors (lmBF)

library(lme4)
library(lmerTest)
library(BayesFactor)
library(dplyr)
library(effectsize)
library(performance)  # assumption checks (normality, heteroscedasticity, outliers)

# paths
path_notch <- "/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/notch/table/Notch_tone_lapse.csv"
path_music <- "/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/pitch/table/FreqModel.csv"

DataNotch <- read.csv(path_notch)
DataNotch$notchCat <- factor(DataNotch$condition)
DataNotch$group    <- factor(DataNotch$group)
DataNotch$ID       <- factor(DataNotch$ID)
DataNotch$matchnum <- factor(DataNotch$matchnum)

# build per-subject outcome variables
# average threshold per subject
df_avg_thresholds <- DataNotch %>%
  group_by(ID) %>%
  summarize(avg_threshold = mean(thresh), .groups = "drop")

# slope = thresh(0) - thresh(1.6)
df_wide <- reshape(as.data.frame(DataNotch[, c("ID", "condition", "thresh")]),
                    idvar = "ID", timevar = "condition", direction = "wide")
df_wide$slope <- df_wide[["thresh.0"]] - df_wide[["thresh.1.6"]]

df_merged <- merge(df_avg_thresholds, df_wide[, c("ID", "slope")], by = "ID")
grp <- unique(DataNotch[, c("ID", "group", "matchnum")])
df_merged <- merge(df_merged, grp, by = "ID")

# bring in years of musical training
music <- read.csv(path_music)
colnames(music)[1] <- "ID"
df_merged <- merge(df_merged, music[, c("ID", "music")], by = "ID")

df_merged$group    <- factor(df_merged$group)
df_merged$matchnum <- factor(df_merged$matchnum)

# pooled correlation (following Bidelman et al 2016, r = .53, n = 27)
cat("\n===== Pooled correlation (n = 27), no matching/grouping adjustment =====\n")

cat("\n-- music vs. avg_threshold --\n")
print(cor.test(df_merged$music, df_merged$avg_threshold))
bf_pooled_thresh <- correlationBF(df_merged$music, df_merged$avg_threshold)
print(bf_pooled_thresh)
cat("BF01 (evidence for no correlation):",
    1 / as.numeric(as.vector(bf_pooled_thresh)), "\n")

cat("\n-- music vs. slope --\n")
print(cor.test(df_merged$music, df_merged$slope))
bf_pooled_slope <- correlationBF(df_merged$music, df_merged$slope)
print(bf_pooled_slope)
cat("BF01 (evidence for no correlation):",
    1 / as.numeric(as.vector(bf_pooled_slope)), "\n")

# combined model: music * group across both groups
cat("\n\n===== Combined model: avg_threshold ~ music * group + (1|matchnum) =====\n")
m_thresh <- lmer(avg_threshold ~ music * group + (1 | matchnum), data = df_merged)
print(anova(m_thresh))

cat("\n-- Partial eta-squared (95% CI) --\n")
print(eta_squared(m_thresh, partial = TRUE, ci = 0.95))


cat("\n\n===== Combined model: slope ~ music * group + (1|matchnum) =====\n")
m_slope <- lmer(slope ~ music * group + (1 | matchnum), data = df_merged)
print(anova(m_slope))

cat("\n-- Partial eta-squared (95% CI) --\n")
print(eta_squared(m_slope, partial = TRUE, ci = 0.95))
