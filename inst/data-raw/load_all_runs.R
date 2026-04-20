`%||%` <- function(x, y) {
  if (is.null(x) || length(x) == 0) y else x
}

is_missing_path <- function(x) {
  is.null(x) || length(x) == 0 || is.na(x) || !nzchar(x)
}

safe_path_exists <- function(x) {
  !is_missing_path(x) && file.exists(x)
}

get_rescale_info <- function(final_hw = NULL, scale_factor = NULL, goal_diameter = NULL) {
  if (!is.null(final_hw) && !is.na(final_hw)) {
    return(list(rescale_method = "final_hw", rescale_value = as.numeric(final_hw)))
  }
  if (!is.null(scale_factor) && !is.na(scale_factor)) {
    return(list(rescale_method = "scale_factor", rescale_value = as.numeric(scale_factor)))
  }
  if (!is.null(goal_diameter) && !is.na(goal_diameter)) {
    return(list(rescale_method = "goal_diameter", rescale_value = as.numeric(goal_diameter)))
  }
  list(rescale_method = NA_character_, rescale_value = NA_real_)
}

read_run_config_row <- function(run_config_json) {
  if (!safe_path_exists(run_config_json)) {
    return(
      tibble::tibble(
        rgb_to_grey = NA_character_,
        final_hw = NA_real_,
        scale_factor = NA_real_,
        goal_diameter = NA_real_,
        f_one_nonimprove = NA_real_,
        max_epochs = NA_real_,
        epoch_interval = NA_real_,
        rescale_method = NA_character_,
        rescale_value = NA_real_
      )
    )
  }

  cfg <- jsonlite::fromJSON(run_config_json, simplifyVector = TRUE)

  out <- tibble::tibble(
    rgb_to_grey      = cfg$rgb_to_grey %||% NA_character_,
    final_hw         = cfg$final_hw %||% NA_real_,
    scale_factor     = cfg$scale_factor %||% NA_real_,
    goal_diameter    = cfg$goal_diameter %||% NA_real_,
    f_one_nonimprove = cfg$f_one_nonimprove %||% NA_real_,
    max_epochs       = cfg$max_epochs %||% NA_real_,
    epoch_interval   = cfg$epoch_interval %||% NA_real_
  )

  rs <- get_rescale_info(
    final_hw = out$final_hw,
    scale_factor = out$scale_factor,
    goal_diameter = out$goal_diameter
  )

  out %>%
    dplyr::mutate(
      rescale_method = rs$rescale_method,
      rescale_value = rs$rescale_value
    )
}

read_metrics_one <- function(
    inst_df_csv,
    run_config_json,
    method,
    dataset,
    filter_fps = FALSE,
    thresh_val = NULL,
    variant = NULL,
    extra_cols = list()
) {
  inst_df <- readr::read_csv(inst_df_csv, show_col_types = FALSE)
  cfg_df  <- read_run_config_row(run_config_json)

  if (filter_fps && "inst_seg_type" %in% names(inst_df)) {
    inst_df <- inst_df %>%
      dplyr::filter(inst_seg_type == "fps")
  }

  if (!is.null(thresh_val) && "threshold" %in% names(inst_df)) {
    inst_df <- inst_df %>%
      dplyr::mutate(threshold = as.numeric(threshold)) %>%
      dplyr::filter(abs(threshold - thresh_val) < 1e-8)
  }

  out <- inst_df %>%
    dplyr::mutate(
      method = method,
      dataset = dataset,
      inst_df_csv = inst_df_csv,
      run_config_json = run_config_json
    ) %>%
    dplyr::bind_cols(cfg_df[rep(1, nrow(.)), ]) %>%
    dplyr::mutate(
      ap = dplyr::if_else(tp + fp > 0, tp / (tp + fp), 0),
      recall = dplyr::if_else(tp + fn > 0, tp / (tp + fn), 0),
      f1 = dplyr::if_else(ap + recall > 0, 2 * ap * recall / (ap + recall), 0)
    )

  if (!is.null(variant)) {
    variant <- ifelse(variant == "original", "full_img", variant)
    out$variant <- variant
  }

  if (length(extra_cols) > 0) {
    for (nm in names(extra_cols)) {
      out[[nm]] <- extra_cols[[nm]]
    }
  }

  out
}

get_stitched_dir <- function(path) {
  path <- normalizePath(path, winslash = "/", mustWork = FALSE)

  default_dir <- file.path(dirname(path), "stitched")

  if (dir.exists(default_dir)) {
    return(default_dir)
  }

  if (grepl("cellpose_sam", path, fixed = TRUE)) {
    run_dir <- dirname(path)
    run_name <- basename(run_dir)
    model_dir <- dirname(run_dir)

    alt_dir <- file.path(model_dir, "stitched", run_name, "stitched")

    if (dir.exists(alt_dir)) {
      return(alt_dir)
    }
  }

  NA_character_
}

get_overlap_info <- function(file, root_name) {
  file <- normalizePath(file, winslash = "/", mustWork = FALSE)

  # default: dirname(file)/stitched
  default_dir <- file.path(dirname(file), "stitched")

  if (dir.exists(default_dir)) {
    overlap_path <- file.path(default_dir, paste0(root_name, "_overlap.png"))
    return(list(
      overlap_path = overlap_path,
      overlap_exists = file.exists(overlap_path)
    ))
  }

  # special fallback for cellpose_sam
  if (grepl("cellpose_sam", file, fixed = TRUE)) {
    run_dir <- dirname(file)
    run_name <- basename(run_dir)
    model_dir <- dirname(run_dir)

    alt_dir <- file.path(model_dir, "validation", run_name, "stitched")

    if (dir.exists(alt_dir)) {
      overlap_path <- file.path(alt_dir, paste0(root_name, "_overlap.png"))
      return(list(
        overlap_path = overlap_path,
        overlap_exists = file.exists(overlap_path)
      ))
    }
  }

  list(
    overlap_path = NA_character_,
    overlap_exists = FALSE
  )
}

build_metrics_df <- function(specs, thresh_val = NULL) {
  specs <- tibble::as_tibble(specs)

  needed <- c("inst_df_csv", "method", "dataset")
  missing_cols <- setdiff(needed, names(specs))
  if (length(missing_cols) > 0) {
    stop("Missing required columns in specs: ", paste(missing_cols, collapse = ", "))
  }

  if (!"filter_fps" %in% names(specs)) {
    specs$filter_fps <- FALSE
  }

  has_variant <- "variant" %in% names(specs)

  reserved_cols <- c(
    "inst_df_csv", "run_config_json", "method", "dataset", "filter_fps", "variant"
  )
  extra_col_names <- setdiff(names(specs), reserved_cols)

  purrr::map_dfr(seq_len(nrow(specs)), function(i) {
    extra_cols <- specs[i, extra_col_names, drop = FALSE] %>% as.list()

    read_metrics_one(
      inst_df_csv     = specs$inst_df_csv[i],
      run_config_json = specs$run_config_json[i],
      method          = specs$method[i],
      dataset         = specs$dataset[i],
      filter_fps      = specs$filter_fps[i],
      thresh_val      = thresh_val,
      variant         = if (has_variant) specs$variant[i] else NULL,
      extra_cols      = extra_cols
    )
  }) |>
  mutate(
    file = if_else(is.na(file), paste0(root_name, ".png"), file),
    root_name = coalesce(
      root_name,
      sub("\\.(tif|tiff|png)$", "", basename(file), ignore.case = TRUE)
    )
    )|>
    dplyr::rowwise() |>
    dplyr::mutate(
      overlap_info = list(get_overlap_info(file = inst_df_csv, root_name = root_name)),
      overlap_path = overlap_info$overlap_path,
      overlap_exists = overlap_info$overlap_exists
    ) |>
    dplyr::ungroup() |>
    dplyr::select(-overlap_info)
}

empty_runtime_epoch_row <- function() {
  tibble(
    epoch = NA_real_,
    epoch_span = NA_real_,
    epoch_seconds = NA_real_,
    epoch_seconds_per_logical_epoch = NA_real_,
    mean_step_seconds = NA_real_,
    max_step_seconds = NA_real_,
    samples_seen = NA_real_,
    throughput_samples_per_sec = NA_real_,
    cpu_ram_peak_gb = NA_real_,
    gpu_vram_peak_gb = NA_real_
  )
}

read_train_sum_row <- function(train_sum_json) {
  if (!safe_path_exists(train_sum_json)) {
    return(
      tibble::tibble(
        run_name = NA_character_,
        host = NA_character_,
        gpu_type = NA_character_,
        batch_size = NA_real_,
        patch_size = NA_character_,
        upscale_factor = NA_real_,
        trainable_parameters = NA_real_,
        total_wall_clock_seconds = NA_real_,
        epochs_ran = NA_real_,
        epoch_of_best = NA_real_,
        steps_to_best = NA_real_,
        seconds_to_best = NA_real_,
        peak_cpu_ram_gb = NA_real_,
        peak_gpu_vram_gb = NA_real_,
        preprocess_seconds = NA_real_,
        disk_burden_gb = NA_real_,
        stop_reason = NA_character_
      )
    )
  }

  sm <- jsonlite::fromJSON(train_sum_json, simplifyVector = TRUE)

  tibble::tibble(
    run_name                 = sm$run_name %||% NA_character_,
    host                     = sm$host %||% NA_character_,
    gpu_type                 = sm$gpu_type %||% NA_character_,
    batch_size               = sm$batch_size %||% NA_real_,
    patch_size               = if (is.null(sm$patch_size)) NA_character_ else as.character(sm$patch_size),
    upscale_factor           = sm$upscale_factor %||% NA_real_,
    trainable_parameters     = sm$trainable_parameters %||% NA_real_,
    total_wall_clock_seconds = sm$total_wall_clock_seconds %||% NA_real_,
    epochs_ran               = sm$epochs_ran %||% NA_real_,
    epoch_of_best            = sm$epoch_of_best %||% NA_real_,
    steps_to_best            = sm$steps_to_best %||% NA_real_,
    seconds_to_best          = sm$seconds_to_best %||% NA_real_,
    peak_cpu_ram_gb          = sm$peak_cpu_ram_gb %||% NA_real_,
    peak_gpu_vram_gb         = sm$peak_gpu_vram_gb %||% NA_real_,
    preprocess_seconds       = sm$preprocess_seconds %||% NA_real_,
    disk_burden_gb           = sm$disk_burden_gb %||% NA_real_,
    stop_reason              = sm$stop_reason %||% NA_character_
  )
}

read_runtime_one <- function(
    train_epoch_csv = NA_character_,
    train_sum_json = NA_character_,
    run_config_json = NA_character_,
    method,
    dataset,
    row_id = NA_integer_,
    variant = NULL
) {
  cfg_df <- read_run_config_row(run_config_json)
  sum_df <- read_train_sum_row(train_sum_json)

  has_epoch <- safe_path_exists(train_epoch_csv)
  has_sum <- safe_path_exists(train_sum_json)

  if (!has_epoch || !has_sum) {
    message(
      sprintf(
        "[runtime missing] row=%s method=%s dataset=%s train_epoch_csv=%s train_sum_json=%s",
        row_id,
        method,
        dataset,
        ifelse(is_missing_path(train_epoch_csv), "NA/blank", train_epoch_csv),
        ifelse(is_missing_path(train_sum_json), "NA/blank", train_sum_json)
      )
    )

    epoch_df <- empty_runtime_epoch_row()
  } else {
    epoch_df <- readr::read_csv(train_epoch_csv, show_col_types = FALSE)
  }

  epoch_df %>%
    dplyr::mutate(
      method = method,
      dataset = dataset,
      variant = variant,
      train_epoch_csv = ifelse(is_missing_path(train_epoch_csv), NA_character_, train_epoch_csv),
      train_sum_json = ifelse(is_missing_path(train_sum_json), NA_character_, train_sum_json),
      run_config_json = ifelse(is_missing_path(run_config_json), NA_character_, run_config_json)
    ) %>%
    dplyr::bind_cols(sum_df[rep(1, nrow(.)), ]) %>%
    dplyr::bind_cols(cfg_df[rep(1, nrow(.)), ])
}

build_runtime_df <- function(specs) {
  specs <- tibble::as_tibble(specs) %>%
    dplyr::mutate(.row_id = dplyr::row_number())

  if (!"train_epoch_csv" %in% names(specs)) {
    specs$train_epoch_csv <- NA_character_
  }
  if (!"train_sum_json" %in% names(specs)) {
    specs$train_sum_json <- NA_character_
  }
  if (!"run_config_json" %in% names(specs)) {
    specs$run_config_json <- NA_character_
  }
  if (!"variant" %in% names(specs)) {
    specs$variant <- NA_character_
  }

  reserved_cols <- c(
    "train_epoch_csv", "train_sum_json", "run_config_json",
    "method", "dataset", "variant", ".row_id"
  )
  extra_col_names <- setdiff(names(specs), reserved_cols)

  purrr::map_dfr(seq_len(nrow(specs)), function(i) {
    out <- read_runtime_one(
      train_epoch_csv = specs$train_epoch_csv[i],
      train_sum_json  = specs$train_sum_json[i],
      run_config_json = specs$run_config_json[i],
      method          = specs$method[i],
      dataset         = specs$dataset[i],
      row_id          = specs$.row_id[i],
      variant         = specs$variant[i]
    )

    if (length(extra_col_names) > 0) {
      for (nm in extra_col_names) {
        out[[nm]] <- specs[[nm]][i]
      }
    }

    out
  })
}
