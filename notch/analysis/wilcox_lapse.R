
library(dplyr)

# read data
df <- read.csv("/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/notch/table/Notch_tone_lapse.csv")

# average lapse
subject_lapse_avg <- df %>%
  group_by(ID, group) %>%
  summarize(mean_lapse = mean(lapse, na.rm = TRUE), .groups = "drop")

# wilcox rank-sum test (non-parametric test for 2 groups)
wilcox_test <- wilcox.test(mean_lapse ~ group, data = subject_lapse_avg)

# results
print(subject_lapse_avg)
print(wilcox_test)

# average per group
group_lapse_summary <- subject_lapse_avg %>%
  group_by(group) %>%
  summarize(
    mean_group_lapse = mean(mean_lapse),
    sd_lapse = sd(mean_lapse),
    n = n()
  )

# results
print(group_lapse_summary)
