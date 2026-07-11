library(dplyr)
library(tidyr)
library(purrr)
library(stringr)

make_batch_string <- function(x) {
  x |>
    unique() |>
    sort() |>
    paste(collapse = ",")
}

safe_pmax <- function(...) {
  out <- do.call(pmax, c(list(...), na.rm = TRUE))
  out[is.infinite(out)] <- NA_real_
  out
}

safe_pmin <- function(...) {
  out <- do.call(pmin, c(list(...), na.rm = TRUE))
  out[is.infinite(out)] <- NA_real_
  out
}

safe_max <- function(x) {
  x <- as.numeric(x)
  if (all(is.na(x))) return(NA_real_)
  max(x, na.rm = TRUE)
}

safe_mean <- function(x) {
  x <- as.numeric(x)
  if (all(is.na(x))) return(NA_real_)
  mean(x, na.rm = TRUE)
}

norm_strategy <- function(x) {
  x |>
    as.character() |>
    str_to_lower() |>
    str_replace_all("_", "-")
}

first_present <- function(df_names, candidates) {
  hit <- candidates[candidates %in% df_names]
  if (length(hit) == 0) NA_character_ else hit[[1]]
}

estimate_max_batch <- function(mem_b1, mem_b2, limit_gb, max_cap = 256) {
  mem_b1 <- as.numeric(mem_b1)
  mem_b2 <- as.numeric(mem_b2)
  limit_gb <- as.numeric(limit_gb)
  max_cap <- as.integer(max_cap)

  if (is.na(mem_b1) || is.na(mem_b2) || is.na(limit_gb)) {
    return(max_cap)
  }

  if (mem_b1 >= limit_gb) {
    return(1L)
  }

  delta <- mem_b2 - mem_b1

  # If batch 2 did not increase measured memory, extrapolation is not useful.
  # Fall back to the cap.
  if (is.na(delta) || delta <= 0) {
    return(max_cap)
  }

  est <- floor(1 + (limit_gb - mem_b1) / delta)
  est <- max(2L, est)
  est <- min(est, max_cap)

  as.integer(est)
}

make_targeted_batch_sweep <- function(expected_max,
                                      n_inputs = NA_integer_,
                                      max_cap = 256,
                                      include_above = TRUE,
                                      cap_by_n_inputs = TRUE) {
  expected_max <- as.integer(expected_max)
  n_inputs <- as.integer(n_inputs)
  max_cap <- as.integer(max_cap)

  if (is.na(n_inputs) || n_inputs < 1) {
    n_inputs <- max_cap
  }

  useful_cap <- if (cap_by_n_inputs) {
    min(n_inputs, max_cap)
  } else {
    max_cap
  }

  if (is.na(expected_max) || expected_max < 1) {
    expected_max <- useful_cap
  }

  powers <- c(1, 2, 4, 8, 16, 32, 64, 128, 256)
  powers <- powers[powers <= useful_cap]

  local_offsets <- c(-32, -16, -8, -4, -2, -1, 0)

  if (include_above) {
    local_offsets <- c(local_offsets, 1, 2, 4, 8, 16, 32)
  }

  local <- expected_max + local_offsets
  local <- local[local >= 1 & local <= useful_cap]

  near_input_cap <- useful_cap + c(-4, -2, -1, 0)
  near_input_cap <- near_input_cap[near_input_cap >= 1 & near_input_cap <= useful_cap]

  vals <- c(powers, local, near_input_cap)

  make_batch_string(vals)
}

compute_batch_candidates_specific <- function(df,
                                              gpu_total_gb = 48,
                                              cpu_total_gb = 120,
                                              safety_frac = 0.90,
                                              default_max_cap = 256,
                                              own_method_max_cap = 256,
                                              by_stage = TRUE,
                                              cap_by_n_inputs = TRUE) {

  required_cols <- c(
    "strategy",
    "dataset_name",
    "input_scope",
    "n_inputs",
    "batch_size",
    "peak_cpu_ram_gb",
    "peak_gpu_allocated_gb",
    "peak_gpu_reserved_gb",
    "nvidia_smi_gpu_vram_peak_gb"
  )

  missing_cols <- setdiff(required_cols, names(df))

  if (length(missing_cols) > 0) {
    stop(
      "Missing required columns: ",
      paste(missing_cols, collapse = ", ")
    )
  }

  throughput_col <- first_present(
    names(df),
    c("throughput_full_img_equiv_per_s", "throughput_inputs_per_s")
  )

  ms_col <- first_present(
    names(df),
    c("ms_per_full_img_equiv", "ms_per_input")
  )

  gpu_safe_gb <- gpu_total_gb * safety_frac
  cpu_safe_gb <- cpu_total_gb * safety_frac

  id_cols <- c("strategy", "dataset_name", "input_scope")

  if (by_stage && "stage" %in% names(df)) {
    id_cols <- c(id_cols, "stage")
  }

  df2 <- df |>
    mutate(
      strategy = norm_strategy(strategy),
      batch_size = as.integer(batch_size),
      n_inputs = as.integer(n_inputs),

      throughput_metric = if (!is.na(throughput_col)) {
        as.numeric(.data[[throughput_col]])
      } else {
        NA_real_
      },

      ms_metric = if (!is.na(ms_col)) {
        as.numeric(.data[[ms_col]])
      } else {
        NA_real_
      },

      gpu_mem_for_est = case_when(
        strategy == "stardist" ~ as.numeric(peak_gpu_allocated_gb),
        TRUE ~ safe_pmax(
          as.numeric(peak_gpu_allocated_gb),
          as.numeric(peak_gpu_reserved_gb),
          as.numeric(nvidia_smi_gpu_vram_peak_gb)
        )
      ),

      strategy_max_cap = case_when(
        strategy == "microsam" ~ 16L,
        strategy == "stardist" ~ 64L,
        strategy == "cellpose-sam" ~ 128L,
        strategy == "own-method" ~ as.integer(own_method_max_cap),
        TRUE ~ as.integer(default_max_cap)
      )
    ) |>
    filter(batch_size %in% c(1, 2)) |>
    group_by(
      across(all_of(id_cols)),
      n_inputs,
      strategy_max_cap,
      batch_size
    ) |>
    summarise(
      throughput_metric = safe_mean(throughput_metric),
      ms_metric = safe_mean(ms_metric),
      peak_cpu_ram_gb = safe_max(peak_cpu_ram_gb),
      gpu_mem_for_est = safe_max(gpu_mem_for_est),
      .groups = "drop"
    ) |>
    pivot_wider(
      names_from = batch_size,
      values_from = c(
        throughput_metric,
        ms_metric,
        peak_cpu_ram_gb,
        gpu_mem_for_est
      ),
      names_glue = "{.value}_b{batch_size}"
    )

  # Make sure columns exist even if only batch size 1 or 2 was present.
  needed_wide_cols <- c(
    "throughput_metric_b1", "throughput_metric_b2",
    "ms_metric_b1", "ms_metric_b2",
    "peak_cpu_ram_gb_b1", "peak_cpu_ram_gb_b2",
    "gpu_mem_for_est_b1", "gpu_mem_for_est_b2"
  )

  for (nm in needed_wide_cols) {
    if (!nm %in% names(df2)) {
      df2[[nm]] <- NA_real_
    }
  }

  df2 <- df2 |>
    mutate(
      speedup_b2_over_b1 =
        throughput_metric_b2 / throughput_metric_b1,

      cpu_delta_b2_minus_b1 =
        peak_cpu_ram_gb_b2 - peak_cpu_ram_gb_b1,

      gpu_delta_b2_minus_b1 =
        gpu_mem_for_est_b2 - gpu_mem_for_est_b1,

      max_batch_cpu_est = pmap_int(
        list(peak_cpu_ram_gb_b1, peak_cpu_ram_gb_b2, strategy_max_cap),
        ~ estimate_max_batch(
          mem_b1 = ..1,
          mem_b2 = ..2,
          limit_gb = cpu_safe_gb,
          max_cap = ..3
        )
      ),

      max_batch_gpu_est = pmap_int(
        list(gpu_mem_for_est_b1, gpu_mem_for_est_b2, strategy_max_cap),
        ~ estimate_max_batch(
          mem_b1 = ..1,
          mem_b2 = ..2,
          limit_gb = gpu_safe_gb,
          max_cap = ..3
        )
      )
    )

  if (cap_by_n_inputs) {
    df2 <- df2 |>
      mutate(
        expected_max_batch = safe_pmin(
          max_batch_cpu_est,
          max_batch_gpu_est,
          strategy_max_cap,
          n_inputs
        )
      )
  } else {
    df2 <- df2 |>
      mutate(
        expected_max_batch = safe_pmin(
          max_batch_cpu_est,
          max_batch_gpu_est,
          strategy_max_cap
        )
      )
  }

  df2 |>
    mutate(
      batch_sizes_to_try = pmap_chr(
        list(expected_max_batch, n_inputs, strategy_max_cap),
        ~ make_targeted_batch_sweep(
          expected_max = ..1,
          n_inputs = ..2,
          max_cap = ..3,
          include_above = TRUE,
          cap_by_n_inputs = cap_by_n_inputs
        )
      )
    ) |>
    arrange(across(all_of(id_cols)))
}

batch_plan <- compute_batch_candidates_specific(
  generalist_latency_df,
  gpu_total_gb = 48,
  cpu_total_gb = 120,
  safety_frac = 0.90,
  default_max_cap = 256
)

cp_throughput_batch_plan <- compute_batch_candidates_specific(
  cp_throughput_latency_df_fixed,
  gpu_total_gb = 48,
  cpu_total_gb = 120,
  safety_frac = 0.90,
  default_max_cap = 256
)


batch_plan |>
  select(
    strategy,
    dataset_name,
    input_scope,
    n_inputs,
    speedup_b2_over_b1,
    cpu_delta_b2_minus_b1,
    gpu_delta_b2_minus_b1,
    max_batch_cpu_est,
    max_batch_gpu_est,
    expected_max_batch,
    batch_sizes_to_try
  ) |>
  print(n = Inf)

batch_plan_join <- batch_plan |>
  transmute(
    STRATEGY = norm_strategy(strategy),
    DATASET_NAME = as.character(dataset_name),
    INPUT_SCOPE = as.character(input_scope),
    BATCH_SIZES = batch_sizes_to_try
  ) |>
  distinct(STRATEGY, DATASET_NAME, INPUT_SCOPE, .keep_all = TRUE)

launcher_df <- launcher_csv |>
  mutate(
    STRATEGY = norm_strategy(STRATEGY),
    DATASET_NAME = as.character(DATASET_NAME),
    INPUT_SCOPE = as.character(INPUT_SCOPE)
  ) |>
  select(-any_of("BATCH_SIZES")) |>
  left_join(
    batch_plan_join,
    by = c("STRATEGY", "DATASET_NAME", "INPUT_SCOPE")
  ) |>
  select(
    STRATEGY,
    CONDA_ENV,
    RUN_JSON,
    INPUT_DIR,
    DATASET_NAME,
    INPUT_SCOPE,
    BATCH_SIZES
  )

missing_bs <- launcher_df |>
  filter(is.na(BATCH_SIZES))


out_csv <- path.expand(
  "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp/generalist_one_img_lat.csv"
)
do_now_csv <- path.expand(
  "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp/gen_do_now_one_img_lat.csv"
)

write_csv(launcher_df, out_csv)

message("Wrote launcher CSV to: ", out_csv)

single_lat_completed <- generalist_single_image_latency_df |>
  distinct(
    STRATEGY = strategy,
    DATASET_NAME = dataset_name,
    INPUT_SCOPE = input_scope
  )

single_lat_do_now <-  launcher_df |>
  anti_join(
    single_lat_completed,
    by = c("STRATEGY", "DATASET_NAME", "INPUT_SCOPE")
    )

readr::write_csv(single_lat_do_now, do_now_csv, na = "")


cp_throughput_launcher_df <- launcher_csv |>
  mutate(
    STRATEGY = norm_strategy(STRATEGY),
    DATASET_NAME = as.character(DATASET_NAME),
    INPUT_SCOPE = as.character(INPUT_SCOPE)
  ) |>
  select(-any_of("BATCH_SIZES")) |>
  inner_join(
    cp_throughput_batch_plan |>
      transmute(
        STRATEGY = norm_strategy(strategy),
        DATASET_NAME = as.character(dataset_name),
        INPUT_SCOPE = as.character(input_scope),
        BATCH_SIZES = batch_sizes_to_try
      ) |>
      distinct(STRATEGY, DATASET_NAME, INPUT_SCOPE, .keep_all = TRUE),
    by = c("STRATEGY", "DATASET_NAME", "INPUT_SCOPE")
  )

cp_out_csv <- path.expand(
  "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp/cp_throughput_batch_plan.csv"
)

readr::write_csv(cp_throughput_launcher_df, cp_out_csv, na = "")
