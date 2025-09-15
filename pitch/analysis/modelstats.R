# delete all variables and close graphics
rm(list=ls())
graphics.off()

# load required packages
library(ggplot2)

# Load data
data <- read.csv("/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/pitch/table/FreqModel.csv") 

# split data
dataEB <- data[data$group=="EB", ]
dataSC <- data[data$group=="SC", ]

# merge dataframes based on the "matchnum" column for SC group
merged_df <- merge(dataSC, dataEB,
                   by = "matchnum", suffixes = c("_SC", "_EB"))

# calculate the difference in parameter estimates
merged_df$sd_diff <- log10(merged_df$X1.sd_EB) - log10(merged_df$X1.sd_SC)
merged_df$noise_diff <- log10(merged_df$X1.noise_EB) - log10(merged_df$X1.noise_SC)

# display the result
print(merged_df[, c("ID_SC", "ID_EB", "matchnum", "sd_diff", "noise_diff")])

# plot
plot1 <- ggplot(merged_df, aes(x = 1, y = sd_diff)) +
  geom_point(size = 3, alpha = .5) +
  ylim(-0.6, 0.6) +
  theme_minimal() + 
  theme(panel.grid = element_blank())

plot2 <- ggplot(merged_df, aes(x = 1, y = noise_diff)) +
  geom_point(size = 3, alpha = .5) +
  ylim(-1.5, 1) +
  theme_minimal() +
  theme(panel.grid = element_blank())

gridExtra::grid.arrange(plot1, plot2, ncol = 2)

# t-test
sd_stats <- t.test(merged_df$sd_diff, mu = 0)
noise_stats <- t.test(merged_df$noise_diff, mu = 0)
print(sd_stats)
print(noise_stats)

# correlation with music experience
cor.test(x=log10(dataEB$X1.sd), y=dataEB$music)
cor.test(x=log10(dataEB$X1.noise), y=dataEB$music)
cor.test(x=log10(dataSC$X1.sd), y=dataSC$music)
cor.test(x=log10(dataSC$X1.noise), y=dataSC$music)

# model test
library(lme4)
library(lmerTest)
model_noise1 <- lmer(log10(X1.noise) ~ group * music + (1|matchnum), data=data, REML = FALSE)
summary(model_noise1)

model_noise2 <- lmer(log10(X1.noise) ~ group + music + (1|matchnum), data=data, REML = FALSE)
summary(model_noise2)

lrt_tab <- anova(model_noise2, model_noise1)
print(lrt_tab)
