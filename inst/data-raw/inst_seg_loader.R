library(tidyverse)
load("data/own_dbs_cell_simplemetrics_df.rda")

make_inst_stats <- function(
    filepaths,
    img_types = NULL,
    instance_types = c("cc", "recop", "fps"),
    file_col = "file",
    threshold_keep = 0.5
) {
  stopifnot(length(filepaths) > 0)
  if (is.null(img_types)) img_types <- tools::file_path_sans_ext(basename(filepaths))
  stopifnot(length(img_types) == length(filepaths))

  load_one <- function(path, img_type) {
    df <- readr::read_csv(path, show_col_types = FALSE) |>
      dplyr::mutate(img_type = img_type)

    three_dfs <- purrr::map(instance_types, function(x) {
      tmp <- df |>
        dplyr::select(
          all_of(file_col), threshold, ends_with(x),
          rgb_to_grey, aug_type, thr_relative,
          minsize_frac_area, min_distance_frac_radius,
          img_type
        )

      colnames(tmp) <- sub(paste0("_(?:", x, ")$"), "", colnames(tmp), perl = TRUE)

      tmp |>
        dplyr::mutate(
          inst_type = x,
          recall = tp / (tp + fn),
          f1 = (2 * ap * recall) / (ap + recall)
        )
    })

    dplyr::bind_rows(three_dfs) |>
      dplyr::filter(threshold == threshold_keep)
  }

  inst_met <- purrr::map2_dfr(filepaths, img_types, load_one)

  per_image <- inst_met |>
    dplyr::group_by(
      img_type,
      threshold, inst_type, rgb_to_grey, aug_type, thr_relative,
      minsize_frac_area, min_distance_frac_radius,
      .data[[file_col]]
    ) |>
    dplyr::summarise(
      tp = sum(tp, na.rm = TRUE),
      fp = sum(fp, na.rm = TRUE),
      fn = sum(fn, na.rm = TRUE),
      precision_img = dplyr::if_else(tp + fp > 0, tp / (tp + fp), NA_real_),
      recall_img    = dplyr::if_else(tp + fn > 0, tp / (tp + fn), NA_real_),
      f1_img        = dplyr::if_else((2 * tp + fp + fn) > 0, (2 * tp) / (2 * tp + fp + fn), NA_real_),
      .groups = "drop"
    )

  inst_stats <- per_image |>
    dplyr::group_by(
      img_type,
      threshold, inst_type, rgb_to_grey, aug_type, thr_relative,
      minsize_frac_area, min_distance_frac_radius
    ) |>
    dplyr::summarise(
      n_images = dplyr::n(),
      tp = sum(tp, na.rm = TRUE),
      fp = sum(fp, na.rm = TRUE),
      fn = sum(fn, na.rm = TRUE),
      precision_total = dplyr::if_else(tp + fp > 0, tp / (tp + fp), NA_real_),
      recall_total    = dplyr::if_else(tp + fn > 0, tp / (tp + fn), NA_real_),
      f1_total        = dplyr::if_else((2 * tp + fp + fn) > 0, (2 * tp) / (2 * tp + fp + fn), NA_real_),
      precision_per_img = mean(precision_img, na.rm = TRUE),
      recall_per_img    = mean(recall_img, na.rm = TRUE),
      f1_per_img        = mean(f1_img, na.rm = TRUE),
      .groups = "drop"
    )

  list(
    inst_met = inst_met,
    per_image = per_image,
    inst_stats = inst_stats
  )
}

build_inst_seg_analysis <- function(
    filepaths,
    img_types = NULL,
    instance_types = c("cc", "recop", "fps"),
    file_col = "file",
    threshold_keep = 0.5,
    average_cell_area = NULL
) {
  base <- make_inst_stats(
    filepaths = filepaths,
    img_types = img_types,
    instance_types = instance_types,
    file_col = file_col,
    threshold_keep = threshold_keep
  )

  best_runs <- base$inst_stats |>
    dplyr::group_by(img_type, inst_type) |>
    dplyr::slice_max(order_by = f1_per_img, n = 1, with_ties = FALSE) |>
    dplyr::ungroup() |>
    dplyr::select(
      img_type, inst_type, threshold, rgb_to_grey, aug_type,
      thr_relative, minsize_frac_area, min_distance_frac_radius
    )

  per_img_best <- base$per_image |>
    dplyr::inner_join(
      best_runs,
      by = c(
        "img_type", "inst_type", "threshold", "rgb_to_grey", "aug_type",
        "thr_relative", "minsize_frac_area", "min_distance_frac_radius"
      )
    ) |>
    dplyr::select(img_type, inst_type, file, f1_img)

  per_wide <- per_img_best |>
    tidyr::pivot_wider(names_from = inst_type, values_from = f1_img) |>
    dplyr::filter(!is.na(cc) & !is.na(recop) & !is.na(fps))

  paired_tests <- per_wide |>
    dplyr::group_by(img_type) |>
    dplyr::summarise(
      n = dplyr::n(),
      p_cc_vs_recop  = wilcox.test(cc, recop, paired = TRUE, exact = FALSE)$p.value,
      p_cc_vs_fps    = wilcox.test(cc, fps, paired = TRUE, exact = FALSE)$p.value,
      p_recop_vs_fps = wilcox.test(recop, fps, paired = TRUE, exact = FALSE)$p.value,
      .groups = "drop"
    )

  paired_tests_long <- paired_tests |>
    tidyr::pivot_longer(dplyr::starts_with("p_"), names_to = "comparison", values_to = "p") |>
    dplyr::group_by(img_type) |>
    dplyr::mutate(p_adj = p.adjust(p, method = "BH")) |>
    dplyr::ungroup()

  p_to_stars <- function(p) {
    dplyr::case_when(
      is.na(p) ~ "ns",
      p <= 0.001 ~ "***",
      p <= 0.01  ~ "**",
      p <= 0.05  ~ "*",
      TRUE ~ "ns"
    )
  }

  sum_df <- per_img_best |>
    dplyr::group_by(img_type, inst_type) |>
    dplyr::summarise(
      n = sum(!is.na(f1_img)),
      mean_f1_img = mean(f1_img, na.rm = TRUE),
      se_f1 = dplyr::if_else(
        n > 1,
        tidyr::replace_na(sd(f1_img, na.rm = TRUE), 0) / sqrt(n),
        0
      ),
      .groups = "drop"
    )

  if (!is.null(average_cell_area)) {
    sum_df <- sum_df |>
      dplyr::left_join(average_cell_area, by = "img_type")
  }

  y_base <- sum_df |>
    dplyr::group_by(img_type) |>
    dplyr::summarise(ymax = max(mean_f1_img + se_f1, na.rm = TRUE), .groups = "drop")

  p_annot <- paired_tests_long |>
    dplyr::mutate(
      group1 = dplyr::case_when(
        comparison == "p_cc_vs_recop"  ~ "cc",
        comparison == "p_cc_vs_fps"    ~ "cc",
        comparison == "p_recop_vs_fps" ~ "recop"
      ),
      group2 = dplyr::case_when(
        comparison == "p_cc_vs_recop"  ~ "recop",
        comparison == "p_cc_vs_fps"    ~ "fps",
        comparison == "p_recop_vs_fps" ~ "fps"
      ),
      label = p_to_stars(p_adj)
    ) |>
    dplyr::left_join(y_base, by = "img_type") |>
    dplyr::group_by(img_type) |>
    dplyr::mutate(y.position = (ymax + dplyr::row_number() * 0.05) + 0.1) |>
    dplyr::ungroup()

  list(
    inputs = list(
      filepaths = filepaths,
      img_types = img_types,
      instance_types = instance_types,
      file_col = file_col,
      threshold_keep = threshold_keep
    ),
    inst_met = base$inst_met,
    per_image = base$per_image,
    inst_stats = base$inst_stats,
    best_runs = best_runs,
    per_img_best = per_img_best,
    per_wide = per_wide,
    paired_tests = paired_tests,
    paired_tests_long = paired_tests_long,
    p_annot = p_annot,
    sum_df = sum_df
  )


}

average_cell_area <- own_dbs_cell_simplemetrics_df |>
  group_by(img_type) |>
  summarise(mean_cell_size = round(mean(area, na.rm = TRUE)), .groups = "drop")

img_types <- c("keyence", "chem_screen", "uw")

base_p <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/instance_seg_comp"

paths <- c(
  file.path(base_p, "keyence_comp_inst_seg_AI_Manuscript_Images_040326.csv"),
  file.path(base_p, "chem_screen_comp_inst_seg_AI_Manuscript_Images_040226.csv"),
  file.path(base_p, "uw_comp_inst_seg_AI_Manuscript_Images_040226.csv")
)

upd_paths <- c(
  file.path(base_p, "keyence_comp_inst_seg_AI_Manuscript_Images_051926.csv"),
  file.path(base_p, "chem_screen_comp_inst_seg_AI_Manuscript_Images_051926.csv"),
  file.path(base_p, "uw_comp_inst_seg_AI_Manuscript_Images_051926.csv")
)


inst_comparision_obj <- build_inst_seg_analysis(
  filepaths = paths,
  img_types = img_types,
  threshold_keep = 0.5,
  average_cell_area = average_cell_area
)
save(inst_comparision_obj, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/inst_comparision_obj.rda")

inst_comparision_obj_upd_uw_loading <- build_inst_seg_analysis(
  filepaths = upd_paths,
  img_types = img_types,
  threshold_keep = 0.5,
  average_cell_area = average_cell_area
)
save(inst_comparision_obj_upd_uw_loading, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/inst_comparision_obj_upd_uw_loading.rda")


