# Negotiated charges by payer category: horizontal box plots, one row per category of payer, ranked by median
# charge (lowest at the top). Uses the chart engine plot_charge_boxes() in R/Negotiated_Charges_chart.R, so it looks
# like the hospital chart: fixed 40 px boxes, every rate as a dot, median (solid) and mean (dashed), canvas taller
# with each category.
#
# Input: one row per negotiated rate, the columns of data/negotiated_charges.csv plus a payer-category column:
#   standard_charge_negotiated_dollar, payer_category   (required; name the category column with payer_col)
#   hospital_id                                         (optional; adds "N hospitals" under each category)
# Category names in capitals are shown in title case.
#
# Usage, from R:
#   source("R/Negotiated_Charges_by_Payer.R")
#   plot_charges_by_payer(df, "plots/negotiated-charges-by-payer_ggplot.svg", title = "…")
# or from the shell (CSV in, SVG out):
#   Rscript R/Negotiated_Charges_by_Payer.R data/negotiated_charges.csv plots/negotiated-charges-by-payer_ggplot.svg

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
source("R/Negotiated_Charges_chart.R")

plot_charges_by_payer <- function(df, file, payer_col = "payer_category", title = "Negotiated charges by payer category",
                                  subtitle = NULL, footer = CHARGE_FOOTER, x_max = NULL, value_labels = TRUE, colours = NULL,
                                 distribution = TRUE, dens_share = 0.85) {
  if (!payer_col %in% names(df)) stop("Missing column: ", payer_col)
  df <- df |> mutate(.payer = trimws(as.character(.data[[payer_col]]))) |> filter(!is.na(.payer), .payer != "")

  # Row label = payer category; note = how many rates (and hospitals) the category's box is built from
  counts <- df |> group_by(.payer) |>
    summarise(rates = n(), hospitals = if ("hospital_id" %in% names(df)) n_distinct(hospital_id) else NA_integer_)
  notes <- with(counts, setNames(ifelse(is.na(hospitals), plural(rates, "rate"),
                                        paste(plural(rates, "rate"), "·", plural(hospitals, "hospital"))), .payer))
  labels <- setNames(title_case_if_upper(counts$.payer), counts$.payer)

  if (is.null(subtitle)) subtitle <- charge_subtitle(df, ".payer", "category", paste("across", plural(nrow(counts), "payer category", "payer categories")))
  plot_charge_boxes(df, file, group = ".payer", axis_title = "Payer category", title = title, subtitle = subtitle, footer = footer,
                    labels = labels, notes = notes, x_max = x_max, value_labels = value_labels, colours = colours, distribution = distribution,
                    dens_share = dens_share)
}

if (sys.nframe() == 0) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) != 2) stop("Usage: Rscript R/Negotiated_Charges_by_Payer.R <input.csv> <output.svg>")
  stats <- plot_charges_by_payer(read.csv(args[1]), args[2])
  print(stats, width = Inf)
  message("Wrote ", args[2])
}
