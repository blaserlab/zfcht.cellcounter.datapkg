extract_scalar_fields <- function(payload) {
  if (!is.list(payload)) {
    return(list())
  }

  scalar_values <- payload[vapply(payload, function(x) {
    is.atomic(x) && length(x) == 1
  }, logical(1))]

  scalar_values
}

parse_metric_csv_value <- function(metric_csv_value) {
  if (is.null(metric_csv_value) || length(metric_csv_value) == 0) {
    return(NULL)
  }

  text <- trimws(as.character(metric_csv_value[[1]]))
  if (!nzchar(text)) {
    return(NULL)
  }

  if (grepl("^\\[.*\\]$", text)) {
    inner <- substring(text, 2, nchar(text) - 1)
    parts <- strsplit(inner, ",")[[1]]
    parts <- trimws(gsub("^['\"]|['\"]$", "", parts))
    parts <- parts[nzchar(parts)]
    if (length(parts) == 0) {
      return(NULL)
    }
    text <- parts[[1]]
  }

  text
}

safe_read_csv <- function(csv_path) {
  tryCatch(
    utils::read.csv(csv_path, stringsAsFactors = FALSE),
    error = function(e) data.frame()
  )
}

combine_hspc_output_tables <- function(output_dir, spec_dir = NULL) {
  base_dir <- normalizePath(path.expand(output_dir), winslash = "/", mustWork = TRUE)
  if (!is.null(spec_dir) && nzchar(spec_dir)) {
    base_dir <- normalizePath(file.path(base_dir, spec_dir), winslash = "/", mustWork = TRUE)
  }

  best_json_paths <- list.files(
    path = base_dir,
    pattern = "^best_.*\\.json$",
    recursive = TRUE,
    full.names = TRUE
  )

  if (length(best_json_paths) == 0) {
    stop(sprintf("No best_*.json files found under: %s", base_dir))
  }

  runtime_rows <- list()
  metrics_rows <- list()
  validation_rows <- list()

  for (best_json_path in sort(best_json_paths)) {
    best_meta <- jsonlite::fromJSON(best_json_path, simplifyVector = FALSE)
    shared_best <- extract_scalar_fields(best_meta)
    shared_best$best_json_path <- best_json_path

    run_root <- dirname(best_json_path)
    run_name <- ""
    if (!is.null(best_meta$run_name)) {
      run_name <- trimws(as.character(best_meta$run_name))
    }

    epoch_csv <- NULL
    train_summary_json <- NULL
    epoch_csvs <- list.files(
        path = run_root,
        pattern = "_epoch_metrics\\.csv$",
        full.names = TRUE
    )
    print(epoch_csvs)
    summary_jsons <- list.files(
        path = run_root,
        pattern = "_training_summary\\.json$",
        full.names = TRUE
    )

    epoch_csv <- if (length(epoch_csvs) > 0) epoch_csvs[[1]] else NULL
    train_summary_json <- if (length(summary_jsons) > 0) summary_jsons[[1]] else NULL

    summary_fields <- list()
    if (!is.null(train_summary_json) && file.exists(train_summary_json)) {
      summary_meta <- jsonlite::fromJSON(train_summary_json, simplifyVector = FALSE)
      summary_fields <- extract_scalar_fields(summary_meta)
      summary_fields$training_summary_json_path <- train_summary_json
    }

    if (!is.null(epoch_csv) && file.exists(epoch_csv)) {
      epoch_df <- safe_read_csv(epoch_csv)
      if (nrow(epoch_df) > 0) {
        epoch_df$epoch_metrics_csv_path <- epoch_csv
        for (nm in names(summary_fields)) {
          epoch_df[[nm]] <- summary_fields[[nm]]
        }
        for (nm in names(shared_best)) {
          epoch_df[[nm]] <- shared_best[[nm]]
        }
        runtime_rows[[length(runtime_rows) + 1]] <- epoch_df
      }
    }

    metric_csv <- parse_metric_csv_value(best_meta$metric_csv)
    if (!is.null(metric_csv)) {
      metric_csv_path <- metric_csv
      if (!startsWith(metric_csv_path, "/")) {
        metric_csv_path <- normalizePath(file.path(run_root, metric_csv_path), winslash = "/", mustWork = FALSE)
      }
      if (file.exists(metric_csv_path)) {
        metric_df <- safe_read_csv(metric_csv_path)
        if (nrow(metric_df) > 0) {
          metric_df$metrics_csv_path <- metric_csv_path
          for (nm in names(shared_best)) {
            metric_df[[nm]] <- shared_best[[nm]]
          }
          metrics_rows[[length(metrics_rows) + 1]] <- metric_df
        }
      }
    }

    validation_dir <- file.path(run_root, "validation")
    if (dir.exists(validation_dir)) {
      validation_csvs <- list.files(
        path = validation_dir,
        pattern = "\\.csv$",
        recursive = TRUE,
        full.names = TRUE
      )
      validation_csvs <- validation_csvs[grepl("crop_and_rotated", validation_csvs, fixed = TRUE)]

      for (csv_path in sort(validation_csvs)) {
        validation_df <- safe_read_csv(csv_path)
        if (nrow(validation_df) == 0) {
          next
        }
        validation_df$validation_csv_path <- csv_path
        for (nm in names(shared_best)) {
          validation_df[[nm]] <- shared_best[[nm]]
        }
        validation_rows[[length(validation_rows) + 1]] <- validation_df
      }
    }
  }

  out <- list(saved_paths = list())

  if (length(runtime_rows) > 0) {
    runtime_df <- do.call(rbind, runtime_rows)
    runtime_out <- file.path(base_dir, "combined_epoch_runtime_metrics.csv")
    utils::write.csv(runtime_df, runtime_out, row.names = FALSE)
    out$runtime_df <- runtime_df
    out$saved_paths$runtime_df <- runtime_out
  }

  if (length(metrics_rows) > 0) {
    metrics_df <- do.call(rbind, metrics_rows)
    metrics_out <- file.path(base_dir, "combined_metrics.csv")
    utils::write.csv(metrics_df, metrics_out, row.names = FALSE)
    out$metrics_df <- metrics_df
    out$saved_paths$metrics_df <- metrics_out
  }

  if (length(validation_rows) > 0) {
    validation_df <- do.call(rbind, validation_rows)
    validation_out <- file.path(base_dir, "combined_validation_crop_and_rotated_metrics.csv")
    utils::write.csv(validation_df, validation_out, row.names = FALSE)
    out$validation_df <- validation_df
    out$saved_paths$validation_df <- validation_out
  }

  if (length(out$saved_paths) == 0) {
    message(sprintf("No aggregatable CSV artifacts were found under: %s", base_dir))
  }

  out
}

output_dir <- ("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/own_lab_sweep")
keyence_output_dir <- file.path(output_dir, "keyence")
chem_screen_dir <-  file.path(output_dir, "chem_screen")
weighted_bce_output <- file.path(keyence_output_dir, "updated_hspc_aug_sweep_trainfxn")
other_fxn_output <- file.path(keyence_output_dir, "updated_hspc_aug_sweep_other_train_fxn")
own_fxn_output <- combine_hspc_output_tables(output_dir = weighted_bce_output)
other_fxn_output <- combine_hspc_output_tables(output_dir = other_fxn_output)
k_three_quarter_path <- file.path(keyence_output_dir, "three_quarter_hspc_aug_sweep_trainfxn")
k_three_quarter_output <- combine_hspc_output_tables(output_dir = k_three_quarter_path)
c_three_quarter_path <- file.path(chem_screen_dir, "three_quarter_hspc_aug_sweep_trainfxn")
c_three_quarter_output <- combine_hspc_output_tables(output_dir = c_three_quarter_path)

best_combo_three_quarter <- rbind(k_three_quarter_output$validation_df, c_three_quarter_output$validation_df) |>
  filter(abs(threshold - 0.5) <= 1e-4) |>
  mutate(
    ap = ifelse(tp + fp > 0, tp / (tp + fp), 0),
    recall = ifelse(tp + fn > 0, tp / (tp + fn), 0),
    f1 = ifelse(
      !is.na(ap) & !is.na(recall) & (ap + recall) > 0,
      2 * ap * recall / (ap + recall),
      0
    )
  )|>
  group_by(best_json_path, loss_function, loss_cht_only, loss_weightmap_use, learning_rate, dataset_source) |>
  summarise(per_img_f1 = mean(f1))

view_metrics <- rbind(other_fxn_output$metrics_df, own_fxn_output$metrics_df) |>
  group_by(best_json_path, loss_function, loss_cht_only, loss_weightmap_use, learning_rate) |>
  ggplot(aes(x = epochs_list, y = test_dc, color = loss_function, linetype = interaction(loss_weightmap_use, loss_cht_only))) +
  geom_line() +
  facet_wrap(~dataset_source)

library(tidyverse)
comb_validation <- rbind(other_fxn_output$validation_df, own_fxn_output$validation_df) |>
  filter(abs(threshold - 0.5) <= 1e-4) |>
  mutate(
   ap = ifelse(tp + fp > 0, tp / (tp + fp), 0),
    recall = ifelse(tp + fn > 0, tp / (tp + fn), 0),
    f1 = ifelse(
      !is.na(ap) & !is.na(recall) & (ap + recall) > 0,
      2 * ap * recall / (ap + recall),
      0
    )
   )|>
    group_by(best_json_path, loss_function, loss_cht_only, loss_weightmap_use, learning_rate) |>
    summarise(per_img_f1 = mean(f1))



