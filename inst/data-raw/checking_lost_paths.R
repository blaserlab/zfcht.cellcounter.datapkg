library(tidyverse)
full_img_ns_met_specs = readRDS("data/full_img_ns_met_specs.Rda")

check_missing_paths <- function(spec_df, spec_name = deparse(substitute(spec_df))) {

  path_cols <- names(spec_df)[
    str_detect(names(spec_df), "(csv|json|path|file|rda)$")
  ]

  spec_df |>
    mutate(row_id = row_number()) |>
    pivot_longer(
      cols = all_of(path_cols),
      names_to = "path_type",
      values_to = "path"
    ) |>
    filter(!is.na(path), path != "") |>
    mutate(
      spec_name = spec_name,
      path_expanded = path.expand(path),
      exists = file.exists(path_expanded)
    ) |>
    filter(!exists) |>
    select(
      spec_name,
      row_id,
      method,
      dataset,
      variant,
      path_type,
      path
    )
}

all_specs <- list(
  full_img_ns_met_specs = full_img_ns_met_specs,
  full_img_ns_rt_specs = full_img_ns_rt_specs,
  gen_comp_pw_full_img_spec = gen_comp_pw_full_img_spec,
  gen_comp_pw_full_img_training_spec = gen_comp_pw_full_img_training_spec
)

missing_paths_all <- imap_dfr(
  all_specs,
  ~ check_missing_paths(.x, spec_name = .y)
)

missing_paths_all

missing_paths_all |>
  count(spec_name, path_type)
