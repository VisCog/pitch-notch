
rm(list=ls())
graphics.off()

library(ggplot2)
library(effectsize)   # Cohen's d with CI
library(gridExtra)

# Load data
data <- read.csv("/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/pitch/table/FreqModel.csv")

# split data
dataEB <- data[data$group=="EB", ]
dataSC <- data[data$group=="SC", ]

# merge dataframes based on the "matchnum" column for SC group
merged_df <- merge(dataSC, dataEB, by = "matchnum", suffixes = c("_SC", "_EB"))

# raw-scale (untransformed) paired differences 
merged_df$sd_diff_raw    <- merged_df$X1.sd_EB    - merged_df$X1.sd_SC
merged_df$noise_diff_raw <- merged_df$X1.noise_EB - merged_df$X1.noise_SC

# log10-scale paired differences 
merged_df$sd_diff    <- log10(merged_df$X1.sd_EB)    - log10(merged_df$X1.sd_SC)
merged_df$noise_diff <- log10(merged_df$X1.noise_EB) - log10(merged_df$X1.noise_SC)

print(merged_df[, c("ID_SC","ID_EB","matchnum","sd_diff_raw","sd_diff","noise_diff_raw","noise_diff")])

# skew in raw data
skew <- function(x) {
  x <- x[!is.na(x)]; n <- length(x); m <- mean(x); s <- sd(x)
  (sum((x - m)^3) / n) / s^3
}

cat("\n--- Skewness: raw vs log10 (individual parameter estimates) ---\n")
cat("1-sd:    raw =", round(skew(data$X1.sd), 2),
    " log10 =", round(skew(log10(data$X1.sd)), 2), "\n")
cat("1-noise: raw =", round(skew(data$X1.noise), 2),
    " log10 =", round(skew(log10(data$X1.noise)), 2), "\n")
# Rule of thumb: |skew| > ~1 indicates substantial skew

cat("\n--- Shapiro-Wilk: raw vs log10 (individual parameter estimates) ---\n")
print(shapiro.test(data$X1.sd));        print(shapiro.test(log10(data$X1.sd)))
print(shapiro.test(data$X1.noise));     print(shapiro.test(log10(data$X1.noise)))

# Histograms: raw vs log10, side by side
par(mfrow = c(2,2))
hist(data$X1.sd,           main = "Raw: 1-sd",        xlab = "1-sd")
hist(log10(data$X1.sd),    main = "Log10: 1-sd",       xlab = "log10(1-sd)")
hist(data$X1.noise,        main = "Raw: 1-noise",      xlab = "1-noise")
hist(log10(data$X1.noise), main = "Log10: 1-noise",    xlab = "log10(1-noise)")

# t-tests + Cohen's d effect size (95% CI)
cat("\n=== sd_diff: log10 scale ===\n")
sd_test <- t.test(merged_df$sd_diff, mu = 0)
print(sd_test)
print(effectsize::cohens_d(merged_df$sd_diff, mu = 0))

cat("\n=== noise_diff: log10 scale ===\n")
noise_test <- t.test(merged_df$noise_diff, mu = 0)
print(noise_test)
print(effectsize::cohens_d(merged_df$noise_diff, mu = 0))

# Holm-corrected p-values across the two tests
raw_p  <- c(sd_diff = sd_test$p.value, noise_diff = noise_test$p.value)
holm_p <- p.adjust(raw_p, method = "holm")

cat("\n=== Holm-corrected p-values ===\n")
print(round(rbind(raw_p, holm_p), 4))
