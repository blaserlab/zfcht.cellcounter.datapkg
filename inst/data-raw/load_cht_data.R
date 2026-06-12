library(tidyverse)

dataset_pref_order <- c("Keyence", "Chem Screen", "Oversized\nChem Screen")

cs_output_dir <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/own_lab_sweep/cht_training/chem_screen/chem_screen_cht__combo_007"
k_output_dir <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/own_sweep/cht_training/keyence/keyence_cht__combo_008"

cs_notlarge_df = file.path(cs_output_dir, "full_img_split", "full_img_split_pick_red_original_rotation_tested_04_07_2026_per_img_dice_met.csv")
cs_large_df = file.path(cs_output_dir, "large_img_split", "large_img_split_pick_red_original_rotation_tested_04_07_2026_per_img_dice_met.csv")
k_df = file.path(k_output_dir, "full_img_split", "full_img_split_pick_red_original_tested_04_06_2026_per_img_dice_met.csv")

cs_notlarge_json = file.path(cs_output_dir, "full_img_split", "best_Unet_tail_pick_red_original_rotation_04072026.json")
cs_large_json = file.path(cs_output_dir, "large_img_split", "best_Unet_tail_pick_red_original_rotation_04072026.json")
k_json = file.path(k_output_dir, "full_img_split", "best_Unet_tail_pick_red_original_04062026.json")
.
method_color_map <- c(
  "stardist"     = "#009E73",
  "stardist_noscale" = "#99D8C7",
  "stardist_50" = "#00543D",
  "stardist_75" = "#33B18F",
  "stardist_100" = "#99D8C7",
  "micro_sam"    = "#D55E00",
  "combined"   = "#CC79A7",
  "keyence"      = "#E41A1C",
  "chem_screen"  = "#B8860B",
  "chem_screen_large" = "#533c05",
  "cellpose_sam" = "#0072B2",
  "own_method" = "#CC79A7",
  "uw" = "#984EA3",
  "interhuman" = "grey55"
)

build_cht_results_data <- function(
    dfs,
    json_paths,
    dataset_names,
    methods = dataset_names,
    metric_cols = c("cell_detected_frac", "single_dice"),
    dataset_order = dataset_pref_order
) {
  stopifnot(length(dfs) == length(json_paths))
  stopifnot(length(dfs) == length(dataset_names))
  stopifnot(length(dfs) == length(methods))

  all_df <- purrr::map_dfr(seq_along(dfs), function(i) {
    dict <- jsonlite::read_json(path.expand(json_paths[i]), simplifyVector = TRUE)
    n_train <- length(dict[["train_imgs"]])

    readr::read_csv(path.expand(dfs[i]), show_col_types = FALSE) |>
      tidyr::pivot_longer(
        cols = dplyr::all_of(metric_cols),
        names_to = "metric",
        values_to = "value"
      ) |>
      dplyr::mutate(
        dataset = factor(dataset_names[i], levels = dataset_order),
        method = factor(methods[i], levels = names(method_color_map)),
        n_train = n_train,
        source_csv = path.expand(dfs[i]),
        source_json = path.expand(json_paths[i])
      )
  }) |>
    dplyr::mutate(
      dataset_label = paste0(as.character(dataset), "\n(n=", n_train, ")")
    )

  label_levels <- all_df |>
    dplyr::distinct(dataset, dataset_label) |>
    dplyr::arrange(dataset) |>
    dplyr::pull(dataset_label)

  all_df <- all_df |>
    dplyr::mutate(
      dataset_label = factor(dataset_label, levels = label_levels)
    )

  mean_df <- all_df |>
    dplyr::group_by(metric, dataset, dataset_label, method, n_train) |>
    dplyr::summarise(
      mean_value = mean(value, na.rm = TRUE),
      sd_value = sd(value, na.rm = TRUE),
      .groups = "drop"
    ) |>
    dplyr::mutate(
      ymin = pmax(mean_value - sd_value, 0),
      ymax = pmin(mean_value + sd_value, 1)
    )

  list(
    data = all_df,
    mean_data = mean_df
  )
}

chosen_cht_model_val_data = build_cht_results_data(dfs = c(k_df, cs_notlarge_df, cs_large_df),
                                                   json_paths =  c(k_json, cs_notlarge_json, cs_large_json),
                                                   dataset_names = c("Keyence","Chem Screen", "Oversized\nChem Screen"),
                                                   methods = c("keyence", "chem_screen", "chem_screen_large"),
                                                   dataset_order = dataset_pref_order
                       )
save(chosen_cht_model_val_data, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/chosen_cht_model_val_data.rda")

