# Negotiated charges by hospital: box plots with every negotiated rate as a dot, mean (dashed) and mean ± 1 SD diamond.
# Adapted from revenue_by_salesperson.R, restyled after Our World in Data charts, written to SVG.
#
# Input: negotiated_charges.csv, one row per negotiated rate:
#   row, hospital_name, hospital_id, payer_plan_id, standard_charge_negotiated_dollar
# All box-plot statistics are computed here:
#   quartiles with R's default quantile() (type 7, linear interpolation; identical to d3.quantile in the D3 version),
#   whiskers at the most extreme rates within 1.5 × IQR of the box, everything beyond drawn as a dot only.
#
# Drawn on a 1200 × 900 px canvas (y down) with the same coordinates as the D3 version, so both match.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(tidyr); library(ggplot2); library(svglite) })

# ---------------------------------------------------------------------------------------------------------------
# 1. The dataframe
# ---------------------------------------------------------------------------------------------------------------
df <- read.csv("data/negotiated_charges.csv") |> rename(charge = standard_charge_negotiated_dollar)

# Hospitals ordered by ID; names in title case for the legend
title_case <- function(x) gsub("\\b([A-Za-z])([A-Za-z]*)", "\\U\\1\\L\\2", x, perl = TRUE) |> gsub(pattern = "\\bOf\\b", replacement = "of") |> gsub(pattern = "Unitypoint", replacement = "UnityPoint")
hosp <- df |> distinct(hospital_id, hospital_name) |> arrange(hospital_id) |> mutate(name = title_case(hospital_name))
ORDER <- as.character(hosp$hospital_id)

# Our World in Data categorical palette (first 12 colours, in OWID order)
OWID <- c("#6D3E91", "#C05917", "#58AC8C", "#286BBB", "#883039", "#BC8E5A",
          "#00295B", "#C15065", "#18470F", "#9A5129", "#E56E5A", "#A2559C")
COLOURS <- setNames(OWID[seq_along(ORDER)], ORDER)
df <- df |> mutate(hid = factor(as.character(hospital_id), levels = ORDER))

# ---------------------------------------------------------------------------------------------------------------
# 2. Box-plot statistics per hospital
# ---------------------------------------------------------------------------------------------------------------
stats <- df |>
  group_by(hid) |>
  summarise(n = n(),
            q1 = quantile(charge, 0.25), median = median(charge), q3 = quantile(charge, 0.75),
            iqr = q3 - q1,
            lo = min(charge[charge >= q1 - 1.5 * iqr]), hi = max(charge[charge <= q3 + 1.5 * iqr]),
            mean = mean(charge), sd = sd(charge),
            n_outliers = sum(charge < q1 - 1.5 * iqr | charge > q3 + 1.5 * iqr),
            n_under_200 = sum(charge < 200), .groups = "drop")
print(stats, width = Inf)

# ---------------------------------------------------------------------------------------------------------------
# 3. Chart on a pixel canvas
# ---------------------------------------------------------------------------------------------------------------
W <- 1200; H <- 900; LEFT <- 84; RIGHT <- 880; TOP <- 172; BOTTOM <- 790
YMIN <- 0; YMAX <- 31000
SANS <- "Lato"; SERIF <- "Playfair Display"
INK <- "#5b5b5b"; INK_DARK <- "#4e4e4e"; GRID <- "#dddddd"
px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt
step <- (RIGHT - LEFT) / (length(ORDER) + 0.04)                         # band layout = d3.scaleBand, paddingOuter 0.02
xc <- setNames(LEFT + 0.02 * step + step * (seq_along(ORDER) - 0.5), ORDER)
ys <- function(v) BOTTOM - (v - YMIN) / (YMAX - YMIN) * (BOTTOM - TOP)
BW <- 40; half <- BW / 2
jitter <- function(id) ((id * 2654435761) %% 4294967296 / 4294967296 - 0.5) * BW * 0.8   # same formula as the D3 version
dollars <- function(v) paste0("$", formatC(round(v), format = "d", big.mark = ","))

st <- stats |> mutate(cx = xc[as.character(hid)], col = COLOURS[as.character(hid)])
pts <- df |> mutate(x = xc[as.character(hid)] + jitter(row), y = ys(charge), col = COLOURS[as.character(hid)])
diamonds <- st |> rowwise() |>
  reframe(hid, col, x = cx + c(0, half, 0, -half), y = ys(c(mean + sd, mean, mean - sd, mean)))

# Value labels: median, whisker ends, then box edges; a label is dropped if it would sit within 14 px of one already kept,
# or if it would run into the hospital-ID labels under the baseline
OFFSET <- c(median = 13, hi = -5, lo = 14, q3 = 12, q1 = -4)              # baseline offset from the value's y
labels <- st |>
  transmute(hid, cx, median, hi, lo, q3, q1) |>
  pivot_longer(c(median, hi, lo, q3, q1), names_to = "stat", values_to = "v") |>
  mutate(y = ys(v) + OFFSET[stat], text = dollars(v)) |>
  group_by(hid) |>
  group_modify(function(g, key) {
    keep <- logical(nrow(g))
    for (i in seq_len(nrow(g))) keep[i] <- g$y[i] <= BOTTOM + 4 && all(abs(g$y[i] - g$y[keep]) >= 14)
    g[keep, ]
  }) |> ungroup()

# Legend: swatch, hospital ID, hospital name (wrapped)
wrap <- function(s, width = 36) vapply(s, function(x) paste(strwrap(x, width), collapse = "\n"), "")
legend <- hosp |>
  mutate(id = as.character(hospital_id), label = wrap(name), lines = lengths(regmatches(label, gregexpr("\n", label))) + 1,
         h = lines * 14 + 7, y = TOP + 22 + cumsum(lag(h, default = 0)), col = COLOURS[id])
y_ticks <- seq(0, 30000, 5000)

TITLE <- "Broadlawns negotiates the highest rates; University of Iowa sites span the widest range"
SUBTITLE <- paste(
  "Negotiated charge for each payer plan at 12 Iowa hospitals (221 rates). Half of all rates fall below $11,432, but hospital medians",
  "run from about $8,500 at Grinnell (5) to $17,700 at Broadlawns (2). The three University of Iowa entities (11, 17, 18) post identical",
  "rates for each payer, from $5,461 to $29,279. Nine Central Iowa (3) rates fall under $200, which suggests a percentage or per-unit",
  "rate rather than a dollar amount.", sep = "\n")
FOOTER <- paste(
  "Data source: Hospital price transparency machine-readable files. Rates rounded to whole dollars.",
  "Box = interquartile range, solid line = median, dashed line = mean, dashed diamond = mean ± 1 SD; whiskers reach the furthest rate within 1.5 × IQR.",
  sep = "\n")

p <- ggplot() +
  # OWID-style dashed horizontal grid + baseline
  annotate("segment", x = LEFT, xend = RIGHT, y = ys(y_ticks[-1]), yend = ys(y_ticks[-1]), colour = GRID, linewidth = lw(1), linetype = "44") +
  annotate("segment", x = LEFT, xend = RIGHT, y = ys(0), yend = ys(0), colour = "#999999", linewidth = lw(1)) +
  # whiskers + caps
  geom_segment(data = st, aes(x = cx, xend = cx, y = ys(hi), yend = ys(q3), colour = I(col)), linewidth = lw(2)) +
  geom_segment(data = st, aes(x = cx, xend = cx, y = ys(q1), yend = ys(lo), colour = I(col)), linewidth = lw(2)) +
  geom_segment(data = st, aes(x = cx - 7, xend = cx + 7, y = ys(hi), yend = ys(hi), colour = I(col)), linewidth = lw(2)) +
  geom_segment(data = st, aes(x = cx - 7, xend = cx + 7, y = ys(lo), yend = ys(lo), colour = I(col)), linewidth = lw(2)) +
  # IQR box + median
  geom_rect(data = st, aes(xmin = cx - half, xmax = cx + half, ymin = ys(q3), ymax = ys(q1), fill = I(col), colour = I(col)),
            alpha = 0.35, linewidth = lw(1.6)) +
  geom_segment(data = st, aes(x = cx - half, xend = cx + half, y = ys(median), yend = ys(median), colour = I(col)), linewidth = lw(2)) +
  # mean (dashed) + mean ± SD diamond
  geom_segment(data = st, aes(x = cx - half, xend = cx + half, y = ys(mean), yend = ys(mean), colour = I(col)), linewidth = lw(1.5), linetype = "32") +
  geom_polygon(data = diamonds, aes(x, y, group = hid, colour = I(col)), fill = NA, linewidth = lw(1.5), linetype = "32") +
  # one dot per negotiated rate (size 2.96 -> radius 3.2 px, as in the D3 version)
  geom_point(data = pts, aes(x, y, colour = I(col)), size = 2.96, shape = 16, alpha = 0.75, stroke = 0) +
  # value labels (on top of the dots)
  geom_label(data = labels, aes(cx, y, label = text), size = px(10), vjust = 0, family = SANS, colour = "#333333",
             fill = alpha("white", 0.8), label.size = 0, label.r = unit(0, "pt"), label.padding = unit(0.6, "pt")) +
  # title, subtitle, footer (left-aligned, OWID style)
  annotate("text", x = 24, y = 42, label = TITLE, hjust = 0, vjust = 0, size = px(23), family = SERIF, colour = INK_DARK) +
  annotate("text", x = 24, y = 60, label = SUBTITLE, hjust = 0, vjust = 1, size = px(14), lineheight = 1.15, family = SANS, colour = INK) +
  annotate("text", x = 24, y = 852, label = FOOTER, hjust = 0, vjust = 1, size = px(11.5), lineheight = 1.2, family = SANS, colour = "#858585") +
  # axes text
  annotate("text", x = LEFT - 8, y = ys(y_ticks), label = dollars(y_ticks), hjust = 1, vjust = 0.5, size = px(12), family = SANS, colour = "#666666") +
  annotate("text", x = LEFT, y = TOP - 14, label = "Negotiated charge (US$)", hjust = 0, vjust = 0, size = px(12.5), family = SANS, colour = INK) +
  annotate("text", x = xc, y = 810, label = ORDER, vjust = 0, size = px(13), fontface = "bold", family = SANS, colour = INK) +
  annotate("text", x = (LEFT + RIGHT) / 2, y = 834, label = "Hospital ID", vjust = 0, size = px(12.5), family = SANS, colour = INK) +
  # legend: hospital ID -> hospital name
  annotate("text", x = 905, y = TOP - 14, label = "Hospital", hjust = 0, vjust = 0, size = px(12.5), fontface = "bold", family = SANS, colour = INK) +
  geom_rect(data = legend, aes(xmin = 905, xmax = 917, ymin = y, ymax = y + 12, fill = I(col), colour = I(col)), alpha = 0.6, linewidth = lw(1.2)) +
  geom_text(data = legend, aes(925, y + 6, label = id, colour = I(col)), hjust = 0, vjust = 0.5, size = px(12), fontface = "bold", family = SANS) +
  geom_text(data = legend, aes(948, y, label = label), hjust = 0, vjust = 1, size = px(12), lineheight = 1.05, family = SANS, colour = INK) +
  scale_y_reverse() +
  coord_fixed(xlim = c(0, W), ylim = c(H, 0), expand = FALSE, clip = "on") +
  theme_void() +
  theme(plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/negotiated-charges-by-hospital_ggplot.svg"
svglite(out, width = W / 72, height = H / 72, fix_text_size = FALSE); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
svg <- sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg)
# svglite swaps a font it cannot find (Playfair Display) for a fallback; restore the OWID families with web fallbacks
svg <- gsub("font-family: \"?(Playfair Display|Inter|Georgia)\"?;", "font-family: &quot;Playfair Display&quot;, Georgia, serif;", svg)
svg <- gsub("font-family: \"?Lato\"?;", "font-family: Lato, &quot;Helvetica Neue&quot;, Arial, sans-serif;", svg)
writeLines(svg, out)