
rm(list=ls())
graphics.off()

library(ggplot2)
library(lme4)
library(lmerTest)
library(performance)   # Nakagawa's R2 for semi-partial R2 / Cohen's f2
library(effectsize)    # Cohen's d

# load data
data <- read.csv("/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/pitch/table/FreqModel.csv")

# split data
dataEB <- data[data$group=="EB", ]
dataSC <- data[data$group=="SC", ]

# merge dataframes based on the "matchnum" column for SC group
merged_df <- merge(dataSC, dataEB, by = "matchnum", suffixes = c("_SC", "_EB"))

# calculate the difference in parameter estimates
merged_df$sd_diff    <- log10(merged_df$X1.sd_EB)    - log10(merged_df$X1.sd_SC)
merged_df$noise_diff <- log10(merged_df$X1.noise_EB) - log10(merged_df$X1.noise_SC)

# display the result
print(merged_df[, c("ID_SC", "ID_EB", "matchnum", "sd_diff", "noise_diff")])

##############################################################################
# mixed-effects model: music x group on internal NOISE

model_noise1 <- lmer(log10(X1.noise) ~ group * music + (1|matchnum), data = data, REML = FALSE)
summary(model_noise1)
model_noise2 <- lmer(log10(X1.noise) ~ group + music + (1|matchnum), data = data, REML = FALSE)
summary(model_noise2)

lrt_noise <- anova(model_noise2, model_noise1)
print(lrt_noise)

# effect size / CI for the noise model 
cat("\n--- Wald 95% CI, fixed effects (model_noise1) ---\n")
print(confint(model_noise1, method = "Wald", parm = "beta_"))

cat("\n--- Wald 95% CI, fixed effects (model_noise2) ---\n")
print(confint(model_noise2, method = "Wald", parm = "beta_"))

r2m <- function(model) performance::r2_nakagawa(model)$R2_marginal
R2m_full_noise  <- r2m(model_noise1)
R2m_noint_noise <- r2m(model_noise2)
dR2_noise <- R2m_full_noise - R2m_noint_noise
f2_noise  <- dR2_noise / (1 - R2m_full_noise)
cat("\n--- Semi-partial R2 / Cohen's f2, group:music interaction (noise) ---\n")
cat("delta R2:", dR2_noise, "  Cohen's f2:", f2_noise, "\n")

##############################################################################
## mixed-effects model: music x group on frequency TUNING

model_tuning1 <- lmer(log10(X1.sd) ~ group * music + (1|matchnum), data = data, REML = FALSE)
summary(model_tuning1)
model_tuning2 <- lmer(log10(X1.sd) ~ group + music + (1|matchnum), data = data, REML = FALSE)
summary(model_tuning2)

lrt_tuning <- anova(model_tuning2, model_tuning1)
print(lrt_tuning)

# effect size / CI for the tuning model 
cat("\n--- Wald 95% CI, fixed effects (model_tuning1) ---\n")
print(confint(model_tuning1, method = "Wald", parm = "beta_"))

R2m_full_tuning  <- r2m(model_tuning1)
R2m_noint_tuning <- r2m(model_tuning2)
dR2_tuning <- R2m_full_tuning - R2m_noint_tuning
f2_tuning  <- dR2_tuning / (1 - R2m_full_tuning)
cat("\n--- Semi-partial R2 / Cohen's f2, group:music interaction (tuning) ---\n")
cat("delta R2:", dR2_tuning, "  Cohen's f2:", f2_tuning, "\n")

# SC slope: sum of the music main effect and the interaction term: 0.004119 + (-0.004954) = -0.000835

##############################################################################
# sensitivity analysis
library(simr)

# tuning 

# refit using lme4's lmer explicitly (not lmerTest's), which is what simr expects
model_tuning1_simr <- lme4::lmer(log10(X1.sd) ~ group * music + (1|matchnum),
                                 data = data, REML = FALSE)

# double check the exact coefficient name before assigning to it
print(names(fixef(model_tuning1_simr)))
# should show: "(Intercept)" "groupSC" "music" "groupSC:music"

# refine around the crossing point
effect_sizes_fine <- seq(-0.006, -0.008, by = -0.0005)
power_results_fine <- data.frame(effect = effect_sizes_fine, power = NA, lower = NA, upper = NA)

for (i in seq_along(effect_sizes_fine)) {
  m <- model_tuning1_simr
  fixef(m)["groupSC:music"] <- effect_sizes_fine[i]
  sim <- powerSim(m, test = fixed("group:music", "lr"), nsim = 500, seed = 1)
  power_results_fine[i, c("power","lower","upper")] <- c(summary(sim)$mean,
                                                         summary(sim)$lower,
                                                         summary(sim)$upper)
}
print(power_results_fine)

# noise

# Refit with plain lme4::lmer (not lmerTest) for simr compatibility
model_noise1_simr <- lme4::lmer(log10(X1.noise) ~ group * music + (1|matchnum),
                                data = data, REML = FALSE)

# confirm term-label name for the interaction (should be "group:music")
attr(terms(model_noise1_simr), "term.labels")
names(fixef(model_noise1_simr))  # confirm coefficient name is "groupSC:music"

# coarse sweep
effect_sizes_noise <- c(-0.002, -0.004, -0.006, -0.008, -0.010, -0.012)
power_results_noise <- data.frame(effect = effect_sizes_noise, power = NA, lower = NA, upper = NA)

for (i in seq_along(effect_sizes_noise)) {
  m <- model_noise1_simr
  fixef(m)["groupSC:music"] <- effect_sizes_noise[i]
  stopifnot(fixef(m)["groupSC:music"] == effect_sizes_noise[i])
  
  sim <- powerSim(m, test = fixed("group:music", "lr"), nsim = 500, seed = 1)
  power_results_noise[i, c("power","lower","upper")] <- c(summary(sim)$mean,
                                                          summary(sim)$lower,
                                                          summary(sim)$upper)
}
print(power_results_noise)

# extend beyond -0.012 since 80% power hasn't been reached yet
effect_sizes_noise_fine <- seq(-0.012, -0.017, by = -0.0005)
power_results_noise_fine <- data.frame(effect = effect_sizes_noise_fine, power = NA, lower = NA, upper = NA)

for (i in seq_along(effect_sizes_noise_fine)) {
  m <- model_noise1_simr
  fixef(m)["groupSC:music"] <- effect_sizes_noise_fine[i]
  sim <- powerSim(m, test = fixed("group:music", "lr"), nsim = 500, seed = 1)
  power_results_noise_fine[i, c("power","lower","upper")] <- c(summary(sim)$mean,
                                                               summary(sim)$lower,
                                                               summary(sim)$upper)
}
print(power_results_noise_fine)
