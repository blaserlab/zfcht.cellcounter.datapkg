# scatter plot of HW of own datasets #### -----------------------

# CHOSEN_CUTOFF is defined once in R/globals.R (shared with cht_cutoff.R).

# data objects ----------------------------------------------------------
load(here::here("data", "own_dbs_image_simplemetrics_df.rda"))

# from globals.R --------------------------------------------------------
# max image dimension (px) used to split "normal" vs. oversized chem_screen
# images; shared by cht_cutoff.R and own_db_hw_scatter.R.
CHOSEN_CUTOFF <- 2048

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

main <- function() {
  filter_image_df <- own_dbs_image_simplemetrics_df |>
    filter(seg_and_json == TRUE) |>
    group_by(img_type) |>
    mutate(n_sets_type = n()) |>
    ungroup()

  key_label <- filter_image_df |>
    filter(img_type == "keyence") |>
    slice_head(n=1)

  own_db_hw_scatter <- filter_image_df |>
    filter(img_type != "uw") |>
    mutate(
      img_type = case_when(
        img_type == "keyence" ~ "keyence",
        img_type == "chem_screen" & pmax(height, width) <= CHOSEN_CUTOFF ~ "chem_screen",
        img_type == "chem_screen" & pmax(height, width) > CHOSEN_CUTOFF ~ "chem_screen_large",
        .default = as.character(img_type)
      )
    ) |>
    ggplot(aes(x = height, y = width)) +
    geom_point(
      aes(fill = img_type),
      shape = 21,
      color = "black",
      alpha = 0.35,
      size = 3,
      stroke = 0.25
    ) +
    scale_fill_manual(values  = method_color_map, guide = "none") +
    scale_x_continuous(
      breaks = seq(0, max(filter_image_df$height, na.rm = TRUE), by = 500),
      minor_breaks = seq(0, max(filter_image_df$height, na.rm = TRUE), by = 250)
    ) +
    scale_y_continuous(
      breaks = seq(0, max(filter_image_df$width,  na.rm = TRUE), by = 500),
      minor_breaks = seq(0, max(filter_image_df$width,  na.rm = TRUE), by = 250)
    ) +
    theme(
      axis.text.x = element_text(size = 7, angle = -30, hjust = 0),
      axis.text.y = element_text(size = 7),
      axis.title.x = element_text(margin = margin(t = 0)),
      panel.grid.major = element_line(linewidth = 0.3, colour = "darkgrey"),
      panel.grid.minor = element_line(linewidth = 0.2, colour = "lightgrey"),
      panel.grid.major.x = element_line(linewidth = 0.3, colour = "darkgrey"),
      panel.grid.major.y = element_line(linewidth = 0.3, colour = "darkgrey"),
      panel.grid.minor.x = element_line(linewidth = 0.2, colour = "lightgrey"),
      panel.grid.minor.y = element_line(linewidth = 0.2, colour = "lightgrey")
    ) +
    labs(x = "Height (px)", y = "Width (px)") +
    geom_segment(
      data = key_label,
      aes(x = height + 300, y = width + 300, xend = height, yend = width),
      inherit.aes = FALSE,
      linewidth = 0.4,
      color = "#E41A1C",
      alpha = 0.6,
      arrow = arrow(length = unit(0.05, "in"))
    ) +
    geom_label(
      data = key_label,
      aes(x = height + 400, y = width + 400,
          label = paste0("Keyence: fixed size\n(n=", n_sets_type, ")")),
      inherit.aes = FALSE,
      size = 3,
      alpha = 0.0,
      linewidth = 0.1,
      label.padding = unit(0.15, "lines")
    ) +
    annotate(
      "segment",
      x = CHOSEN_CUTOFF, xend = CHOSEN_CUTOFF, y = 0, yend = CHOSEN_CUTOFF,
      linewidth = 0.6, linetype = "dashed", colour = "black"
    ) +
    annotate(
      "segment",
      x = 0, xend = CHOSEN_CUTOFF, y = CHOSEN_CUTOFF, yend = CHOSEN_CUTOFF,
      linewidth = 0.6, linetype = "dashed", colour = "black"
    ) +
    annotate(
      "text",
      x = 500, y = (CHOSEN_CUTOFF + 300),
      label = paste(CHOSEN_CUTOFF, "px cutoff"),
      vjust = 1.3, hjust = 0.5,
      size = 3.0
    )

  return(own_db_hw_scatter)
}

own_db_hw_scatter <- main()

rm(main)
