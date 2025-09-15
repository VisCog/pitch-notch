
library(readxl)
library(tidyr)
library(dplyr)
library(stringr)

# read xlsx
df <- read_excel("/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/notch/table/Thresholds_tone_lapse.xlsx")

# add group column
df <- df %>%
  mutate(group = case_when(
    str_detect(ID, "EB") ~ "EB",
    str_detect(ID, "NS") ~ "SC",
    TRUE ~ "Other"
  ))

# long format
long_df <- df %>%
  pivot_longer(
    cols = matches("^(thresh|slope|lapse)-"),
    names_to = c("parameter", "condition"),
    names_sep = "-",
    values_to = "value"
  )

# wider to create separate columns for each parameter
wide_df <- long_df %>%
  pivot_wider(
    names_from = parameter,
    values_from = value
  )

# select columns and reorder
wide_df <- wide_df %>%
  select(ID, group, condition, thresh, slope, lapse, matchnum)

# write to csv
write.csv(wide_df, "/Users/wpark78/Dropbox/WoonJuPark/Projects/active/pitch-notch/notch/table/Notch_tone_lapse.csv", row.names = FALSE)

