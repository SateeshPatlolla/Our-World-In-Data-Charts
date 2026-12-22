# plot_negotiated_charges(): negotiated charges by hospital as horizontal box plots, for any number of hospitals.
# Negotiated charge runs along the x axis, one row per hospital on the y axis, rows ordered by median charge
# (lowest at the top). Every negotiated rate is a dot; solid line = median, dashed line = mean. Styled after
# Our World in Data. R/Negotiated_Charges.R draws the original vertical version of this chart.
#
# Usage:
#   source("R/Negotiated_Charges_chart.R")
#   df <- read.csv("data/negotiated_charges.csv")
#   plot_negotiated_charges(df, "plots/my-chart.svg", title = "…", subtitle = "…")
#
# Input: one row per negotiated rate, the same columns as data/negotiated_charges.csv:
#   hospital_name, hospital_id, standard_charge_negotiated_dollar   (required)
#   row                                                             (optional; seeds the dot jitter, defaults to row number)
# Everything that depends on the data adapts to it:
#   x axis    ticks from pretty(), right end at the highest tick unless x_max is given
#   colours   the 12 OWID colours, interpolated when there are more hospitals
#   boxes     40 px tall, at most 65% of the row when rows get tight
#   labels    value labels only when each row is at least 45 px tall (override with value_labels)
#   legend    in chart order; font and spacing shrink when the hospital list is taller than the plot
# Quartiles use R's default quantile() (type 7, identical to d3.quantile); whiskers reach the most extreme rate
# within 1.5 × IQR of the box, everything beyond is drawn as a dot only.
#
# Returns the box-plot statistics per hospital in chart order (invisibly).

suppressPackageStartupMessages({ library(dplyr); library(tidyr); library(ggplot2); library(svglite) })

# Our World in Data categorical palette (first 12 colours, in OWID order)
OWID_COLOURS <- c("#6D3E91", "#C05917", "#58AC8C", "#286BBB", "#883039", "#BC8E5A",
                  "#00295B", "#C15065", "#18470F", "#9A5129", "#E56E5A", "#A2559C")

# Hospital names in title case for the legend
title_case <- function(x) gsub("\\b([A-Za-z])([A-Za-z]*)", "\\U\\1\\L\\2", x, perl = TRUE) |> gsub(pattern = "\\bOf\\b", replacement = "of") |> gsub(pattern = "Unitypoint", replacement = "UnityPoint")

dollars <- function(v) paste0("$", formatC(round(v), format = "d", big.mark = ","))

# Box-plot statistics per hospital (hid = hospital ID as a factor)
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

plot_negotiated_charges <- function(df, file,
                                    title = "Negotiated charges by hospital",
                                    subtitle = NULL,
                                    footer = paste(
                                      "Data source: Hospital price transparency machine-readable files. Rates rounded to whole dollars.",
                                      "Box = interquartile range, solid line = median, dashed line = mean; whiskers reach the furthest rate within 1.5 × IQR.",
                                      sep = "\n"),
                                    x_max = NULL, value_labels = NULL, colours = NULL) {
  need <- c("hospital_name", "hospital_id", "standard_charge_negotiated_dollar")
  if (length(miss <- setdiff(need, names(df)))) stop("Missing column(s): ", paste(miss, collapse = ", "))
  if (!"row" %in% names(df)) df$row <- seq_len(nrow(df))
  df <- df |> rename(charge = standard_charge_negotiated_dollar) |> filter(!is.na(charge))

  # -------------------------------------------------------------------------------------------------------------
  # 1. Hospitals, colours, statistics; rows ordered by median charge, ties by hospital ID
  # -------------------------------------------------------------------------------------------------------------
  hosp <- df |> distinct(hospital_id, hospital_name) |> arrange(hospital_id) |> mutate(name = title_case(hospital_name))
  if (anyDuplicated(hosp$hospital_id)) stop("Each hospital_id must have one hospital_name.")
  if (is.null(colours)) colours <- if (nrow(hosp) <= 12) OWID_COLOURS[seq_len(nrow(hosp))] else colorRampPalette(OWID_COLOURS)(nrow(hosp))
  COLOURS <- setNames(colours, hosp$hospital_id)                          # colours follow hospital ID, not rank
  df <- df |> mutate(hid = factor(as.character(hospital_id), levels = hosp$hospital_id))
  stats <- box_stats(df) |> arrange(median, as.numeric(as.character(hid)))
  ORDER <- as.character(stats$hid)
  hosp <- hosp[match(ORDER, hosp$hospital_id), ]

  if (is.null(subtitle)) subtitle <- paste(strwrap(paste0(
    sprintf("Negotiated charge for each payer plan at %d hospital%s (%s rates). Half of all rates fall below %s",
            length(ORDER), if (length(ORDER) == 1) "" else "s", format(nrow(df), big.mark = ","), dollars(median(df$charge))),
    if (length(ORDER) > 1) sprintf("; hospital medians run from %s to %s.", dollars(min(stats$median)), dollars(max(stats$median))) else "."),
    135), collapse = "\n")

  # -------------------------------------------------------------------------------------------------------------
  # 2. Layout on a 1200 × 900 px canvas (y down)
  # -------------------------------------------------------------------------------------------------------------
  W <- 1200; H <- 900; LEFT <- 84; RIGHT <- 880; TOP <- 172; BOTTOM <- 790
  SANS <- "Lato"; SERIF <- "Playfair Display"
  INK <- "#5b5b5b"; INK_DARK <- "#4e4e4e"; GRID <- "#dddddd"
  px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt

  x_ticks <- pretty(c(0, max(df$charge)), n = 6)
  XMIN <- 0; XMAX <- if (is.null(x_max)) max(x_ticks) else x_max
  x_ticks <- x_ticks[x_ticks <= XMAX]
  xs <- function(v) LEFT + (v - XMIN) / (XMAX - XMIN) * (RIGHT - LEFT)

  step <- (BOTTOM - TOP) / (length(ORDER) + 0.04)                         # band layout = d3.scaleBand, paddingOuter 0.02
  yc <- setNames(TOP + 0.02 * step + step * (seq_along(ORDER) - 0.5), ORDER)
  BW <- min(40, 0.65 * step); half <- BW / 2
  cap <- min(7, half * 0.35)
  id_size <- min(13, step * 0.6)
  if (is.null(value_labels)) value_labels <- step >= 45
  jitter <- function(id) ((id * 2654435761) %% 4294967296 / 4294967296 - 0.5) * BW * 0.8   # same formula as the D3 version

  st <- stats |> mutate(cy = yc[ORDER], col = COLOURS[ORDER])
  pts <- df |> mutate(x = xs(charge), y = yc[as.character(hid)] + jitter(row), col = COLOURS[as.character(hid)])

  # Value labels: median, q1, q3 in the gap under the box; whisker ends beside the caps. Under the box a label is
  # dropped if it would sit within 52 px of one already kept (median first); a whisker label is dropped if it would
  # run past the plot edges
  labels <- st |>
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
  if (!value_labels) labels <- labels[0, ]

  # Legend: swatch, hospital ID, hospital name (wrapped), in chart order; scaled down to fit between TOP and BOTTOM
  wrap <- function(s, width = 36) vapply(s, function(x) paste(strwrap(x, width), collapse = "\n"), "")
  legend <- hosp |>
    mutate(id = as.character(hospital_id), label = wrap(name), lines = lengths(regmatches(label, gregexpr("\n", label))) + 1,
           h = lines * 14 + 7)
  k <- min(1, (BOTTOM - TOP - 22) / sum(legend$h))
  legend <- legend |> mutate(h = h * k, y = TOP + 22 + cumsum(lag(h, default = 0)), col = COLOURS[id])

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
    geom_label(data = labels, aes(x, y, label = text, hjust = hjust, vjust = vjust), size = px(10), family = SANS, colour = "#333333",
               fill = alpha("white", 0.8), label.size = 0, label.r = unit(0, "pt"), label.padding = unit(0.6, "pt")) +
    # title, subtitle, footer (left-aligned, OWID style)
    annotate("text", x = 24, y = 42, label = title, hjust = 0, vjust = 0, size = px(23), family = SERIF, colour = INK_DARK) +
    annotate("text", x = 24, y = 60, label = subtitle, hjust = 0, vjust = 1, size = px(14), lineheight = 1.15, family = SANS, colour = INK) +
    annotate("text", x = 24, y = 852, label = footer, hjust = 0, vjust = 1, size = px(11.5), lineheight = 1.2, family = SANS, colour = "#858585") +
    # axes text
    annotate("text", x = xs(x_ticks), y = 806, label = dollars(x_ticks), vjust = 0, size = px(12), family = SANS, colour = "#666666") +
    annotate("text", x = (LEFT + RIGHT) / 2, y = 834, label = "Negotiated charge (US$)", vjust = 0, size = px(12.5), family = SANS, colour = INK) +
    annotate("text", x = LEFT - 10, y = yc, label = ORDER, hjust = 1, vjust = 0.5, size = px(id_size), fontface = "bold", family = SANS, colour = INK) +
    annotate("text", x = LEFT - 10, y = TOP - 14, label = "Hospital ID", hjust = 1, vjust = 0, size = px(12.5), family = SANS, colour = INK) +
    # legend: hospital ID -> hospital name
    annotate("text", x = 905, y = TOP - 14, label = "Hospital", hjust = 0, vjust = 0, size = px(12.5), fontface = "bold", family = SANS, colour = INK) +
    geom_rect(data = legend, aes(xmin = 905, xmax = 905 + 12 * k, ymin = y, ymax = y + 12 * k, fill = I(col), colour = I(col)), alpha = 0.6, linewidth = lw(1.2)) +
    geom_text(data = legend, aes(925, y + 6 * k, label = id, colour = I(col)), hjust = 0, vjust = 0.5, size = px(12 * k), fontface = "bold", family = SANS) +
    geom_text(data = legend, aes(948, y, label = label), hjust = 0, vjust = 1, size = px(12 * k), lineheight = 1.05, family = SANS, colour = INK) +
    scale_y_reverse() +
    coord_fixed(xlim = c(0, W), ylim = c(H, 0), expand = FALSE, clip = "on") +
    theme_void() +
    theme(plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(0, 0, 0, 0))

  svglite(file, width = W / 72, height = H / 72, fix_text_size = FALSE); print(p); invisible(dev.off())
  svg <- readLines(file, warn = FALSE)
  svg <- sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg)
  # svglite swaps a font it cannot find (Playfair Display) for a fallback; restore the OWID families with web fallbacks
  svg <- gsub("font-family: \"?(Playfair Display|Inter|Georgia)\"?;", "font-family: &quot;Playfair Display&quot;, Georgia, serif;", svg)
  svg <- gsub("font-family: \"?Lato\"?;", "font-family: Lato, &quot;Helvetica Neue&quot;, Arial, sans-serif;", svg)
  writeLines(svg, file)
  invisible(stats)
}
