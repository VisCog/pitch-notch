# Delete all variables and close graphics
rm(list=ls())
graphics.off()

# Load required packages
library(lme4)
library(lmerTest)     # p-values for fixed effects
library(ggeffects)    # for ggpredict (plotting)
library(ggplot2)
library(car)

# Load Data
DataDur <- read.csv("/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/pitch/table/PitchData_R_Dur.csv")
head(DataDur)

# Convert match number to factor
DataDur$matchnum <- factor(DataDur$matchnum)

# Convert duration to log values 
DataDurLog <- within(DataDur, {duration <- log(duration)})

# Fit logistic regression with group x duration interaction
DurModelInteraction <- glmer(pcorrect ~ group * duration + (1|matchnum) + (1|subID), data=DataDurLog, family=binomial, weight=trials, glmerControl(optimizer="bobyqa", optCtrl=list(maxfun=100000)))
summary(DurModelInteraction)
Anova(DurModelInteraction)

# Plot glmer model
v = seq(20.8125,333,length.out=100)
v = log(v)
me1 <- ggpredict(DurModelInteraction, c("duration [v]","group"), ci.lvl = .68) 
p <- ggplot(me1, aes(x,predicted, color=group)) + geom_line() + geom_ribbon(aes(ymin=conf.low, ymax=conf.high, fill=group), alpha=.2, color=NA) + geom_point(data=DataDurLog, aes(duration, pcorrect, color=group), alpha=.3, size=3, position=position_dodge(width=.2))
p + scale_color_brewer(palette="Set1") + theme_classic() + theme(text=element_text(size=10))

# save predictions
write.csv(me1, "/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/pitch/table/ModelPredictionDur.csv")


