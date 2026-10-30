library(tidyverse)
library(fs)

load_treatment_untreat_cellcounts <- function(
    treatment_inference_dir,
    cellcount_pattern = "_cellcounts.*\\.csv$",
    target_threshold = 0.5,
    threshold_tol = 1e-3
) {
  treatment_inference_dir <- path_expand(treatment_inference_dir)

  if (!dir_exists(treatment_inference_dir)) {
    stop("Directory does not exist: ", treatment_inference_dir)
  }

  drug_dirs <- dir_ls(
    treatment_inference_dir,
    type = "directory",
    recurse = FALSE
  )

  map_dfr(drug_dirs, function(drug_dir) {
    drug <- path_file(drug_dir)

    cellcount_files <- dir_ls(
      drug_dir,
      regexp = cellcount_pattern,
      type = "file",
      recurse = FALSE
    )

    if (length(cellcount_files) == 0) {
      warning("No cellcount CSV found for drug: ", drug)
      return(NULL)
    }

    if (length(cellcount_files) > 1) {
      warning(
        "Multiple cellcount CSVs found for drug: ",
        drug,
        ". Using first: ",
        path_file(cellcount_files[1])
      )
    }

    csv_path <- cellcount_files[1]

    read_csv(csv_path, show_col_types = FALSE) |>
      mutate(
        threshold = as.numeric(threshold),
        model_treatment = drug,
        source_csv = as.character(csv_path)
      ) |>
      filter(
        inst_seg_type == "fps",
        abs(threshold - target_threshold) < threshold_tol
      )
  })
}


konur_counts <- readr::read_csv(
  "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/combined_dirs/cs_drug_map.csv",
  show_col_types = FALSE
) |>
  distinct(root_name, .keep_all = TRUE)

chem_screen_treatment_counts_df <- load_treatment_untreat_cellcounts(
  "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp/inference/own_methods/full_pipeline/treat_untreat_inf_alt_rot"
) |>
  left_join(konur_counts, by = "root_name") |>
  mutate(
    concentration   = as.numeric(concentration),
    treatment_clean = str_to_lower(treatment),
    tp              = as.numeric(tp),
    fp              = as.numeric(fp),
    model_count     = tp + fp
  ) |>
  select(
    root_name,
    model_treatment,
    treatment,
    treatment_clean,
    concentration,
    mcherry_score,
    model_count
  )

save(chem_screen_treatment_counts_df, file = "data/chem_screen_treatment_counts_df.rda")
