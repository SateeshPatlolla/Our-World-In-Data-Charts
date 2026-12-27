# One distribution panel in the style of the age-of-onset chart, as a reusable function.
# Works in ordinary data units (no pixel canvas), so it can be used with any x / density data.
#
# Use it from a notebook or script with:
#   source("distribution_panel.R")              # from notebooks/  (or "notebooks/distribution_panel.R" from the project root)
#   d <- density(my_values)                     # raw values -> a smooth curve
#   distribution_panel(data.frame(x = d$x, y = d$y), "My title", median = median(my_values), x_label = "Days", unit = " days")
# The packages come from the project's renv library, which the root .Rprofile activates. A notebook that runs with
# notebooks/ as its working directory (e.g. when knitting) needs renv::load("..") in its first chunk.
# Running this file directly (Rscript notebooks/distribution_panel.R, from the project root) draws two example panels.

suppressPackageStartupMessages({ library(ggplot2); library(ggtext) })

# curve:  data frame with columns x (e.g. age) and y (density), sorted by x
# peak:   x of the peak dot (default: where y is highest)
# peak_label: number printed above the dot (default: peak rounded)
# median: x of the triangle (default: where the area under the curve reaches half)
# ymax:   top of the vertical scale. Pass the same value to every panel so heights can be compared.
distribution_panel <- function(curve, title, colour = "#4c6a9c", peak = NULL, peak_label = NULL, median = NULL,
                               ymax = max(curve$y) * 1.25, breaks = pretty(curve$x), x_label = NULL, unit = "") {
  if (is.null(peak)) peak <- curve$x[which.max(curve$y)]
  if (is.null(median)) {                                    # cumulative area (trapezoids) -> x where it reaches 50%
    area <- c(0, cumsum(diff(curve$x) * (head(curve$y, -1) + tail(curve$y, -1)) / 2))
    median <- approx(area / max(area), curve$x, 0.5, ties = mean)$y
  }
  if (is.null(peak_label)) peak_label <- round(peak)
  peak_y <- approx(curve$x, curve$y, peak)$y               # the dot sits ON the curve
  tri_h <- ymax * 0.04; tri_w <- diff(range(curve$x)) * 0.012
  breaks <- breaks[abs(breaks - median) >= diff(range(breaks)) * 0.08]   # free the median label's spot

  ggplot(curve, aes(x, y)) +
    geom_area(fill = colour, alpha = 0.16) +                                          # 2. shaded area
    geom_line(colour = colour, linewidth = 1.2, lineend = "round") +                  # 3. curve on top
    geom_hline(yintercept = 0, colour = "#999999", linewidth = 0.5) +                 # 4. baseline
    annotate("polygon", x = median + c(-tri_w, 0, tri_w), y = c(0, tri_h, 0), fill = colour) +   # 5. median triangle
    annotate("segment", x = peak, xend = peak, y = peak_y, yend = 0,                  # 6. peak drop line,
             colour = colour, linetype = "22", linewidth = 0.4) +
    annotate("point", x = peak, y = peak_y, shape = 21, size = 2.6, stroke = 0.8,     #    white-ringed dot
             fill = colour, colour = "white") +
    annotate("text", x = peak, y = peak_y, label = paste0(peak_label, unit),         #    and label above it
             vjust = -1.2, colour = colour, size = 3.6) +
    scale_x_continuous(breaks = c(breaks, median),                                    # median joins the tick row,
                       labels = c(breaks, sprintf("<b style='color:%s'>%s</b>", colour, round(median))),  # bold, in colour
                       expand = expansion(mult = 0.02)) +
    scale_y_continuous(limits = c(0, ymax), expand = c(0, 0)) +
    labs(title = title, x = x_label, y = NULL) +
    theme_void(base_family = "Lato") +
    theme(axis.text.x = element_markdown(colour = "#666666", margin = margin(t = 4)),
          axis.title.x = element_text(colour = "#666666", size = 10, margin = margin(t = 6)),
          plot.title = element_text(face = "bold", colour = "#5b5b5b", size = 12, margin = margin(b = 8)),
          plot.margin = margin(10, 12, 10, 12))
}

# ---- example: one panel from the age-of-onset data, then a made-up dataset ----
if (sys.nframe() == 0) {
  csv <- if (file.exists("data/age_of_onset_curves.csv")) "data/age_of_onset_curves.csv" else "../data/age_of_onset_curves.csv"
  curves <- read.csv(csv)
  d <- subset(curves, disorder == "Depression"); curve <- data.frame(x = d$age, y = d$density)
  p1 <- distribution_panel(curve, "Depression", peak = 19.42, peak_label = 20, median = 30, ymax = 0.12,
                           breaks = c(10, 20, 30, 40, 50), x_label = "Age at onset", unit = " years")

  set.seed(1); wait <- c(rlnorm(800, log(12), 0.5), rnorm(200, 45, 6))   # e.g. patient wait times in days
  dens <- density(wait, from = 0, to = 80); curve2 <- data.frame(x = dens$x, y = dens$y)
  p2 <- distribution_panel(curve2, "Days from referral to treatment", colour = "#883039",
                           median = median(wait), x_label = "Days", unit = " days")   # median from the raw data

  out <- Sys.getenv("OUT", tempdir())                                     # set OUT=<folder> to keep the PNGs
  ggsave(file.path(out, "panel_depression.png"), p1, width = 4, height = 2.6, dpi = 150, bg = "white")
  ggsave(file.path(out, "panel_waits.png"), p2, width = 4, height = 2.6, dpi = 150, bg = "white")
  message("wrote example panels to ", out)
}
