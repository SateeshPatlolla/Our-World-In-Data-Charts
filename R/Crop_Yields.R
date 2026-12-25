# How could climate change affect global crop yields? (Our World in Data, Hannah Ritchie) — ggplot2 rebuild, written to SVG.
#
# Inputs:
#   crop_models.csv  crop, scenario (RCP2.6 / RCP8.5), model (1–12), yield_change_pct, visible_in_source
#                    one dot per crop model, read off the published chart; visible_in_source = FALSE marks dots hidden
#                    under a mean bar or another dot in the source, inferred so that the group mean holds
#   crop_means.csv   crop, scenario, mean_pct (as published: Jägermeyr et al. 2021), label, label_dx, label_dy
#
# Drawn on a 1201 × 770 px canvas (y down) with the same coordinates as the D3 version.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(ggtext); library(svglite) })

models <- read.csv("data/crop_models.csv"); means <- read.csv("data/crop_means.csv")
W <- 1201; H <- 770
CROPS <- c("Maize", "Wheat", "Soybean", "Rice"); PANEL_X <- c(127, 392, 656.5, 922); PANEL_W <- 236
COL_DX <- c("RCP2.6" = 65.5, "RCP8.5" = 184.5)
DOT <- c("RCP2.6" = "#3b6c8c", "RCP8.5" = "#8f3d41"); LINE <- c("RCP2.6" = "#6388a2", "RCP8.5" = "#a8676a")
TXT <- c("RCP2.6" = "#2579a7", "RCP8.5" = "#8b3a40")
BG <- "#f9f8f3"; INK <- "#333333"; TEXT <- "#585a5b"; NOTE <- "#87888c"
SANS <- "Lato"; SERIF <- "Playfair Display"
px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt
ys <- function(v) 430.25 - v * (652.9 - 207.6) / 120           # 0% at 430.25; 3.7108 px per percentage point
col_x <- function(crop, sc) PANEL_X[match(crop, CROPS)] + COL_DX[sc]

# ---- dots: nudge overlapping ones sideways, alternating (same rule as the D3 version) ----
placed <- models |> group_by(crop, scenario) |> arrange(desc(yield_change_pct), .by_group = TRUE) |>
  group_modify(function(g, key) {
    cy <- ys(g$yield_change_pct); dx <- numeric(nrow(g))
    for (i in seq_len(nrow(g))) { k <- 0; d <- 0
      while (i > 1 && any(sqrt((dx[1:(i - 1)] - d)^2 + (cy[1:(i - 1)] - cy[i])^2) < 3.6)) { k <- k + 1; d <- ifelse(k %% 2 == 1, 1, -1) * ceiling(k / 2) * 2.4 }
      dx[i] <- d }
    g$cy <- cy; g$cx <- col_x(key$crop, key$scenario) + dx; g }) |> ungroup()
ranges <- models |> group_by(crop, scenario) |> summarise(lo = min(yield_change_pct), hi = max(yield_change_pct), .groups = "drop") |>
  mutate(x = col_x(crop, scenario))
means <- means |> mutate(x = col_x(crop, scenario), y = ys(mean_pct))

circles <- function(df, r = 3.1, n = 20) { t <- seq(0, 2 * pi, length.out = n + 1)[-1]
  data.frame(id = rep(seq_len(nrow(df)), each = n), x = rep(df$cx, each = n) + r * cos(t), y = rep(df$cy, each = n) + r * sin(t),
             col = rep(DOT[df$scenario], each = n)) }

txt <- function(x, y, label, size, colour = INK, fontface = "plain", hjust = 0, vjust = 0, family = SANS, angle = 0)
  annotate("text", x = x, y = y, label = label, size = px(size), colour = colour, fontface = fontface, hjust = hjust, vjust = vjust, family = family, angle = angle)
note <- function(x, y, lines, colour = INK, size = 12.6) txt(x, y + (seq_along(lines) - 1) * 12.6, lines, size, colour)
low <- placed |> filter(crop == "Soybean", scenario == "RCP8.5") |> slice_max(cy, n = 1)
bz <- with(list(t = seq(0, 1, length.out = 30)), data.frame(
  x = (1 - t)^3 * 808 + 3 * (1 - t)^2 * t * 816 + 3 * (1 - t) * t^2 * 824 + t^3 * (low$cx - 5),
  y = (1 - t)^3 * 661 + 3 * (1 - t)^2 * t * 668 + 3 * (1 - t) * t^2 * 668 + t^3 * low$cy))

p <- ggplot() +
  # panels + axis
  annotate("rect", xmin = PANEL_X, xmax = PANEL_X + PANEL_W, ymin = 161, ymax = 679, fill = "white", colour = INK, linewidth = lw(0.8)) +
  txt(PANEL_X + PANEL_W / 2, 186, CROPS, 21.5, INK, "bold", hjust = 0.5) +
  annotate("segment", x = 109.5, xend = 109.5, y = ys(60), yend = ys(-60) + 3, colour = INK, linewidth = lw(1.6)) +
  txt(ifelse(seq(-60, 60, 20) < 0, 97, 95), ys(seq(-60, 60, 20)), paste0(seq(-60, 60, 20), "%"), 16.5, INK, hjust = 1, vjust = 0.5) +
  txt(33, ys(0) - 7, "Change in yield (%)", 16.5, INK, "bold", hjust = 0.5, vjust = 0.5, angle = 90) +
  annotate("segment", x = 109.5, xend = 1162, y = ys(0), yend = ys(0), colour = INK, linewidth = lw(1.6)) +
  # ranges, dots, mean bars, labels
  geom_segment(data = ranges, aes(x = x, xend = x, y = ys(hi), yend = ys(lo), colour = I(LINE[scenario])), linewidth = lw(1.1)) +
  geom_polygon(data = circles(placed), aes(x, y, group = id, fill = I(col))) +
  geom_rect(data = means, aes(xmin = x - 38.75, xmax = x + 38.75, ymin = y - 3.7, ymax = y + 3.7, fill = I(DOT[scenario]))) +
  geom_text(data = means, aes(x + label_dx, y + label_dy, label = label, colour = I(DOT[scenario])), size = px(22), fontface = "bold",
            family = SANS, vjust = 0.5) +
  # annotations
  note(135.5, 595, c("Maize would see yield declines,", "from 6.4% under low warming", "to 24% in an extreme case.")) +
  note(400, 268.5, c("Wheat yields increase due", "to CO\u2082 fertilization, which", "more than offsets negative", "temperature effects.")) +
  note(661.5, 243.5, c("Uncertainties are too large to draw", "clear conclusions globally, but the models", "show robust results in specific regions.")) +
  note(930, 291.5, c("Rice yields see marginal changes", "as temperature impacts are largely", "offset by CO\u2082 fertilization.")) +
  note(743, 647.5, c("Each dot is one", "crop model"), TXT[["RCP8.5"]], 13) +
  annotate("path", x = bz$x, y = bz$y, colour = TXT[["RCP8.5"]], linewidth = lw(0.9)) +
  annotate("path", x = low$cx - c(10, 4.5, 10), y = low$cy + c(-3, 0, 3), colour = TXT[["RCP8.5"]], linewidth = lw(0.9)) +
  # header
  txt(14, 45, "How could climate change affect global crop yields?", 36.5, "#2d2d2d", family = SERIF) +
  txt(14, 73.5, "The modeled impact of climate change on global crop yields in two scenarios:", 19.2, TEXT) +
  annotate("richtext", x = 14, y = 95, label = sprintf("<span style='color:%s'>RCP2.6  \u2014 in blue \u2014 a low warming scenario</span>, and <span style='color:%s'>RCP8.5 \u2014 an extreme (and unrealistic) scenario in red.</span>", TXT[["RCP2.6"]], TXT[["RCP8.5"]]),
           size = px(19.2), family = SANS, colour = TEXT, hjust = 0, vjust = 0, fill = NA, label.colour = NA, label.padding = unit(0, "pt"), label.margin = unit(0, "pt")) +
  txt(14, 116, "Our current emissions pathway is between these two scenarios. Temperature and carbon fertilization effects are included.", 19.2, TEXT) +
  txt(14, 137.5, "Each dot is one individual crop model; the thick solid line is the mean across the 12 crop models.", 19.2, TEXT) +
  # footer
  annotate("richtext", x = 14, y = 729, label = "<b>Source:</b> Adapted from Jonas J\u00e4germeyr et al. (2021). Climate impacts on global agriculture emerge earlier in new generation of climate and crop models.",
           size = px(14), family = SANS, colour = NOTE, hjust = 0, vjust = 0, fill = NA, label.colour = NA, label.padding = unit(0, "pt"), label.margin = unit(0, "pt")) +
  txt(16, 749, "OurWorldinData.org \u2014 Research and data to make progress against the world\u2019s largest problems.", 14, NOTE) +
  txt(1190, 749, "Licensed under CC-BY by the author Hannah Ritchie.", 14, NOTE, hjust = 1) +
  scale_y_reverse() +
  coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE, clip = "on") +
  theme_void() +
  theme(plot.background = element_rect(fill = BG, colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/climate-change-crop-yields_ggplot.svg"
svglite(out, width = W / 72, height = H / 72, bg = BG); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)