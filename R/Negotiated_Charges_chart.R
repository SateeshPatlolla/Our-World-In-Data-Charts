# Horizontal box plots of negotiated charges, ranked by median, for any grouping of the rates.
# Negotiated charge runs along the x axis, one row per group on the y axis, rows ordered by median charge
# (lowest at the top). Every negotiated rate is a dot; solid line = median, dashed line = mean. Styled after
# Our World in Data. R/Negotiated_Charges.R draws the original vertical version of the hospital chart.
#
#   plot_charge_boxes()        the chart engine: any column of the dataframe as the y axis
#   plot_negotiated_charges()  rows = hospitals (IDs on the axis, legend of names); defined here
#   plot_charges_by_city()     rows = cities;            R/Negotiated_Charges_by_City.R
#   plot_charges_by_payer()    rows = payer categories;  R/Negotiated_Charges_by_Payer.R
#
# Usage:
#   source("R/Negotiated_Charges_chart.R")
#   df <- read.csv("data/negotiated_charges.csv")
#   plot_negotiated_charges(df, "plots/my-chart.svg", title = "…", subtitle = "…")
#
# Input: one row per negotiated rate, the same columns as data/negotiated_charges.csv:
#   hospital_name, hospital_id, standard_charge_negotiated_dollar   (required by the hospital chart)
#   row                                                             (optional; seeds the dot jitter, defaults to row number)
# Everything that depends on the data adapts to it:
#   x axis    ticks from pretty(), right end at the highest tick unless x_max is given
#   colours   the 12 OWID colours, interpolated when there are more groups; colours follow the group, not its rank
#   height    boxes stay 40 px tall (as in R/Negotiated_Charges.R) in 62 px rows, room for the value labels under
#             each box; the canvas grows taller with each group (1200 px wide, at least 900 px tall)
#   y labels  wrapped at label_width characters; the left margin widens to fit them
#   legend    optional, in chart order; the canvas also grows if the legend is taller than the rows. Without a
#             legend the plot runs to the right edge of the canvas
# Above the box plots, a distribution curve of all rates together (kernel density, R's default bandwidth) shares
# the x scale, OWID style: darker outline over the whole range, soft fill only under the middle 85% of rates
# (7.5th to 92.5th percentile, set with dens_share), no y axis, the median marked and labelled.
# Turn it off with distribution = FALSE.
# Quartiles use R's default quantile() (type 7, identical to d3.quantile); whiskers reach the most extreme rate
# within 1.5 × IQR of the box, everything beyond is drawn as a dot only.
#
# Each function returns the box-plot statistics per group in chart order (invisibly).

suppressPackageStartupMessages({ library(dplyr); library(tidyr); library(ggplot2); library(svglite) })

# Our World in Data categorical palette (first 12 colours, in OWID order)
OWID_COLOURS <- c("#6D3E91", "#C05917", "#58AC8C", "#286BBB", "#883039", "#BC8E5A",
                  "#00295B", "#C15065", "#18470F", "#9A5129", "#E56E5A", "#A2559C")

CHARGE_FOOTER <- paste(
  "Data source: Hospital price transparency machine-readable files. Rates rounded to whole dollars. Top curve = distribution of all rates (kernel density); shaded = middle 85%.",
  "Box = interquartile range, solid line = median, dashed line = mean; whiskers reach the furthest rate within 1.5 × IQR.",
  sep = "\n")

# Names in title case for labels; title_case_if_upper() leaves mixed-case text alone
title_case <- function(x) gsub("\\b([A-Za-z])([A-Za-z]*)", "\\U\\1\\L\\2", x, perl = TRUE) |> gsub(pattern = "\\bOf\\b", replacement = "of") |> gsub(pattern = "Unitypoint", replacement = "UnityPoint")
title_case_if_upper <- function(x) ifelse(x == toupper(x), title_case(x), x)

dollars <- function(v) paste0("$", formatC(round(v), format = "d", big.mark = ","))
wrap <- function(s, width) vapply(s, function(x) paste(strwrap(x, width), collapse = "\n"), "", USE.NAMES = FALSE)
plural <- function(n, word, words = paste0(word, "s")) paste(formatC(n, format = "d", big.mark = ","), ifelse(n == 1, word, words))

# Box-plot statistics per group (hid = group as a factor)
box_stats <- function(df) {
  df |>
    group_by(hid) |>
    summarise(n = n(),
              q1 = quantile(charge, 0.25), median = median(charge), q3 = quantile(charge, 0.75),
              iqr = q3 - q1,
              lo = min(charge[charge >= q1 - 1.5 * iqr]), hi = max(charge[charge <= q3 + 1.5 * iqr]),
              mean = mean(charge), sd = sd(charge),
              n_outliers = sum(charge < q1 - 1.5 * iqr | charge > q3 + 1.5 * iqr),
              n_under_200 = sum(charge < 200), .groups = "drop")
}

# ---------------------------------------------------------------------------------------------------------------
# The chart engine
#   group        column of df that defines the rows
#   axis_title   text above the row labels
#   labels       named vector group -> row label (default: the group value itself)
#   notes        named vector group -> small grey line under the row label, or NULL
#   legend       named vector group -> legend text (drawn in chart order, titled legend_title), or NULL
# ---------------------------------------------------------------------------------------------------------------
plot_charge_boxes <- function(df, file, group, axis_title, title, subtitle, footer = CHARGE_FOOTER,
                              labels = NULL, notes = NULL, legend = NULL, legend_title = NULL,
                              label_width = 24, x_max = NULL, value_labels = TRUE, colours = NULL, distribution = TRUE, dens_share = 0.85) {
  need <- c(group, "standard_charge_negotiated_dollar")
  if (length(miss <- setdiff(need, names(df)))) stop("Missing column(s): ", paste(miss, collapse = ", "))
  if (!"row" %in% names(df)) df$row <- seq_len(nrow(df))
  footer <- sub("middle 85%", sprintf("middle %d%%", round(100 * dens_share)), footer, fixed = TRUE)   # CHARGE_FOOTER names the share
  df <- df |> rename(charge = standard_charge_negotiated_dollar) |> filter(!is.na(charge), !is.na(.data[[group]]))

  # -------------------------------------------------------------------------------------------------------------
  # 1. Groups, colours, statistics; rows ordered by median charge, ties by group
  # -------------------------------------------------------------------------------------------------------------
  groups <- as.character(sort(unique(df[[group]])))                       # numeric groups (IDs) sort as numbers
  if (is.null(colours)) colours <- if (length(groups) <= 12) OWID_COLOURS[seq_along(groups)] else colorRampPalette(OWID_COLOURS)(length(groups))
  COLOURS <- setNames(colours, groups)
  df <- df |> mutate(hid = factor(as.character(.data[[group]]), levels = groups))
  stats <- box_stats(df) |> arrange(median, as.integer(hid))
  ORDER <- as.character(stats$hid)
  if (is.null(labels)) labels <- setNames(ORDER, ORDER)
  row_label <- wrap(labels[ORDER], label_width)
  row_note <- if (is.null(notes)) NULL else unname(notes[ORDER])

  # -------------------------------------------------------------------------------------------------------------
  # 2. Layout on a 1200 px wide canvas (y down) whose height follows the number of groups
  # -------------------------------------------------------------------------------------------------------------
  ROW <- 62; BW <- 40; half <- BW / 2; cap <- 7                           # fixed row height and box size
  W <- 1200
  # With the distribution curve, a band sits under the subtitle (heading, then the curve, up to DENS_H px tall)
  # and the box plots start below it; without it they start at 172 px as in the original chart
  DENS_H <- 110; DENS_COL <- "#4C6A9C"
  sub_lines <- length(strsplit(subtitle, "\n", fixed = TRUE)[[1]])
  if (distribution) {
    DENS_TOP <- ceiling(60 + 16.1 * sub_lines + 34); DENS_BASE <- DENS_TOP + DENS_H; TOP <- DENS_BASE + 44
  } else TOP <- 172
  SANS <- "Lato"; SERIF <- "Playfair Display"
  INK <- "#5b5b5b"; INK_DARK <- "#4e4e4e"; GRID <- "#dddddd"
  px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt

  # Left margin wide enough for the row labels (approximate Lato widths: 7.3 px per bold 13 px character,
  # 5.8 px per 11 px character); right edge leaves room for the legend if there is one
  label_px <- max(nchar(unlist(strsplit(row_label, "\n"))) * 7.3, if (!is.null(row_note)) nchar(row_note) * 5.8, 0)
  LEFT <- max(84, ceiling(24 + label_px + 10))
  RIGHT <- if (is.null(legend)) W - 60 else 880

  if (!is.null(legend)) {
    leg <- tibble(id = ORDER, label = wrap(legend[ORDER], 36)) |>
      mutate(lines = lengths(regmatches(label, gregexpr("\n", label))) + 1, h = lines * 14 + 7)
  }
  plot_h <- max(618, ROW * (length(ORDER) + 0.04), if (!is.null(legend)) sum(leg$h) + 22)   # 618 px = plot height of the original chart
  BOTTOM <- TOP + plot_h; H <- ceiling(BOTTOM + 110)

  x_ticks <- pretty(c(0, max(df$charge)), n = 6)
  XMIN <- 0; XMAX <- if (is.null(x_max)) max(x_ticks) else x_max
  x_ticks <- x_ticks[x_ticks <= XMAX]
  xs <- function(v) LEFT + (v - XMIN) / (XMAX - XMIN) * (RIGHT - LEFT)

  rows_h <- ROW * (length(ORDER) + 0.04)                                  # band layout = d3.scaleBand, paddingOuter 0.02,
  yc <- setNames(TOP + (plot_h - rows_h) / 2 + 0.02 * ROW + ROW * (seq_along(ORDER) - 0.5), ORDER)   # centred in the plot
  jitter <- function(id) ((id * 2654435761) %% 4294967296 / 4294967296 - 0.5) * BW * 0.8   # same formula as the D3 version

  st <- stats |> mutate(cy = yc[ORDER], col = COLOURS[ORDER])
  pts <- df |> mutate(x = xs(charge), y = yc[as.character(hid)] + jitter(row), col = COLOURS[as.character(hid)])

  # Value labels: median, q1, q3 in the gap under the box; whisker ends beside the caps. Under the box a label is
  # dropped if it would sit within 52 px of one already kept (median first); a whisker label is dropped if it would
  # run past the plot edges
  vlabels <- st |>
    transmute(hid, cy, median, q1, q3, lo, hi) |>
    pivot_longer(c(median, q1, q3, lo, hi), names_to = "stat", values_to = "v") |>
    mutate(x = xs(v) + case_when(stat == "lo" ~ -cap - 3, stat == "hi" ~ cap + 3, TRUE ~ 0),
           y = ifelse(stat %in% c("lo", "hi"), cy, cy + half + 2),
           hjust = case_when(stat == "lo" ~ 1, stat == "hi" ~ 0, TRUE ~ 0.5),
           vjust = ifelse(stat %in% c("lo", "hi"), 0.5, 1), text = dollars(v)) |>
    group_by(hid) |>
    group_modify(function(g, key) {
      keep <- logical(nrow(g)); under <- !g$stat %in% c("lo", "hi")
      for (i in seq_len(nrow(g))) keep[i] <- if (under[i]) all(abs(g$x[i] - g$x[keep & under]) >= 52)
                                              else if (g$stat[i] == "lo") g$x[i] - 50 >= LEFT else g$x[i] + 50 <= RIGHT + 20
      g[keep, ]
    }) |> ungroup()
  if (!value_labels) vlabels <- vlabels[0, ]

  # Distribution of all rates on the box plots' x scale, scaled so its peak sits 18 px under the band's heading
  if (distribution) {
    d <- density(df$charge, from = XMIN, to = XMAX, n = 512)
    curve <- tibble(x = xs(d$x), y = DENS_BASE - d$y / max(d$y) * (DENS_H - 18))
    med_all <- median(df$charge)
    med_y <- DENS_BASE - approx(d$x, d$y, med_all)$y / max(d$y) * (DENS_H - 18)
    band <- quantile(df$charge, c((1 - dens_share) / 2, (1 + dens_share) / 2), names = FALSE)   # middle dens_share of rates
    in_band <- d$x > band[1] & d$x < band[2]
    shade <- bind_rows(tibble(x = xs(band[1]), y = c(DENS_BASE, DENS_BASE - approx(d$x, d$y, band[1])$y / max(d$y) * (DENS_H - 18))),
                       curve[in_band, ],
                       tibble(x = xs(band[2]), y = c(DENS_BASE - approx(d$x, d$y, band[2])$y / max(d$y) * (DENS_H - 18), DENS_BASE)))
  }

  # Row labels: centred on the row, or just above centre with the note underneath
  rows <- tibble(y = yc, label = row_label, note = if (is.null(row_note)) NA_character_ else row_note)

  # -------------------------------------------------------------------------------------------------------------
  # 3. Chart
  # -------------------------------------------------------------------------------------------------------------
  p <- ggplot() +
    # OWID-style dashed vertical grid + baseline at $0
    annotate("segment", x = xs(x_ticks[-1]), xend = xs(x_ticks[-1]), y = TOP, yend = BOTTOM, colour = GRID, linewidth = lw(1), linetype = "44") +
    annotate("segment", x = xs(0), xend = xs(0), y = TOP, yend = BOTTOM, colour = "#999999", linewidth = lw(1)) +
    # whiskers + caps
    geom_segment(data = st, aes(x = xs(q3), xend = xs(hi), y = cy, yend = cy, colour = I(col)), linewidth = lw(2)) +
    geom_segment(data = st, aes(x = xs(lo), xend = xs(q1), y = cy, yend = cy, colour = I(col)), linewidth = lw(2)) +
    geom_segment(data = st, aes(x = xs(hi), xend = xs(hi), y = cy - cap, yend = cy + cap, colour = I(col)), linewidth = lw(2)) +
    geom_segment(data = st, aes(x = xs(lo), xend = xs(lo), y = cy - cap, yend = cy + cap, colour = I(col)), linewidth = lw(2)) +
    # IQR box + median
    geom_rect(data = st, aes(xmin = xs(q1), xmax = xs(q3), ymin = cy - half, ymax = cy + half, fill = I(col), colour = I(col)),
              alpha = 0.35, linewidth = lw(1.6)) +
    geom_segment(data = st, aes(x = xs(median), xend = xs(median), y = cy - half, yend = cy + half, colour = I(col)), linewidth = lw(2)) +
    # mean (dashed)
    geom_segment(data = st, aes(x = xs(mean), xend = xs(mean), y = cy - half, yend = cy + half, colour = I(col)), linewidth = lw(1.5), linetype = "32") +
    # one dot per negotiated rate (size 2.96 -> radius 3.2 px, as in the D3 version)
    geom_point(data = pts, aes(x, y, colour = I(col)), size = 2.96, shape = 16, alpha = 0.75, stroke = 0) +
    # value labels (on top of the dots)
    geom_label(data = vlabels, aes(x, y, label = text, hjust = hjust, vjust = vjust), size = px(10), family = SANS, colour = "#333333",
               fill = alpha("white", 0.8), label.size = 0, label.r = unit(0, "pt"), label.padding = unit(0.6, "pt")) +
    # title, subtitle, footer (left-aligned, OWID style)
    annotate("text", x = 24, y = 42, label = title, hjust = 0, vjust = 0, size = px(23), family = SERIF, colour = INK_DARK) +
    annotate("text", x = 24, y = 60, label = subtitle, hjust = 0, vjust = 1, size = px(14), lineheight = 1.15, family = SANS, colour = INK) +
    annotate("text", x = 24, y = BOTTOM + 62, label = footer, hjust = 0, vjust = 1, size = px(11.5), lineheight = 1.2, family = SANS, colour = "#858585") +
    # axes text
    annotate("text", x = xs(x_ticks), y = BOTTOM + 16, label = dollars(x_ticks), vjust = 0, size = px(12), family = SANS, colour = "#666666") +
    annotate("text", x = (LEFT + RIGHT) / 2, y = BOTTOM + 44, label = "Negotiated charge (US$)", vjust = 0, size = px(12.5), family = SANS, colour = INK) +
    annotate("text", x = LEFT - 10, y = TOP - 14, label = axis_title, hjust = 1, vjust = 0, size = px(12.5), family = SANS, colour = INK)
  if (distribution) {
    p <- p +
      # grid continues through the band so the curve lines up with the box plots
      annotate("segment", x = xs(x_ticks[-1]), xend = xs(x_ticks[-1]), y = DENS_TOP + 8, yend = DENS_BASE, colour = GRID, linewidth = lw(1), linetype = "44") +
      geom_polygon(data = shade, aes(x, y), fill = DENS_COL, alpha = 0.22, colour = NA) +
      geom_line(data = curve, aes(x, y), colour = DENS_COL, linewidth = lw(1.8)) +
      annotate("segment", x = LEFT, xend = RIGHT, y = DENS_BASE, yend = DENS_BASE, colour = "#999999", linewidth = lw(1)) +
      # median of all rates: dashed drop line under the curve, label beside its top
      annotate("segment", x = xs(med_all), xend = xs(med_all), y = med_y, yend = DENS_BASE, colour = DENS_COL, linewidth = lw(1.2), linetype = "32") +
      annotate("label", x = xs(med_all) + 6, y = med_y + 4, label = paste("Median", dollars(med_all)), hjust = 0, vjust = 1,
               size = px(11), family = SANS, fontface = "bold", colour = DENS_COL, fill = alpha("white", 0.85),
               border.colour = NA, label.r = unit(0, "pt"), label.padding = unit(1, "pt")) +
      annotate("text", x = LEFT, y = DENS_TOP, label = sprintf("Distribution of all %s", plural(nrow(df), "rate")),
               hjust = 0, vjust = 0, size = px(12.5), family = SANS, colour = INK) +
      annotate("text", x = RIGHT, y = DENS_TOP, hjust = 1, vjust = 0, size = px(12), family = SANS, colour = DENS_COL,
               label = sprintf("Shaded: middle %d%% of rates, %s to %s", round(100 * dens_share), dollars(band[1]), dollars(band[2])))
  }
  if (is.null(row_note)) {
    p <- p + geom_text(data = rows, aes(LEFT - 10, y, label = label), hjust = 1, vjust = 0.5, size = px(13), lineheight = 1.05, fontface = "bold", family = SANS, colour = INK)
  } else {
    p <- p +
      geom_text(data = rows, aes(LEFT - 10, y + 1, label = label), hjust = 1, vjust = 0, size = px(13), lineheight = 1.05, fontface = "bold", family = SANS, colour = INK) +
      geom_text(data = rows, aes(LEFT - 10, y + 4, label = note), hjust = 1, vjust = 1, size = px(11), family = SANS, colour = "#858585")
  }
  if (!is.null(legend)) {
    leg <- leg |> mutate(y = TOP + 22 + cumsum(lag(h, default = 0)), col = COLOURS[id])
    p <- p +
      annotate("text", x = 905, y = TOP - 14, label = legend_title, hjust = 0, vjust = 0, size = px(12.5), fontface = "bold", family = SANS, colour = INK) +
      geom_rect(data = leg, aes(xmin = 905, xmax = 917, ymin = y, ymax = y + 12, fill = I(col), colour = I(col)), alpha = 0.6, linewidth = lw(1.2)) +
      geom_text(data = leg, aes(925, y + 6, label = id, colour = I(col)), hjust = 0, vjust = 0.5, size = px(12), fontface = "bold", family = SANS) +
      geom_text(data = leg, aes(948, y, label = label), hjust = 0, vjust = 1, size = px(12), lineheight = 1.05, family = SANS, colour = INK)
  }
  p <- p +
    scale_y_reverse() +
    coord_fixed(xlim = c(0, W), ylim = c(H, 0), expand = FALSE, clip = "on") +
    theme_void() +
    theme(plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(0, 0, 0, 0))

  # Lato and Playfair Display are usually not installed, and svglite's own fallback can pick a font browsers lack
  # (bold text came out as "Noto Sans Syriac"). Measure text with Helvetica and Georgia, then name the OWID families
  # first in the SVG with those as fallbacks.
  svglite(file, width = W / 72, height = H / 72, fix_text_size = FALSE,
          system_fonts = list(Lato = "Helvetica", "Playfair Display" = "Georgia")); print(p); invisible(dev.off())
  svg <- readLines(file, warn = FALSE)
  svg <- sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg)
  svg <- gsub("font-family: \"?Georgia\"?;", "font-family: &quot;Playfair Display&quot;, Georgia, serif;", svg)
  svg <- gsub("font-family: \"?Helvetica\"?;", "font-family: Lato, &quot;Helvetica Neue&quot;, Arial, sans-serif;", svg)
  writeLines(svg, file)
  invisible(stats)
}

# Default subtitle: how many rates, the overall median and the range of group medians.
#   col = grouping column, noun = what a group is ("city"), phrase = where the rates come from ("in 4 cities")
charge_subtitle <- function(df, col, noun, phrase) {
  med <- df |> filter(!is.na(.data[[col]])) |> group_by(g = .data[[col]]) |>
    summarise(m = median(standard_charge_negotiated_dollar, na.rm = TRUE))
  paste(strwrap(paste0(
    sprintf("Negotiated charge for each payer plan %s (%s). Half of all rates fall below %s",
            phrase, plural(nrow(df), "rate"), dollars(median(df$standard_charge_negotiated_dollar, na.rm = TRUE))),
    if (nrow(med) > 1) sprintf("; %s medians run from %s to %s.", noun, dollars(min(med$m)), dollars(max(med$m))) else "."),
    135), collapse = "\n")
}

# ---------------------------------------------------------------------------------------------------------------
# Rows = hospitals: hospital IDs on the axis, legend of hospital names
# ---------------------------------------------------------------------------------------------------------------
plot_negotiated_charges <- function(df, file, title = "Negotiated charges by hospital", subtitle = NULL,
                                    footer = CHARGE_FOOTER, x_max = NULL, value_labels = TRUE, colours = NULL,
                                    distribution = TRUE, dens_share = 0.85) {
  if (length(miss <- setdiff(c("hospital_name", "hospital_id"), names(df)))) stop("Missing column(s): ", paste(miss, collapse = ", "))
  hosp <- df |> distinct(hospital_id, hospital_name)
  if (anyDuplicated(hosp$hospital_id)) stop("Each hospital_id must have one hospital_name.")
  if (is.null(subtitle)) subtitle <- charge_subtitle(df, "hospital_id", "hospital", paste("at", plural(nrow(hosp), "hospital")))
  plot_charge_boxes(df, file, group = "hospital_id", axis_title = "Hospital ID", title = title, subtitle = subtitle,
                    footer = footer, legend = setNames(title_case(hosp$hospital_name), hosp$hospital_id),
                    legend_title = "Hospital", x_max = x_max, value_labels = value_labels, colours = colours,
                    distribution = distribution, dens_share = dens_share)
}
