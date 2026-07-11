library(tidyverse)
## source(file.path(getwd(), "/inst/data-raw/build_run_objs.R"))

normalize_home_to_shell <- function(x) {
  home <- normalizePath("~", mustWork = FALSE)

  x %>%
    as.character() %>%
    # convert ~/network/... to $HOME/network/...
    sub("^~(?=/|$)", "$HOME", ., perl = TRUE) %>%
    # convert /home/username/network/... to $HOME/network/... if needed
    sub(paste0("^", gsub("([\\W])", "\\\\\\1", home), "(?=/|$)"), "$HOME", ., perl = TRUE)
}

make_inference_launcher_csv <- function(
    spec,
    shared_input_dir,
    out_csv = NULL,
    split = "validation",
    drop_missing_run_json = FALSE
) {

  method_to_strategy <- c(
    "cellpose_sam" = "cellpose-sam",
    "cellpose-sam" = "cellpose-sam",
    "stardist" = "stardist",
    "micro_sam" = "microsam",
    "microsam" = "microsam",
    "u_net" = "u-net",
    "unet" = "u-net",
    "u-net" = "u-net"
  )

  strategy_to_env <- c(
    "cellpose-sam" = "tail_label",
    "stardist" = "sdst_env",
    "microsam" = "micro-sam_env",
    "u-net" = "zf_cht_cell_counter_test"
  )

  variant_to_input_scope <- c(
    "cht" = "cht",
    "cht_crop" = "cht",
    "crop_by_cht" = "cht",

    "patchwise" = "patches",
    "patches" = "patches",
    "patch" = "patches",

    "full_img" = "full_img",
    "full_image" = "full_img",
    "no_scale" = "full_img"
  )

  input_scope_to_folder <- c(
    "cht" = "crop_by_cht",
    "patches" = "patches",
    "full_img" = "all_img_split"
  )

  spec_clean <- spec %>%
    filter(method != "interhuman") %>%
    mutate(
      method = as.character(method),
      variant = as.character(variant),
      dataset = as.character(dataset)
    )

  bad_methods <- setdiff(unique(spec_clean$method), names(method_to_strategy))
  if (length(bad_methods) > 0) {
    stop(
      "Unmapped method(s): ",
      paste(bad_methods, collapse = ", "),
      call. = FALSE
    )
  }

  bad_variants <- setdiff(unique(spec_clean$variant), names(variant_to_input_scope))
  if (length(bad_variants) > 0) {
    stop(
      "Unmapped variant(s): ",
      paste(bad_variants, collapse = ", "),
      call. = FALSE
    )
  }

  launcher_csv <- spec_clean %>%
    mutate(
      STRATEGY = unname(method_to_strategy[method]),
      CONDA_ENV = unname(strategy_to_env[STRATEGY]),

      DATASET_NAME = dataset,

      INPUT_SCOPE = unname(variant_to_input_scope[variant]),
      input_folder = unname(input_scope_to_folder[INPUT_SCOPE]),

      RUN_JSON = normalize_home_to_shell(run_config_json),

      INPUT_DIR = file.path(
        shared_input_dir,
        DATASET_NAME,
        input_folder,
        split
      )
    ) %>%
    select(
      STRATEGY,
      CONDA_ENV,
      RUN_JSON,
      INPUT_DIR,
      DATASET_NAME,
      INPUT_SCOPE
    )

  if (drop_missing_run_json) {
    launcher_csv <- launcher_csv %>%
      filter(!is.na(RUN_JSON), RUN_JSON != "")
  }

  if (!is.null(out_csv)) {
    readr::write_csv(launcher_csv, out_csv, na = "")
  }

  launcher_csv
}

## creating csv for inference
shared_input_dir <- path.expand("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/shared_splits")
out_csv_path <-  path.expand("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp/generalist_validation_launcher_upd.csv")
needed_csv_path <-  path.expand("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp/generalist_needed_launcher_upd.csv")
missed_csv_path <-  path.expand("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp/generalist_missed_launcher_upd.csv")

out_dir <- path.expand(
  "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp"
)

print(out_dir)
print(dir.exists(out_dir))
print(file.access(out_dir, 2))
print(Sys.info()[c("user", "effective_user")])

test_file <- file.path(out_dir, "r_write_test.tmp")

print(file.create(test_file))
print(file.exists(test_file))

if (file.exists(test_file)) {
  file.remove(test_file)
}

launcher_csv <- make_inference_launcher_csv(
  spec = gen_comp_pw_full_img_spec,
  shared_input_dir = shared_input_dir,
  out_csv = out_csv_path,
  split = "validation"
)

needed_launcher_csv <- launcher_csv %>%
  filter(STRATEGY == "cellpose-sam")

readr::write_csv(needed_launcher_csv, needed_csv_path, na = "")

needed_launcher_csv

completed_runs <- generalist_latency_df |>
  distinct(
    STRATEGY = strategy,
    DATASET_NAME = dataset_name,
    INPUT_SCOPE = input_scope
  )

launcher_csv_missing <- launcher_csv |>
  anti_join(
    completed_runs,
    by = c("STRATEGY", "DATASET_NAME", "INPUT_SCOPE")
  )
readr::write_csv(launcher_csv_missing, missed_csv_path, na = "")

