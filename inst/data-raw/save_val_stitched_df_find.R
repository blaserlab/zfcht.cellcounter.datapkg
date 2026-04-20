GEOM_PATH <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/shared_splits"
INF_CSV <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp/val_paths.csv"

test_me_dir <-  c(
  file.path(FULL_IMG_OD, "keyence", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.7_ct-1.0", "validation_results_040126.csv"),
  file.path(FULL_IMG_OD, "keyence", "stardist_noscale", "stardist_validation_04022026_inst_metrics.csv"),
  file.path(FULL_IMG_OD, "keyence", "micro_sam_noscale", "microsam_validation_04012026_inst_metrics.csv"),
  file.path(FULL_IMG_OD, "chem_screen", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.4_ct-0.5", "validation_results_040126.csv"),
  file.path(FULL_IMG_OD, "chem_screen", "stardist_noscale", "stardist_validation_04022026_inst_metrics.csv"),
  file.path(FULL_IMG_OD, "chem_screen", "micro_sam_noscale", "microsam_validation_04022026_inst_metrics.csv"),
  file.path(FULL_IMG_OD, "combined", "cellpose_sam_noscale", "cpsam_040226_lr5e-05_ft0.7_ct-1.0", "validation_results_040226.csv"),
  file.path(FULL_IMG_OD, "combined", "stardist_noscale",  "stardist_validation_04022026_inst_metrics.csv"),
  file.path(OPT_OD,"full_img", "keyence", "cellpose_sam_50pct", "cpsam_033126_lr5e-05_ft0.4_ct-0.5", "validation_results_033126.csv"),
  file.path(OPT_OD, "full_img", "keyence", "stardist_50pct", "val_stardist_vers_fluo_finetune_start_2D_versatile_fluo_03232026_ap_metrics.csv"),
  file.path(OPT_OD, "full_img", "keyence", "micro_sam_50pct", "microsam_validation_04032026_inst_metrics.csv"),
  file.path(OPT_OD, "full_img", "chem_screen", "cellpose_sam_33.33pct", "cpsam_040926_lr5e-05_ft0.4_ct0.0", "validation_results_040926.csv"),
  file.path(OPT_OD, "full_img", "chem_screen", "stardist_50pct", "val_stardist_vers_fluo_finetune_start_2D_versatile_fluo_03272026_ap_metrics.csv"),
  file.path(OPT_OD, "full_img", "chem_screen", "micro_sam_33.33pct", "microsam_validation_04132026_inst_metrics.csv"),
  file.path(OPT_OD, "full_img", "combined", "cellpose_sam_33.33pct", "cpsam_041126_lr5e-05_ft0.4_ct0.0", "validation_results_041126.csv"),
  file.path(OPT_OD, "full_img", "combined", "stardist_50pct", "stardist_validation_04192026_inst_metrics.csv"),
  file.path(OPT_OD, "full_img", "combined", "micro_sam_33.33pct", "microsam_validation_04132026_inst_metrics.csv"),
  file.path(OPT_OD, "cht", "keyence", "cellpose_sam_50pct", "cpsam_041326_lr5e-05_ft0.4_ct0.0", "validation_results_041326.csv"),
  file.path(OPT_OD, "cht", "keyence", "stardist_50pct", "stardist_validation_04132026_inst_metrics.csv"),
  file.path(OPT_OD, "cht", "keyence", "micro_sam_50pct", "microsam_validation_04132026_inst_metrics.csv"),
  file.path(OPT_OD, "cht", "chem_screen", "cellpose_sam_33.33pct", "cpsam_041326_lr5e-05_ft0.4_ct0.0", "validation_results_041326.csv"),
  file.path(OPT_OD, "cht", "chem_screen", "stardist_50pct", "stardist_validation_04142026_inst_metrics.csv"),
  file.path(OPT_OD, "cht", "chem_screen", "micro_sam_33.33pct", "microsam_validation_04132026_inst_metrics.csv"),
  file.path(OPT_OD, "cht", "combined", "cellpose_sam_33.33pct", "cpsam_041326_lr5e-05_ft0.4_ct0.0", "validation_results_041326.csv"),
  file.path(OPT_OD, "cht", "combined", "stardist_50pct", "stardist_validation_04132026_inst_metrics.csv"),
  file.path(OPT_OD, "cht", "combined", "micro_sam_33.33pct", "microsam_validation_04132026_inst_metrics.csv")
)


get_geom_config_path <- function(path, root_dir) {
  path <- normalizePath(path, winslash = "/", mustWork = FALSE)

  m <- regexec(".*/(full_img|cht|patches)/([^/]+)/.*", path)
  reg <- regmatches(path, m)[[1]]

  if (length(reg) == 3) {
    split <- reg[3]
    return(file.path(root_dir, split, "geom_config.json"))
  }

  NA_character_
}

get_validation_dir <- function(path) {
  path <- normalizePath(path, winslash = "/", mustWork = FALSE)

  # default: dirname(path)/validation
  default_dir <- file.path(dirname(path), "validation")

  # if default exists, use it
  if (dir.exists(default_dir)) {
    return(default_dir)
  }

  # special fallback for cellpose_sam
  if (grepl("cellpose_sam", path, fixed = TRUE)) {
    run_dir <- dirname(path)
    run_name <- basename(run_dir)
    model_dir <- dirname(run_dir)

    alt_dir <- file.path(model_dir, "validation", run_name, "validation")

    if (dir.exists(alt_dir)) {
      return(alt_dir)
    }
  }

  # if neither exists, return default
  default_dir
}

validation_check_df <- tibble::tibble(
  file_path = test_me_dir,
  validation_dir = vapply(file_path, get_validation_dir, character(1)),
  geom_config_path = vapply(
    test_me_dir,
    get_geom_config_path,
    character(1),
    root_dir = GEOM_PATH
  )
) |>
  dplyr::mutate(
    validation_dir_exists = dir.exists(validation_dir),
    geom_config_exists = file.exists(geom_config_path)
  ) |>
  dplyr::filter(!(grepl("micro_sam", file_path) & grepl("/cht/", file_path)))

write_csv(validation_check_df, file = INF_CSV)
