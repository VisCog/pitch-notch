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
DataFreq <- read.csv("/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/pitch/table/PitchData_R_Freq.csv")
head(DataFreq)

# Convert match number to factor
DataFreq$matchnum <- factor(DataFreq$matchnum)

# Convert Freq to log 
DataFreqLog <- within(DataFreq, {freq = log(freq)})

# Model with group x freq interaction 
FreqModelInteraction <- glmer(pcorrect ~ group * freq + (1|matchnum) + (1|subID), data=DataFreqLog, family=binomial, weights=trials, glmerControl(optimizer="bobyqa", optCtrl=list(maxfun=100000)))
summary(FreqModelInteraction)
Anova(FreqModelInteraction)

# Plot glmer model
v = seq(0.0078,0.125,length.out=100)
v = log(v)
me1 <- ggpredict(FreqModelInteraction, c("freq [v]","group"), ci.lvl=.68)
p <- ggplot(me1, aes(x,predicted, color=group)) + geom_line() + geom_ribbon(aes(ymin=conf.low, ymax=conf.high, fill=group), alpha=.2, color=NA) + geom_point(data=DataFreqLog, aes(freq, pcorrect, color=group), alpha=.3, size=4, position=position_dodge(width=.3))
p + scale_color_brewer(palette="Set1") + theme_classic() + theme(text=element_text(size=10))

# save predictions
write.csv(me1, "/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/pitch/table/ModelPredictionFreq.csv")


