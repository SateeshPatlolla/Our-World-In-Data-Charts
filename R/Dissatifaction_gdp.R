# Dissatisfaction with standard of living vs GDP per capita (Our World in Data, Max Roser) — ggplot2 rebuild, written to SVG.
#
# Input: dissatisfaction_vs_gdp.csv — one row per country
#   gdp_per_capita     GDP per capita, PPP-adjusted, 2011 international-$ (World Bank)
#   dissatisfied_pct   share answering 'dissatisfied' about their standard of living (Gallup World Poll)
#   label_dx, label_dy where the original places the label: its left edge / baseline relative to the point, in px
#   Values were read off the published chart; points with an empty country name are not labelled on the original.
#
# Drawn on a 1500 × 1050 px canvas (y down) with the same coordinates as the D3 version.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(ggtext); library(svglite) })

df <- read.csv("data/dissatisfaction_vs_gdp.csv", na.strings = "")

W <- 1500; H <- 1050
SERIF <- "Liberation Serif"; SANS <- "Liberation Sans"
RED <- "#be1522"; GREY <- "#6d6d6d"; GRID <- "#dddddd"; LINK <- "#3c4ba6"
px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt
xs <- function(v) 99 + v / 10000 * 146
ys <- function(v) 924.5 - v / 80 * (924.5 - 117.75)

pts <- df |> mutate(x = xs(gdp_per_capita), y = ys(dissatisfied_pct))
labs <- pts |> filter(!is.na(country)) |> mutate(lx = x + label_dx, ly = y + label_dy)
# asterisk marker: three strokes through the point (vertical + two diagonals)
spokes <- bind_rows(lapply(seq_len(nrow(pts)), function(i) data.frame(
  x = pts$x[i] + c(0, -4, -4), y = pts$y[i] + c(-4.6, -2.3, 2.3),
  xend = pts$x[i] + c(0, 4, 4), yend = pts$y[i] + c(4.6, 2.3, -2.3))))

txt <- function(x, y, label, size, colour, family = SANS, hjust = 0, angle = 0, vjust = 0)
  annotate("text", x = x, y = y, label = label, size = px(size), family = family, colour = colour, hjust = hjust, vjust = vjust, angle = angle)
rich <- function(x, y, label, size, hjust = 0)
  annotate("richtext", x = x, y = y, label = label, size = px(size), family = SANS, colour = GREY, hjust = hjust, vjust = 0,
           fill = NA, label.colour = NA, label.padding = unit(0, "pt"), label.margin = unit(0, "pt"))
xt <- seq(0, 90000, 10000)
xlab <- ifelse(xt == 0, "$0", ifelse(xt == 10000, "$10,000", paste0("$ ", format(xt, big.mark = ",", trim = TRUE))))

p <- ggplot() +
  # grid
  annotate("segment", x = 99, xend = 1487, y = ys(seq(10, 80, 10)), yend = ys(seq(10, 80, 10)), colour = GRID, linewidth = lw(1), linetype = "43") +
  annotate("segment", x = xs(seq(5000, 95000, 5000)), xend = xs(seq(5000, 95000, 5000)), y = 117.75, yend = 924.5, colour = GRID, linewidth = lw(1), linetype = "43") +
  annotate("segment", x = 99.5, xend = 99.5, y = 117.75, yend = 924.5, colour = "#cccccc", linewidth = lw(1)) +
  annotate("segment", x = 99, xend = 1487, y = 924.5, yend = 924.5, colour = "#555555", linewidth = lw(1)) +
  # axes text
  txt(95, ys(seq(0, 80, 10)), paste0(seq(0, 80, 10), "%"), 21, "#8a8a8a", hjust = 1, vjust = 0.5) +
  txt(xs(xt) + ifelse(xt == 0, 6, 2), 946, xlab, 17.3, "#8a8a8a", hjust = 0.5) +
  txt(41, 488, "Share reporting to be dissatisfied with standard of living", 19.5, "#555555", hjust = 0.5, angle = 90) +
  txt(837, 968, "GDP per capita", 21.5, "#444444", hjust = 0.5) +
  txt(837, 989.5, "(PPP-adjusted in 2011 international-$)", 17.3, "#444444", hjust = 0.5) +
  # labels, then asterisks on top
  geom_text(data = labs, aes(lx, ly, label = country), hjust = 0, vjust = 0, size = px(12.4), family = SANS, colour = "#3a3a3a") +
  geom_segment(data = spokes, aes(x = x, y = y, xend = xend, yend = yend), colour = RED, linewidth = lw(2.1), lineend = "round") +
  # header
  txt(11, 38, "Dissatisfaction with standard of living vs GDP per capita", 36.5, "#3b3b3b", family = SERIF) +
  txt(12, 65.5 + c(0, 28.2), c("Shown on the y-axis is the share that answered \u2018dissatisfied\u2019 to the question \u201cAre you satisfied or dissatisfied with your",
                               "standard of living, all the things you can buy and do?\u201d."), 21.6, GREY, family = SERIF) +
  # footer
  txt(11, 1026.5, "Data source: GDP per capita data from the World Bank; survey data on the satisfaction with living standards from the Gallup World Poll.", 16.6, GREY) +
  rich(11, 1047.5, sprintf("The visualization is available at <span style='color:%s'>OurWorldinData.org</span> where you find more visualizations and research on global development.", LINK), 16.6) +
  rich(1494, 1047.5, sprintf("Licensed under <span style='color:%s'>CC-BY-SA</span> by the author Max Roser.", LINK), 16.6, hjust = 1) +
  scale_y_reverse() +
  coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE, clip = "on") +
  theme_void() +
  theme(plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/dissatisfaction-vs-gdp-per-capita_ggplot.svg"
svglite(out, width = W / 72, height = H / 72); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)