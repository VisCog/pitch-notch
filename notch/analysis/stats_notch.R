# Delete all variables and close graphics
rm(list=ls())
graphics.off()

# Load required packages
library(lme4)
library(lmerTest)

# Load data
DataNotch <- read.csv("/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/notch/table/Notch_tone_lapse.csv") 
head(DataNotch)

# Scatter plot 
dataEB <- DataNotch[DataNotch$group=="EB", ]
dataSC <- DataNotch[DataNotch$group=="SC", ]

par(mfrow=c(1,2))
plot(dataEB$condition, dataEB$thresh, col=rgb(red=1,green=0,blue=0,alpha=.4), pch=16, ylim=c(-10,50))
plot(dataSC$condition, dataSC$thresh, col=rgb(red=0,green=0,blue=1,alpha=.4), pch=16, ylim=c(-10,50))

# Make notch as a categorical variable
DataNotch$notchCat <- factor(DataNotch$condition)
DataNotch$matchnum <- factor(DataNotch$matchnum)

# Linear regression  
NotchModelInteraction <- lmer(thresh ~ notchCat*group + (1|matchnum) + (1|ID), data=DataNotch)
anova(NotchModelInteraction)

