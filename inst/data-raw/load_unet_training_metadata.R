# Collect U-Net training metadata and save it for the analysis package.
#
# The saved .Rda contains one object:
#   unet_training_hyperparams_df

library(reticulate)

use_condaenv(
  condaenv = "zf_cht_cell_counter_test",
  conda = "/workspace/python/anaconda3/bin/conda",
  required = TRUE
)

python_src <- path.expand(
  "/workspace/xavier_workspace/zf_cht_cell_counter_project/python/zf_cht_cell_counter/src"
)

stopifnot(dir.exists(python_src))
stopifnot(
  dir.exists(file.path(python_src, "zf_cht_cell_counter"))
)

reticulate::py_run_string(
  paste0(
    "import sys\n",
    "sys.path.insert(0, ",
    shQuote(
      normalizePath(
        python_src,
        winslash = "/",
        mustWork = TRUE
      )
    ),
    ")"
  )
)

reticulate::py_module_available("zf_cht_cell_counter")

model_training_source_labels <- c(
  model_hspc = "hspc",
  model_cht = "cht",
  model_cht_between = "cht_between",
  model_cht_large = "cht_large"
)

metadata_entry_to_list <- function(x) {
  if (is.null(x)) {
    return(list(
      dataset_characterization = list(),
      hyperparameters = list()
    ))
  }

  if (
    is.list(x) &&
    all(c("dataset_characterization", "hyperparameters") %in% names(x))
  ) {
    return(x)
  }

  if (requireNamespace("reticulate", quietly = TRUE)) {
    dataclasses <- reticulate::import("dataclasses", convert = FALSE)

    if (reticulate::py_to_r(dataclasses$is_dataclass(x))) {
      return(reticulate::py_to_r(dataclasses$asdict(x)))
    }
  }

  stop(
    "Each metadata entry must be a TrainingRunMeta-like list or Python dataclass.",
    call. = FALSE
  )
}

flatten_training_metadata_entry <- function(
    dataset_name,
    model_key,
    metadata_entry
) {
  entry <- metadata_entry_to_list(metadata_entry)

  row <- c(
    list(
      dataset = dataset_name,
      model_key = model_key,
      model_family = unname(model_training_source_labels[[model_key]])
    ),
    entry$dataset_characterization,
    entry$hyperparameters
  )

  row <- lapply(row, function(value) {
    if (is.null(value)) {
      return(NA)
    }

    value
  })

  as.data.frame(
    row,
    stringsAsFactors = FALSE,
    check.names = FALSE,
    optional = TRUE
  )
}

build_training_hyperparams_df <- function(
    training_metadata_by_dataset,
    model_keys
) {
  rows <- list()

  for (dataset_name in names(training_metadata_by_dataset)) {
    dataset_entry <- training_metadata_by_dataset[[dataset_name]]

    if (is.null(dataset_entry)) {
      next
    }

    keep_model_keys <- intersect(model_keys, names(dataset_entry))

    for (model_key in keep_model_keys) {
      rows[[length(rows) + 1]] <- flatten_training_metadata_entry(
        dataset_name = dataset_name,
        model_key = model_key,
        metadata_entry = dataset_entry[[model_key]]
      )
    }
  }

  if (length(rows) == 0) {
    return(data.frame())
  }

  row_cols <- unique(unlist(lapply(rows, names), use.names = FALSE))

  rows <- lapply(rows, function(row) {
    missing_cols <- setdiff(row_cols, names(row))

    for (col in missing_cols) {
      row[[col]] <- NA
    }

    row[row_cols]
  })

  out <- do.call(rbind, rows)
  rownames(out) <- NULL

  utils::type.convert(out, as.is = TRUE)
}

collect_training_metadata_from_model_setup <- function() {
  if (!requireNamespace("reticulate", quietly = TRUE)) {
    stop(
      "reticulate is required to collect the Python model_setup object automatically. ",
      "Alternatively, create `training_metadata_by_dataset` before sourcing this script.",
      call. = FALSE
    )
  }

  module_name <- "zf_cht_cell_counter.config.model_setup"

  if (!reticulate::py_module_available(module_name)) {
    python_src <- file.path(
      getwd(),
      "..",
      "..",
      "..",
      "zf_cht_cell_counter_project",
      "python",
      "zf_cht_cell_counter",
      "src"
    )

    if (dir.exists(python_src)) {
      reticulate::py_run_string(
        paste0(
          "import sys\nsys.path.insert(0, ",
          shQuote(
            normalizePath(
              python_src,
              winslash = "/",
              mustWork = FALSE
            )
          ),
          ")"
        )
      )
    }
  }

  model_setup <- reticulate::import(module_name, convert = FALSE)

  reticulate::py_to_r(
    model_setup$collect_training_metadata_from_defaults()
  )
}

training_metadata_by_dataset <-
  collect_training_metadata_from_model_setup()

unet_training_hyperparams_df <- build_training_hyperparams_df(
  training_metadata_by_dataset = training_metadata_by_dataset,
  model_keys = names(model_training_source_labels)
)

save(
  unet_training_hyperparams_df,
  file = path.expand("~/xavier_workspace/zfcht.cellcounter.datapkg/data/unet_training_hyperparams_df.rda")
)
