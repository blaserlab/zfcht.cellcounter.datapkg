library(tidyverse)

root_dir <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images"

# The first CSV is named 08282025 but sits in the 08292025 folder; image
# names (root_name) use 08292025, so image_date follows the image names.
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

date_08282025_df <- read_csv(date_08282025_path, show_col_types = FALSE) |>
  select(-path) |>
  mutate(image_date = "08292025")

# The 12092025 analysis has no notes column
date_12092025_df <- read_csv(date_12092025_path, show_col_types = FALSE) |>
  mutate(note = NA_character_, image_date = "12092025")

chem_screen_excluded_imgs <- bind_rows(date_08282025_df, date_12092025_df) |>
  filter(treatment %in% c("ibrutinib", "untreated")) |>
  relocate(image_date)

save(chem_screen_excluded_imgs, file = "data/chem_screen_excluded_imgs.rda")
