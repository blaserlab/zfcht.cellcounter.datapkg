# data objects ----------------------------------------------------------
load(here::here("data", "chosen_cht_model_val_data.rda"))

# from globals.R --------------------------------------------------------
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

method_label_map <- c(
  "stardist"    = "StarDist",
  "stardist_noscale" = "StarDist (NS)",
  "stardist_50" = "StarDist (50%)",
  "stardist_75" = "StarDist (75%)",
  "stardist_100" = "StarDist (100%)",
  "micro_sam"   = "microSAM",
  "combined"  = "In-Lab",
  "chem_screen" = "In-Lab",
  "keyence"     = "In-Lab",
  "cellpose_sam"= "Cellpose-SAM",
  "interhuman" = "Human\nagreement",
  "uw"      = "Cross Genotype (Alt Micrscope, Reporter)",
  "own_method" = "U-Net Based",
  "model_spec" = "Dataset\nspecific",
  "combined" = "Combined"
)

axis_text_fontsize <- 8

theme_x30 <- theme(
  axis.text.x = element_text(
    size = axis_text_fontsize,
    angle = -30,
    hjust = 0,
    vjust = 1
  )
)

main <- function() {
  # ---- Data prep ----
  metric_lab_map <- c(
    cell_detected_frac = "% Cells in Pred CHT",
    single_dice = "DICE"
  )

  prep_df <- function(df) {
    df |>
      dplyr::mutate(
        metric = factor(
          metric,
          levels = c("single_dice", "cell_detected_frac")
        ),
        dataset_label = stringr::str_replace(
          as.character(dataset_label),
          stringr::regex("\\bChem\\s+Screen\\b", ignore_case = TRUE),
          "Opera Phenix"
        )
      )
  }

  all_df <- prep_df(chosen_cht_model_val_data$data)
  mean_df <- prep_df(chosen_cht_model_val_data$mean_data)

  # ---- Plotting ----
  ggplot2::ggplot() +
    ggplot2::geom_col(
      data = mean_df,
      ggplot2::aes(x = metric, y = mean_value, fill = method),
      alpha = 0.4,
      color = "black",
      width = 0.70
    ) +
    ggplot2::geom_errorbar(
      data = mean_df,
      ggplot2::aes(x = metric, ymin = ymin, ymax = ymax),
      width = 0.15,
      linewidth = 0.35,
      color = "black"
    ) +
    ggplot2::geom_jitter(
      data = all_df,
      ggplot2::aes(x = metric, y = value, fill = method),
      shape = 21,
      color = "black",
      size = 1.7,
      width = 0.16,
      alpha = 0.8
    ) +
    ggplot2::facet_wrap(~dataset_label, nrow = 1) +
    ggplot2::labs(x = NULL, y = "Score") +
    ggplot2::scale_x_discrete(labels = metric_lab_map) +
    ggplot2::scale_y_continuous(
      expand = ggplot2::expansion(mult = c(0.02, 0.04))
    ) +
    ggplot2::scale_fill_manual(
      values = method_color_map,
      labels = method_label_map
    ) +
    theme_x30 +
    ggplot2::theme(
      legend.position = "none",
      strip.text = ggplot2::element_text(size = 6),
      panel.spacing.x = grid::unit(0.15, "lines")
    ) +
    panel_border()
}

cht_seg_plot <- main()

rm(main)
