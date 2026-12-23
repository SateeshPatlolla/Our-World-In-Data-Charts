# Negotiated charges by city: horizontal box plots, one row per city, ranked by median charge (lowest at the top).
# Uses the chart engine plot_charge_boxes() in R/Negotiated_Charges_chart.R, so it looks like the hospital chart:
# fixed 40 px boxes, every rate as a dot, median (solid) and mean (dashed), canvas taller with each city.
#
# Input: one row per negotiated rate, the columns of data/negotiated_charges.csv plus a city column:
#   standard_charge_negotiated_dollar, city   (required; name the city column with city_col)
#   hospital_id                               (optional; adds "N hospitals" under each city name)
# City names in capitals are shown in title case.
#
# Usage, from R:
#   source("R/Negotiated_Charges_by_City.R")
#   plot_charges_by_city(df, "plots/negotiated-charges-by-city_ggplot.svg", title = "…")
# or from the shell (CSV in, SVG out):
#   Rscript R/Negotiated_Charges_by_City.R data/negotiated_charges.csv plots/negotiated-charges-by-city_ggplot.svg

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
source("R/Negotiated_Charges_chart.R")

plot_charges_by_city <- function(df, file, city_col = "city", title = "Negotiated charges by city", subtitle = NULL,
                                 footer = CHARGE_FOOTER, x_max = NULL, value_labels = TRUE, colours = NULL,
                                 distribution = TRUE, dens_share = 0.85) {
  if (!city_col %in% names(df)) stop("Missing column: ", city_col)
  df <- df |> mutate(.city = trimws(as.character(.data[[city_col]]))) |> filter(!is.na(.city), .city != "")

  # Row label = city name; note = how many hospitals and rates the city's box is built from
  counts <- df |> group_by(.city) |>
    summarise(rates = n(), hospitals = if ("hospital_id" %in% names(df)) n_distinct(hospital_id) else NA_integer_)
  notes <- with(counts, setNames(ifelse(is.na(hospitals), plural(rates, "rate"),
                                        paste(plural(hospitals, "hospital"), "·", plural(rates, "rate"))), .city))
  labels <- setNames(title_case_if_upper(counts$.city), counts$.city)

  if (is.null(subtitle)) subtitle <- charge_subtitle(df, ".city", "city", paste("in", plural(nrow(counts), "city", "cities")))
  plot_charge_boxes(df, file, group = ".city", axis_title = "City", title = title, subtitle = subtitle, footer = footer,
                    labels = labels, notes = notes, x_max = x_max, value_labels = value_labels, colours = colours, distribution = distribution,
                    dens_share = dens_share)
}

if (sys.nframe() == 0) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) != 2) stop("Usage: Rscript R/Negotiated_Charges_by_City.R <input.csv> <output.svg>")
  stats <- plot_charges_by_city(read.csv(args[1]), args[2])
  print(stats, width = Inf)
  message("Wrote ", args[2])
}
