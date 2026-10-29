library(tidyverse)
source(file.path(getwd(), "/inst/data-raw/load_all_runs.R"))

BASE_DIR <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images"
FULL_IMG_OD <- file.path(BASE_DIR, "/output/gen_swp/full_img")
M_OD <- file.path(BASE_DIR, "/models/gen_swp")

##### FIGURE 1 -- NO RESCALING -------------------------------------------######

full_img_ns_met_specs <- tibble(
  method = c("cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "interhuman", "interhuman"),
  dataset = c("keyence", "keyence", "keyence",
              "chem_screen", "chem_screen", "chem_screen",
              "combined", "combined", "combined",
              "chem_screen", "keyence"),
  variant = c("full_img", "full_img",  "full_img",
              "full_img",  "full_img",  "full_img",
              "full_img",  "full_img",  "full_img",
              "full_img",  "full_img"),
  inst_df_csv = c(
    file.path(FULL_IMG_OD, "keyence", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.7_ct-1.0", "validation_results_040126.csv"),
    file.path(FULL_IMG_OD, "keyence", "stardist_noscale", "stardist_validation_04022026_inst_metrics.csv"),
    file.path(FULL_IMG_OD, "keyence", "micro_sam_noscale", "microsam_validation_04012026_inst_metrics.csv"),
    file.path(FULL_IMG_OD, "chem_screen", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.4_ct-0.5", "validation_results_040126.csv"),
    file.path(FULL_IMG_OD, "chem_screen", "stardist_noscale", "stardist_validation_04022026_inst_metrics.csv"),
    file.path(FULL_IMG_OD, "chem_screen", "micro_sam_noscale", "microsam_validation_04022026_inst_metrics.csv"),
    file.path(FULL_IMG_OD, "combined", "cellpose_sam_noscale", "cpsam_040226_lr5e-05_ft0.7_ct-1.0", "validation_results_040226.csv"),
    file.path(FULL_IMG_OD, "combined", "stardist_noscale",  "stardist_validation_04022026_inst_metrics.csv"),
    file.path(FULL_IMG_OD, "combined", "micro_sam_noscale", "microsam_validation_04022026_inst_metrics.csv"),
    "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/interhuman_agreement/chem_screen_interagreement_konur_vs_annika_04192026.csv",
    "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/interhuman_agreement/keyence_interagreement_konur_vs_annika_04192026.csv"
  ),
  run_config_json = c(
    file.path(M_OD, "full_img", "keyence", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.7_ct-1.0", "run_config.json"),
    file.path(FULL_IMG_OD, "keyence", "stardist_noscale", "run_config.json"),
    file.path(M_OD, "full_img", "keyence", "micro_sam_noscale", "checkpoints","microsam_imgs_vit_b_lm_04012026", "run_config.json"),
    file.path(M_OD, "full_img", "chem_screen", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.4_ct-0.5", "run_config.json"),
    file.path(FULL_IMG_OD, "chem_screen", "stardist_noscale", "run_config.json"),
    file.path(M_OD, "full_img", "chem_screen", "micro_sam_noscale", "checkpoints", "microsam_imgs_vit_b_lm_04012026", "run_config.json"),
    file.path(M_OD, "full_img", "combined", "cellpose_sam_noscale", "cpsam_040226_lr5e-05_ft0.7_ct-1.0", "run_config.json"),
    file.path(FULL_IMG_OD, "combined", "stardist_noscale", "run_config.json"),
    file.path(M_OD, "full_img", "combined", "micro_sam_noscale", "checkpoints", "microsam_imgs_vit_b_lm_04022026", "run_config.json"),
    NA,
    NA
  ),
  filter_fps = c(FALSE, FALSE, FALSE,
                 FALSE, FALSE, FALSE,
                 FALSE, FALSE, FALSE,
                 FALSE, FALSE)
  )

full_img_ns_met_df <- build_metrics_df(full_img_ns_met_specs, thresh_val = 0.5) |>
  filter(file != "summary.png" | root_name != "summary") |>
  # run-config fields this object's runs never populate
  select(where(\(x) !all(is.na(x))))

save(full_img_ns_met_df, file = "data/full_img_ns_met_df.rda")

full_img_ns_rt_specs <- tibble(
  method = c("cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "interhuman", "interhuman"),
  dataset = c("keyence", "keyence", "keyence",
              "chem_screen", "chem_screen", "chem_screen",
              "combined", "combined", "combined",
              "chem_screen", "keyence"),
  variant = c("full_img", "full_img",  "full_img",
              "full_img",  "full_img",  "full_img",
              "full_img",  "full_img",  "full_img",
              "full_img",  "full_img"),
  train_epoch_csv = c(
    file.path(FULL_IMG_OD, "keyence", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.7_ct-1.0", "cellpose_cpsam_040126_lr5e-05_ft0.7_ct-1.0_epoch_metrics.csv"),
    file.path(FULL_IMG_OD, "keyence", "stardist_noscale", "stardist_stardist_vers_fluo_finetune_04022026_epoch_metrics.csv"),
    file.path(FULL_IMG_OD, "keyence", "micro_sam_noscale", "micro_sam_microsam_imgs_vit_b_lm_04012026_04012026_training_summary.json"),
    file.path(FULL_IMG_OD, "chem_screen", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.4_ct-0.5", "cellpose_cpsam_040126_lr5e-05_ft0.4_ct-0.5_epoch_metrics.csv"),
    file.path(FULL_IMG_OD, "chem_screen", "stardist_noscale", "stardist_stardist_vers_fluo_finetune_04012026_epoch_metrics.csv"),
    file.path(FULL_IMG_OD, "chem_screen", "micro_sam_noscale", "micro_sam_microsam_imgs_vit_b_lm_04012026_04012026_epoch_metrics.csv"),
    file.path(FULL_IMG_OD, "combined", "cellpose_sam_noscale", "cpsam_040226_lr5e-05_ft0.7_ct-1.0", "validation_results_040226.csv"),
    file.path(FULL_IMG_OD, "combined", "stardist_noscale", "stardist_stardist_vers_fluo_finetune_04022026_epoch_metrics.csv"),
    file.path(FULL_IMG_OD, "combined", "micro_sam_noscale", "micro_sam_microsam_imgs_vit_b_lm_04022026_04022026_epoch_metrics.csv"),
    NA,
    NA
  ),
  train_sum_json = c(
    file.path(FULL_IMG_OD, "keyence", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.7_ct-1.0", "cellpose_cpsam_040126_lr5e-05_ft0.7_ct-1.0_training_summary.json"),
    file.path(FULL_IMG_OD, "keyence", "stardist_noscale", "stardist_stardist_vers_fluo_finetune_04022026_training_summary.json"),
    file.path(FULL_IMG_OD, "keyence", "micro_sam_noscale", "micro_sam_microsam_imgs_vit_b_lm_04012026_04012026_training_summary.json"),
    file.path(FULL_IMG_OD, "chem_screen", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.4_ct-0.5", "cellpose_cpsam_040126_lr5e-05_ft0.4_ct-0.5_training_summary.json"),
    file.path(FULL_IMG_OD, "chem_screen", "stardist_noscale", "stardist_stardist_vers_fluo_finetune_04012026_training_summary.json"),
    file.path(FULL_IMG_OD, "chem_screen", "micro_sam_noscale", "micro_sam_microsam_imgs_vit_b_lm_04012026_04012026_training_summary.json"),
    file.path(FULL_IMG_OD, "combined", "cellpose_sam_noscale", "cpsam_040226_lr5e-05_ft0.7_ct-1.0", "cellpose_cpsam_040226_lr5e-05_ft0.7_ct-1.0_training_summary.json"),
    file.path(FULL_IMG_OD, "combined", "stardist_noscale", "stardist_stardist_vers_fluo_finetune_04022026_training_summary.json"),
    file.path(FULL_IMG_OD, "combined", "micro_sam_noscale", "micro_sam_microsam_imgs_vit_b_lm_04022026_04022026_training_summary.json"),
    NA,
    NA
  ),
  run_config_json = c(
    file.path(M_OD, "full_img", "keyence", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.7_ct-1.0", "run_config.json"),
    file.path(FULL_IMG_OD, "keyence", "stardist_noscale", "run_config.json"),
    file.path(M_OD, "full_img", "keyence", "micro_sam_noscale", "checkpoints","microsam_imgs_vit_b_lm_04012026", "run_config.json"),
    file.path(M_OD, "full_img", "chem_screen", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.4_ct-0.5", "run_config.json"),
    file.path(FULL_IMG_OD, "chem_screen", "stardist_noscale", "run_config.json"),
    file.path(M_OD, "full_img", "chem_screen", "micro_sam_noscale", "checkpoints", "microsam_imgs_vit_b_lm_04012026", "run_config.json"),
    file.path(M_OD, "full_img", "combined", "cellpose_sam_noscale", "cpsam_040226_lr5e-05_ft0.7_ct-1.0", "run_config.json"),
    file.path(FULL_IMG_OD, "combined", "stardist_noscale", "run_config.json"),
    file.path(M_OD, "full_img", "combined", "micro_sam_noscale", "checkpoints", "microsam_imgs_vit_b_lm_04022026", "run_config.json"),
    NA,
    NA
  )
)


full_img_ns_rt_df <- build_runtime_df(full_img_ns_rt_specs)

##### FIGURE 1 -- 50% RESCALING -------------------------------------------######
OPT_OD = "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp"

gen_comp_pw_full_img_spec <- tibble(
  method = c("cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "interhuman", "interhuman"),
  dataset = c("keyence", "keyence", "keyence",
              "chem_screen", "chem_screen",  "chem_screen",
              "combined", "combined", "combined",
              "keyence", "keyence", "keyence",
              "chem_screen", "chem_screen", "chem_screen",
              "combined",  "combined", "combined",
              "keyence", "keyence", "keyence",
              "chem_screen", "chem_screen", "chem_screen",
              "combined", "combined", "combined",
              "chem_screen", "keyence"),
  variant = c("full_img", "full_img", "full_img",
              "full_img", "full_img", "full_img",
              "full_img", "full_img", "full_img",
              "patchwise",  "patchwise",  "patchwise",
              "patchwise",  "patchwise", "patchwise",
              "patchwise",  "patchwise",  "patchwise",
              "cht", "cht", "cht",
              "cht", "cht", "cht",
              "cht", "cht", "cht",
              "full_img", "full_img"
              ),
  inst_df_csv = c(
    file.path(OPT_OD,"full_img", "keyence", "cellpose_sam_50pct", "cpsam_033126_lr5e-05_ft0.4_ct-0.5", "validation_results_033126.csv"),
    file.path(OPT_OD, "full_img", "keyence", "upd_gpu_stardist_75pct", "stardist_validation_06232026_inst_metrics.csv"),
    file.path(OPT_OD, "full_img", "keyence", "micro_sam_50pct", "microsam_validation_04032026_inst_metrics.csv"),
    file.path(OPT_OD, "full_img", "chem_screen", "cellpose_sam_33.33pct", "cpsam_040926_lr5e-05_ft0.4_ct0.0", "validation_results_040926.csv"),
    file.path(OPT_OD, "full_img", "chem_screen", "stardist_50pct", "val_stardist_vers_fluo_finetune_start_2D_versatile_fluo_03272026_ap_metrics.csv"),
    file.path(OPT_OD, "full_img", "chem_screen", "micro_sam_33.33pct", "microsam_validation_04132026_inst_metrics.csv"),
    file.path(OPT_OD, "full_img", "combined", "cellpose_sam_33.33pct", "cpsam_041126_lr5e-05_ft0.4_ct0.0", "validation_results_041126.csv"),
    file.path(OPT_OD, "full_img", "combined", "stardist_50pct", "stardist_validation_04192026_inst_metrics.csv"),
    file.path(OPT_OD, "full_img", "combined", "micro_sam_33.33pct", "microsam_validation_04132026_inst_metrics.csv"),
    file.path(OPT_OD, "patches", "keyence", "cellpose_sam_custom_sf_8", "validation", "cpsam_040726_lr5e-05_ft0.4_ct0.0", "crop_and_rotated_cellcounts_04_08_2026.csv"),
    file.path(OPT_OD, "patches", "keyence", "stardist_75pct", "crop_and_rotated_cellcounts_04_08_2026.csv"),
    file.path(OPT_OD, "patches", "keyence", "micro_sam_custom_sf_8", "crop_and_rotated_cellcounts_04_08_2026.csv"),
    file.path(OPT_OD, "patches", "chem_screen", "upd_gpu_cellpose_sam_custom_sf_8", "validation", "cpsam_070626_lr5e-05_ft0.4_ct0.0", "crop_and_rotated_cellcounts_07_09_2026.csv"),
    file.path(OPT_OD, "patches", "chem_screen", "stardist_75pct", "crop_and_rotated_cellcounts_04_08_2026.csv"),
    file.path(OPT_OD, "patches", "chem_screen", "micro_sam_custom_sf_8", "crop_and_rotated_cellcounts_07_09_2026.csv"),
    file.path(OPT_OD, "patches", "combined", "cellpose_sam_custom_sf_8", "validation", "cpsam_041026_lr5e-05_ft0.4_ct0.0", "crop_and_rotated_cellcounts_04_15_2026.csv"),
    file.path(OPT_OD, "patches", "combined", "stardist_75pct", "crop_and_rotated_cellcounts_04_13_2026.csv"),
    file.path(OPT_OD, "patches", "combined", "micro_sam_custom_sf_8", "crop_and_rotated_cellcounts_04_12_2026.csv"),
    file.path(OPT_OD, "cht", "keyence", "upd_gpu_cellpose_sam_50pct", "cpsam_061926_lr5e-05_ft0.4_ct0.0", "validation_results_061926.csv"),
    file.path(OPT_OD, "cht", "keyence", "stardist_50pct", "stardist_validation_04132026_inst_metrics.csv"),
    file.path(OPT_OD, "cht", "keyence", "micro_sam_50pct", "microsam_validation_04132026_inst_metrics.csv"),
    file.path(OPT_OD, "cht", "chem_screen", "upd_gpu_cellpose_sam_33.33pct", "cpsam_061926_lr5e-05_ft0.4_ct0.0", "validation_results_061926.csv"),
    file.path(OPT_OD, "cht", "chem_screen", "stardist_50pct", "stardist_validation_04142026_inst_metrics.csv"),
    file.path(OPT_OD, "cht", "chem_screen", "micro_sam_33.33pct", "microsam_validation_04132026_inst_metrics.csv"),
    file.path(OPT_OD, "cht", "combined", "upd_gpu_cellpose_sam_33.33pct", "cpsam_061926_lr5e-05_ft0.4_ct0.0", "validation_results_061926.csv"),
    file.path(OPT_OD, "cht", "combined", "stardist_50pct", "stardist_validation_04132026_inst_metrics.csv"),
    file.path(OPT_OD, "cht", "combined", "micro_sam_33.33pct", "microsam_validation_04132026_inst_metrics.csv"),
    "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/interhuman_agreement/chem_screen_interagreement_konur_vs_annika_04192026.csv",
    "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/interhuman_agreement/keyence_interagreement_konur_vs_annika_04192026.csv"
  ),
  run_config_json = c(
    file.path(M_OD,"full_img", "keyence", "cellpose_sam_50pct", "cpsam_033126_lr5e-05_ft0.4_ct-0.5", "run_config.json"),
    file.path(OPT_OD, "full_img", "keyence", "upd_gpu_stardist_75pct", "run_config.json"),
    file.path(M_OD, "full_img", "keyence", "micro_sam_50pct", "checkpoints", "microsam_imgs_vit_b_lm_04032026", "run_config.json"),
    file.path(M_OD, "full_img", "chem_screen", "cellpose_sam_33.33pct", "cpsam_040926_lr5e-05_ft0.4_ct0.0", "run_config.json"),
    file.path(OPT_OD, "full_img", "chem_screen", "stardist_50pct", "run_config.json"),
    file.path(M_OD, "full_img", "chem_screen", "micro_sam_33.33pct", "checkpoints", "microsam_imgs_vit_b_lm_04132026", "run_config.json"),
    file.path(M_OD, "full_img", "combined", "cellpose_sam_33.33pct", "cpsam_041126_lr5e-05_ft0.4_ct0.0", "run_config.json"),
    file.path(OPT_OD, "full_img", "combined", "stardist_50pct", "run_config.json"),
    file.path(M_OD, "full_img", "combined", "micro_sam_33.33pct", "checkpoints", "microsam_imgs_vit_b_lm_04132026", "run_config.json"),
    file.path(M_OD, "patches", "keyence", "cellpose_sam_custom_sf_8", "cpsam_040726_lr5e-05_ft0.4_ct0.0", "run_config.json"),
    file.path(OPT_OD, "patches", "keyence", "stardist_75pct", "run_config.json"),
    file.path(M_OD, "patches", "keyence", "micro_sam_custom_sf_8", "checkpoints", "microsam_imgs_vit_b_lm_04062026", "run_config.json"),
    file.path(M_OD, "patches", "chem_screen", "upd_gpu_cellpose_sam_custom_sf_8", "cpsam_070626_lr5e-05_ft0.4_ct0.0", "run_config.json"),
    file.path(OPT_OD, "patches", "chem_screen", "stardist_75pct", "run_config.json"),
    file.path(M_OD, "patches", "chem_screen", "micro_sam_custom_sf_8","checkpoints", "microsam_imgs_vit_b_lm_04152026", "run_config.json"),
    file.path(M_OD, "patches", "combined", "cellpose_sam_custom_sf_8", "cpsam_041026_lr5e-05_ft0.4_ct0.0", "run_config.json"),
    file.path(OPT_OD, "patches", "combined", "stardist_75pct", "run_config.json"),
    file.path(M_OD, "patches", "combined", "micro_sam_custom_sf_8", "checkpoints", "microsam_imgs_vit_b_lm_04112026", "run_config.json"),
    file.path(M_OD, "cht", "keyence", "upd_gpu_cellpose_sam_50pct", "cpsam_061926_lr5e-05_ft0.4_ct0.0", "run_config.json"),
    file.path(OPT_OD,"cht", "keyence", "stardist_50pct", "run_config.json"),
    file.path(M_OD, "cht", "keyence", "micro_sam_50pct", "checkpoints", "microsam_imgs_vit_b_lm_04132026", "run_config.json"),
    file.path(M_OD, "cht", "chem_screen", "upd_gpu_cellpose_sam_33.33pct", "cpsam_061926_lr5e-05_ft0.4_ct0.0", "run_config.json"),
    file.path(OPT_OD, "cht", "chem_screen", "stardist_50pct", "run_config.json"),
    file.path(M_OD, "cht", "chem_screen", "micro_sam_33.33pct", "checkpoints", "microsam_imgs_vit_b_lm_04132026", "run_config.json"),
    file.path(M_OD, "cht", "combined", "upd_gpu_cellpose_sam_33.33pct", "cpsam_061926_lr5e-05_ft0.4_ct0.0", "run_config.json"),
    file.path(OPT_OD, "cht", "combined", "stardist_50pct", "run_config.json"),
    file.path(M_OD, "cht", "combined", "micro_sam_33.33pct", "checkpoints", "microsam_imgs_vit_b_lm_04132026", "run_config.json"),
    NA,
    NA
  ),
  filter_fps = c(FALSE, FALSE, FALSE,
                 FALSE, FALSE, FALSE,
                 FALSE, FALSE, FALSE,
                 FALSE, FALSE, FALSE,
                 FALSE, FALSE, FALSE,
                 FALSE, FALSE, FALSE,
                 FALSE, FALSE, FALSE,
                 FALSE, FALSE, FALSE,
                 FALSE, FALSE, FALSE,
                 FALSE, FALSE
                 )
)

gen_comp_pw_full_img_met_df <- build_metrics_df(gen_comp_pw_full_img_spec, thresh_val = 0.5) |>
  filter(file != "summary.png" | root_name != "summary") |>
  # the chem_screen stardist_50pct full_img CSV was written with an unnamed
  # pandas index column, which read_csv() names `...1`
  select(-any_of("...1")) |>
  # run-config fields this object's runs never populate
  select(where(\(x) !all(is.na(x))))
save(gen_comp_pw_full_img_met_df, file = "data/gen_comp_pw_full_img_met_df.rda")

gen_comp_pw_full_img_training_spec <- tibble(
  method = c("cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "cellpose_sam", "stardist", "micro_sam",
             "interhuman", "interhuman"),
  dataset = c("keyence", "keyence", "keyence",
              "chem_screen", "chem_screen",  "chem_screen",
              "combined", "combined", "combined",
              "keyence", "keyence", "keyence",
              "chem_screen", "chem_screen", "chem_screen",
              "combined",  "combined", "combined",
              "keyence", "keyence", "keyence",
              "chem_screen", "chem_screen", "chem_screen",
              "combined", "combined", "combined",
              "chem_screen", "keyence"),
  variant = c("full_img", "full_img", "full_img",
              "full_img", "full_img", "full_img",
              "full_img", "full_img", "full_img",
              "patchwise",  "patchwise",  "patchwise",
              "patchwise",  "patchwise", "patchwise",
              "patchwise",  "patchwise",  "patchwise",
              "cht", "cht", "cht",
              "cht", "cht", "cht",
              "cht", "cht", "cht",
              "full_img", "full_img"
  ),
  train_epoch_csv = c(
    file.path(OPT_OD,"full_img", "keyence", "cellpose_sam_50pct", "cpsam_033126_lr5e-05_ft0.4_ct-0.5", "cellpose_cpsam_033126_lr5e-05_ft0.4_ct-0.5_epoch_metrics.csv"),
    file.path(OPT_OD, "full_img", "keyence", "upd_gpu_stardist_75pct", "stardist_stardist_vers_fluo_finetune_06232026_epoch_metrics.csv"),
    file.path(OPT_OD, "full_img", "keyence", "micro_sam_50pct", "micro_sam_microsam_imgs_vit_b_lm_04032026_04032026_epoch_metrics.csv"),
    file.path(OPT_OD, "full_img", "chem_screen", "cellpose_sam_33.33pct", "cpsam_040926_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_040926_lr5e-05_ft0.4_ct0.0_epoch_metrics.csv"),
    file.path(OPT_OD, "full_img", "chem_screen", "stardist_50pct", "stardist_stardist_vers_fluo_finetune_03272026_epoch_metrics.csv"),
    file.path(OPT_OD, "full_img", "chem_screen", "micro_sam_33.33pct", "micro_sam_microsam_imgs_vit_b_lm_04132026_04132026_epoch_metrics.csv"),
    file.path(OPT_OD, "full_img", "combined", "cellpose_sam_33.33pct", "cpsam_041126_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_041126_lr5e-05_ft0.4_ct0.0_epoch_metrics.csv"),
    file.path(OPT_OD, "full_img", "combined", "stardist_50pct", "stardist_stardist_vers_fluo_finetune_04182026_epoch_metrics.csv"),
    file.path(OPT_OD, "full_img", "combined", "micro_sam_33.33pct", "micro_sam_microsam_imgs_vit_b_lm_04132026_04132026_epoch_metrics.csv"),
    file.path(OPT_OD, "patches", "keyence", "cellpose_sam_custom_sf_8", "cpsam_040726_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_040726_lr5e-05_ft0.4_ct0.0_epoch_metrics.csv"),
    file.path(OPT_OD, "patches", "keyence", "stardist_75pct", "stardist_stardist_vers_fluo_finetune_04052026_epoch_metrics.csv"),
    file.path(OPT_OD, "patches", "keyence", "micro_sam_custom_sf_8", "micro_sam_microsam_imgs_vit_b_lm_04062026_04062026_epoch_metrics.csv"),
    file.path(OPT_OD, "patches", "chem_screen", "upd_gpu_cellpose_sam_custom_sf_8", "cpsam_070626_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_070626_lr5e-05_ft0.4_ct0.0_epoch_metrics.csv"),
    file.path(OPT_OD, "patches", "chem_screen", "stardist_75pct", "stardist_stardist_vers_fluo_finetune_04072026_epoch_metrics.csv"),
    file.path(OPT_OD, "patches", "chem_screen", "micro_sam_custom_sf_8", "micro_sam_microsam_imgs_vit_b_lm_04152026_04152026_epoch_metrics.csv"),
    file.path(OPT_OD, "patches", "combined", "cellpose_sam_custom_sf_8", "cpsam_041026_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_041026_lr5e-05_ft0.4_ct0.0_epoch_metrics.csv"),
    file.path(OPT_OD, "patches", "combined", "stardist_75pct", "stardist_stardist_vers_fluo_finetune_04082026_epoch_metrics.csv"),
    file.path(OPT_OD, "patches", "combined", "micro_sam_custom_sf_8", "micro_sam_microsam_imgs_vit_b_lm_04112026_04112026_epoch_metrics.csv"),
    file.path(OPT_OD, "cht", "keyence", "upd_gpu_cellpose_sam_50pct", "cpsam_061926_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_061926_lr5e-05_ft0.4_ct0.0_epoch_metrics.csv"),
    file.path(OPT_OD, "cht", "keyence", "stardist_50pct", "stardist_stardist_vers_fluo_finetune_04132026_epoch_metrics.csv"),
    file.path(OPT_OD, "cht", "keyence", "micro_sam_50pct", "micro_sam_microsam_imgs_vit_b_lm_04132026_04132026_epoch_metrics.csv"),
    file.path(OPT_OD, "cht", "chem_screen", "upd_gpu_cellpose_sam_33.33pct", "cpsam_061926_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_061926_lr5e-05_ft0.4_ct0.0_epoch_metrics.csv"),
    file.path(OPT_OD, "cht", "chem_screen", "stardist_50pct", "stardist_stardist_vers_fluo_finetune_04132026_epoch_metrics.csv"),
    file.path(OPT_OD, "cht", "chem_screen", "micro_sam_33.33pct", "micro_sam_microsam_imgs_vit_b_lm_04132026_04132026_epoch_metrics.csv"),
    file.path(OPT_OD, "cht", "combined", "upd_gpu_cellpose_sam_33.33pct", "cpsam_061926_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_061926_lr5e-05_ft0.4_ct0.0_epoch_metrics.csv"),
    file.path(OPT_OD, "cht", "combined", "stardist_50pct", "stardist_stardist_vers_fluo_finetune_04132026_epoch_metrics.csv"),
    file.path(OPT_OD, "cht", "combined", "micro_sam_33.33pct", "micro_sam_microsam_imgs_vit_b_lm_04132026_04132026_epoch_metrics.csv"),
    NA,
    NA
  ),
  train_sum_json = c(
    file.path(OPT_OD,"full_img", "keyence", "cellpose_sam_50pct", "cpsam_033126_lr5e-05_ft0.4_ct-0.5", "cellpose_cpsam_033126_lr5e-05_ft0.4_ct-0.5_training_summary.json"),
    file.path(OPT_OD, "full_img", "keyence", "upd_gpu_stardist_75pct", "stardist_stardist_vers_fluo_finetune_06232026_training_summary.json"),
    file.path(OPT_OD, "full_img", "keyence", "micro_sam_50pct", "micro_sam_microsam_imgs_vit_b_lm_04032026_04032026_training_summary.json"),
    file.path(OPT_OD, "full_img", "chem_screen", "cellpose_sam_33.33pct", "cpsam_040926_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_040926_lr5e-05_ft0.4_ct0.0_training_summary.json"),
    file.path(OPT_OD, "full_img", "chem_screen", "stardist_50pct", "stardist_stardist_vers_fluo_finetune_03272026_training_summary.json"),
    file.path(OPT_OD, "full_img", "chem_screen", "micro_sam_33.33pct", "micro_sam_microsam_imgs_vit_b_lm_04132026_04132026_training_summary.json"),
    file.path(OPT_OD, "full_img", "combined", "cellpose_sam_33.33pct", "cpsam_041126_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_041126_lr5e-05_ft0.4_ct0.0_training_summary.json"),
    file.path(OPT_OD, "full_img", "combined", "stardist_50pct", "stardist_stardist_vers_fluo_finetune_04182026_training_summary.json"),
    file.path(OPT_OD, "full_img", "combined", "micro_sam_33.33pct", "micro_sam_microsam_imgs_vit_b_lm_04132026_04132026_training_summary.json"),
    file.path(OPT_OD, "patches", "keyence", "cellpose_sam_custom_sf_8", "cpsam_040726_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_040726_lr5e-05_ft0.4_ct0.0_training_summary.json"),
    file.path(OPT_OD, "patches", "keyence", "stardist_75pct", "stardist_stardist_vers_fluo_finetune_04052026_training_summary.json"),
    file.path(OPT_OD, "patches", "keyence", "micro_sam_custom_sf_8", "micro_sam_microsam_imgs_vit_b_lm_04062026_04062026_training_summary.json"),
    file.path(OPT_OD, "patches", "chem_screen", "upd_gpu_cellpose_sam_custom_sf_8", "cpsam_070626_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_070626_lr5e-05_ft0.4_ct0.0_training_summary.json"),
    file.path(OPT_OD, "patches", "chem_screen", "stardist_75pct", "stardist_stardist_vers_fluo_finetune_04072026_training_summary.json"),
    file.path(OPT_OD, "patches", "chem_screen", "micro_sam_custom_sf_8", "micro_sam_microsam_imgs_vit_b_lm_04152026_04152026_training_summary.json"),
    file.path(OPT_OD, "patches", "combined", "cellpose_sam_custom_sf_8", "cpsam_041026_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_041026_lr5e-05_ft0.4_ct0.0_training_summary.json"),
    file.path(OPT_OD, "patches", "combined", "stardist_75pct", "stardist_stardist_vers_fluo_finetune_04082026_training_summary.json"),
    file.path(OPT_OD, "patches", "combined", "micro_sam_custom_sf_8", "micro_sam_microsam_imgs_vit_b_lm_04112026_04112026_training_summary.json"),
    file.path(OPT_OD, "cht", "keyence", "upd_gpu_cellpose_sam_50pct", "cpsam_061926_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_061926_lr5e-05_ft0.4_ct0.0_training_summary.json"),
    file.path(OPT_OD, "cht", "keyence", "stardist_50pct", "stardist_stardist_vers_fluo_finetune_04132026_training_summary.json"),
    file.path(OPT_OD, "cht", "keyence", "micro_sam_50pct", "micro_sam_microsam_imgs_vit_b_lm_04132026_04132026_training_summary.json"),
    file.path(OPT_OD, "cht", "chem_screen", "upd_gpu_cellpose_sam_33.33pct", "cpsam_061926_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_061926_lr5e-05_ft0.4_ct0.0_training_summary.json"),
    file.path(OPT_OD, "cht", "chem_screen", "stardist_50pct", "stardist_stardist_vers_fluo_finetune_04132026_training_summary.json"),
    file.path(OPT_OD, "cht", "chem_screen", "micro_sam_33.33pct", "micro_sam_microsam_imgs_vit_b_lm_04132026_04132026_training_summary.json"),
    file.path(OPT_OD, "cht", "combined", "upd_gpu_cellpose_sam_33.33pct", "cpsam_061926_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_061926_lr5e-05_ft0.4_ct0.0_training_summary.json"),
    file.path(OPT_OD, "cht", "combined", "stardist_50pct", "stardist_stardist_vers_fluo_finetune_04132026_training_summary.json"),
    file.path(OPT_OD, "cht", "combined", "micro_sam_33.33pct", "micro_sam_microsam_imgs_vit_b_lm_04132026_04132026_training_summary.json"),
    NA,
    NA
  ),
  run_config_json = c(
    file.path(M_OD,"full_img", "keyence", "cellpose_sam_50pct", "cpsam_033126_lr5e-05_ft0.4_ct-0.5", "run_config.json"),
    file.path(OPT_OD, "full_img", "keyence", "upd_gpu_stardist_75pct", "run_config.json"),
    file.path(M_OD, "full_img", "keyence", "micro_sam_50pct", "checkpoints", "microsam_imgs_vit_b_lm_04032026", "run_config.json"),
    file.path(M_OD, "full_img", "chem_screen", "cellpose_sam_33.33pct", "cpsam_040926_lr5e-05_ft0.4_ct0.0", "run_config.json"),
    file.path(OPT_OD, "full_img", "chem_screen", "stardist_50pct", "run_config.json"),
    file.path(M_OD, "full_img", "chem_screen", "micro_sam_33.33pct", "checkpoints", "microsam_imgs_vit_b_lm_04132026", "run_config.json"),
    file.path(M_OD, "full_img", "combined", "cellpose_sam_33.33pct", "cpsam_041126_lr5e-05_ft0.4_ct0.0", "run_config.json"),
    file.path(OPT_OD, "full_img", "combined", "stardist_50pct", "run_config.json"),
    file.path(M_OD, "full_img", "combined", "micro_sam_33.33pct", "checkpoints", "microsam_imgs_vit_b_lm_04132026", "run_config.json"),
    file.path(M_OD, "patches", "keyence", "cellpose_sam_custom_sf_8", "cpsam_040726_lr5e-05_ft0.4_ct0.0", "run_config.json"),
    file.path(OPT_OD, "patches", "keyence", "stardist_75pct", "run_config.json"),
    file.path(M_OD, "patches", "keyence", "micro_sam_custom_sf_8", "checkpoints", "microsam_imgs_vit_b_lm_04062026", "run_config.json"),
    file.path(M_OD, "patches", "chem_screen", "upd_gpu_cellpose_sam_custom_sf_8", "cpsam_070626_lr5e-05_ft0.4_ct0.0", "run_config.json"),
    file.path(OPT_OD, "patches", "chem_screen", "stardist_75pct", "run_config.json"),
    file.path(M_OD, "patches", "chem_screen", "micro_sam_custom_sf_8","checkpoints", "microsam_imgs_vit_b_lm_04152026", "run_config.json"),
    file.path(M_OD, "patches", "combined", "cellpose_sam_custom_sf_8", "cpsam_041026_lr5e-05_ft0.4_ct0.0", "run_config.json"),
    file.path(OPT_OD, "patches", "combined", "stardist_75pct", "run_config.json"),
    file.path(M_OD, "patches", "combined", "micro_sam_custom_sf_8", "checkpoints", "microsam_imgs_vit_b_lm_04112026", "run_config.json"),
    file.path(M_OD, "cht", "keyence", "upd_gpu_cellpose_sam_50pct", "cpsam_061926_lr5e-05_ft0.4_ct0.0", "run_config.json"),
    file.path(OPT_OD,"cht", "keyence", "stardist_50pct", "run_config.json"),
    file.path(M_OD, "cht", "keyence", "micro_sam_50pct", "checkpoints", "microsam_imgs_vit_b_lm_04132026", "run_config.json"),
    file.path(M_OD, "cht", "chem_screen", "upd_gpu_cellpose_sam_33.33pct", "cpsam_061926_lr5e-05_ft0.4_ct0.0", "run_config.json"),
    file.path(OPT_OD, "cht", "chem_screen", "stardist_50pct", "run_config.json"),
    file.path(M_OD, "cht", "chem_screen", "micro_sam_33.33pct", "checkpoints", "microsam_imgs_vit_b_lm_04132026", "run_config.json"),
    file.path(M_OD, "cht", "combined", "upd_gpu_cellpose_sam_33.33pct", "cpsam_061926_lr5e-05_ft0.4_ct0.0", "run_config.json"),
    file.path(OPT_OD, "cht", "combined", "stardist_50pct", "run_config.json"),
    file.path(M_OD, "cht", "combined", "micro_sam_33.33pct", "checkpoints", "microsam_imgs_vit_b_lm_04132026", "run_config.json"),
    NA,
    NA
  )
)

cs_cht_dir <- file.path(BASE_DIR, "output/own_lab_sweep/cht_training/chem_screen_gpu_usage_retrain/chem_screen_cht_gpu_retrain_combo_007__combo_000__default")
cs_cht_sm_dir <- file.path(cs_cht_dir, "full_img_split")
cs_cht_l_dir <- file.path(cs_cht_dir, "large_img_split")

k_cht_dir <- file.path(BASE_DIR, "output/own_sweep/cht_training/keyence_gpu_usage_retrain/keyence_cht_gpu_retrain_combo_008__combo_000__default/full_img_split")

cht_seg_rt_training_spec <- tibble(
  method = c("u_net", "u_net", "u_net"),
  dataset = c("keyence", "chem_screen", "chem_screen"),
  variant = c("cht_seg", "cht_seg", "cht_seg_large"),
  train_epoch_csv = c(
    file.path(k_cht_dir, "Unet_tail_pick_red_original_06252026_epoch_metrics.csv"),
    file.path(cs_cht_sm_dir, "Unet_tail_pick_red_original_rotation_06252026_epoch_metrics.csv"),
    file.path(cs_cht_l_dir, "Unet_tail_pick_red_original_rotation_06252026_epoch_metrics.csv")
    ),
  train_sum_json = c(
    file.path(k_cht_dir, "Unet_tail_pick_red_original_06252026_training_summary.json"),
    file.path(cs_cht_sm_dir, "Unet_tail_pick_red_original_rotation_06252026_training_summary.json"),
    file.path(cs_cht_l_dir, "Unet_tail_pick_red_original_rotation_06252026_training_summary.json")
  ),
  run_config_json = c(
    file.path(k_cht_dir, "best_Unet_tail_pick_red_original_06252026.json"),
    file.path(cs_cht_sm_dir, "best_Unet_tail_pick_red_original_rotation_06252026.json"),
    file.path(cs_cht_l_dir, "best_Unet_tail_pick_red_original_rotation_06252026.json")
  )
)

cht_seg_training_rt_df <- build_runtime_df(cht_seg_rt_training_spec) |>
  # training-config fields this object's runs never populate
  select(where(\(x) !all(is.na(x))))
save(cht_seg_training_rt_df, file = "data/cht_seg_training_rt_df.rda")

gen_comp_pw_full_img_rt_df <- build_runtime_df(gen_comp_pw_full_img_training_spec) |>
  # interhuman has no training runs, so its spec rows are empty
  filter(method != "interhuman") |>
  # training-config fields this object's runs never populate
  select(where(\(x) !all(is.na(x))))
save(gen_comp_pw_full_img_rt_df, file = "data/gen_comp_pw_full_img_rt_df.rda")


