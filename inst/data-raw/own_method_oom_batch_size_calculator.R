own_method_batch_plan <- compute_batch_candidates_specific(
  own_method_df,
  gpu_total_gb = 48,
  cpu_total_gb = 120,
  safety_frac = 0.90,
  default_max_cap = 256
)

combine_batch_strings <- function(x) {
  x |>
    stringr::str_split(",") |>
    unlist() |>
    as.integer() |>
    unique() |>
    sort() |>
    paste(collapse = ",")
}

make_own_method_batch_csv <- function(own_method_batch_plan,
                                      out_csv = "own_method_batch_sizes.csv") {

  batch_csv <- own_method_batch_plan |>
    mutate(
      dataset_name = as.character(dataset_name),
      input_scope = as.character(input_scope),
      batch_sizes_to_try = as.character(batch_sizes_to_try)
    ) |>
    filter(input_scope %in% c("cht", "hspc")) |>
    group_by(dataset_name, input_scope) |>
    summarise(
      batch_sizes_to_try = combine_batch_strings(batch_sizes_to_try),
      .groups = "drop"
    ) |>
    group_by(dataset_name) |>
    mutate(
      STAGES = paste(sort(unique(input_scope)), collapse = ",")
    ) |>
    ungroup() |>
    pivot_wider(
      names_from = input_scope,
      values_from = batch_sizes_to_try,
      names_prefix = "scope_"
    ) |>
    transmute(
      DATASETS = dataset_name,
      STAGES = STAGES,
      CHT_BATCH_SIZES = coalesce(scope_cht, ""),
      HSPC_BATCH_SIZES = coalesce(scope_hspc, "")
    ) |>
    arrange(
      match(DATASETS, c("chem_screen", "keyence", "combined")),
      DATASETS
    )

  readr::write_csv(batch_csv, out_csv, na = "")

  batch_csv
}

own_batch_csv <- make_own_method_batch_csv(
  own_method_batch_plan,
  out_csv = "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/own_lab_sweep/own_method_unet_bs.csv"
)
