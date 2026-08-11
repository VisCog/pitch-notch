
rm(list = ls())
set.seed(123)
suppressMessages({
  library(lme4)
  library(lmerTest)
})

# path
path_notch <- "/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/notch/table/Notch_tone_lapse.csv"

DataNotch <- read.csv(path_notch)
DataNotch$notchCat <- factor(DataNotch$condition)
DataNotch$group    <- factor(DataNotch$group)
DataNotch$ID       <- factor(DataNotch$ID)
DataNotch$matchnum <- factor(DataNotch$matchnum)

# fit the real model and extract its parameters
m <- lmer(thresh ~ notchCat * group + (1 | matchnum) + (1 | ID), data = DataNotch)
beta  <- fixef(m)   # fixed-effect estimates 
theta <- getME(m, "theta")  # relative random-effect variance components (matchnum, ID)
sig   <- sigma(m)   # residual SD

# simulate a range of hypothetical group effect sizes
effect_grid <- c(0, 1, 2, 3, 4, 5, 6, 8, 10, 12)  # hypothetical group effect, in dB
nsim <- 300  # simulations per effect size; increase for a smoother curve

Fmat <- matrix(NA, nrow = nsim, ncol = length(effect_grid))

for (k in seq_along(effect_grid)) {
  beta_k <- beta
  beta_k["groupSC"] <- effect_grid[k]
  
  sim_ys <- simulate(~ notchCat * group + (1 | matchnum) + (1 | ID),
                     nsim = nsim,
                     newdata = DataNotch,
                     newparams = list(beta = beta_k, theta = theta, sigma = sig),
                     family = gaussian)
  
  for (i in 1:nsim) {
    DataNotch$sim_thresh <- sim_ys[[i]]
    m_i <- suppressMessages(suppressWarnings(
      lmer(sim_thresh ~ notchCat * group + (1 | matchnum) + (1 | ID), data = DataNotch)
    ))
    Fmat[i, k] <- anova(m_i)["group", "F value"]
  }
  cat("Finished effect size:", effect_grid[k], "dB\n")
}

# naive power curve (nominal F(1,17) critical value)
crit_nominal <- qf(.95, df1 = 1, df2 = 17)
cat("\n--- Naive power (textbook F(1,17) critical value =", round(crit_nominal, 2), ") ---\n")
for (k in seq_along(effect_grid)) {
  cat(sprintf("effect = %2d dB : power = %.3f\n", effect_grid[k], mean(Fmat[, k] > crit_nominal)))
}

# calibrated power curve (empirical null-distribution threshold)
empirical_type1 <- mean(Fmat[, 1] > crit_nominal)
crit_calibrated <- quantile(Fmat[, 1], probs = .95)

cat("\nEmpirical Type I error at the nominal threshold:", round(empirical_type1, 3),
    "(nominal = .05)\n")
cat("Calibrated critical F (empirical 95th percentile under the true null):",
    round(crit_calibrated, 2), "\n")

cat("\n--- Calibrated power (uses the corrected threshold above) ---\n")
power_calibrated <- numeric(length(effect_grid))
for (k in seq_along(effect_grid)) {
  power_calibrated[k] <- mean(Fmat[, k] > crit_calibrated)
  cat(sprintf("effect = %2d dB : power = %.3f\n", effect_grid[k], power_calibrated[k]))
}

# interpolate the minimum detectable effect at 80% power
below80 <- max(which(power_calibrated < .80))
above80 <- min(which(power_calibrated >= .80))
if (below80 < above80) {
  x0 <- effect_grid[below80]; x1 <- effect_grid[above80]
  y0 <- power_calibrated[below80]; y1 <- power_calibrated[above80]
  min_detectable <- x0 + (.80 - y0) / (y1 - y0) * (x1 - x0)
  cat("\nInterpolated minimum detectable Group effect at 80% power (calibrated):",
      round(min_detectable, 1), "dB\n")
}
