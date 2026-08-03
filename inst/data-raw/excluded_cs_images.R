library(tidyverse)
library(scales)

root_dir <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images"

date_08282025_path <- file.path(
  root_dir,
  "08292025_images_and_analysis",
  "08282025_analysis.csv"
)

date_12092025_path <- file.path(
  root_dir,
  "12092025_images_and_analysis",
  "12092025_analysis.csv"
)

date_08282025_df <- read_csv(date_08282025_path) |>
  select(-path)
date_12092025_df <- read_csv(date_12092025_path) |>
  mutate(note = NA)

chem_screen_excluded_imgs <- rbind(date_08282025_df, date_12092025_df) |>
  filter(treatment %in% c("ibrutinib", "untreated"))
save(chem_screen_excluded_imgs, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/chem_screen_excluded_imgs.rda")
