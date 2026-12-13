# Suicide rates tend to be higher among men than women
# ggplot2 rebuild of the Our World in Data scatter plot, written to SVG with svglite.
#
# Data: suicide_rates_by_sex.csv — reported suicide deaths per 100,000 (WHO Mortality Database 2024, 2020–2022),
#       one row per country dot, read off the published chart (±0.1 per 100,000). Only the six countries the
#       original labels are named.
# Page: 622 × 596 px pixel canvas, y pointing down; positions are the original's shifted by (−15, −12).

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(ggtext); library(svglite) })

W <- 622; H <- 596; OX <- -15; OY <- -12
INK <- "#2d2e2d"; GREY <- "#5b5b5b"; MUTED <- "#6e6e6e"; LINE <- "#8f8f8f"; RED <- "#a2404c"; TAN <- "#d6b98c"
px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt
# axes calibrated on the original: 0 at x = 82.5 (16.20 px per unit), 0 at y = 480.5 (8.92 px per unit, upwards)
sx <- function(v) 82.5 + v * (568.6 - 82.5) / 30 + OX
sy <- function(v) 480.5 - v * (480.5 - 213) / 30 + OY
ux <- function(p) (p - OX - 82.5) / ((568.6 - 82.5) / 30)
uy <- function(p) (480.5 - (p - OY)) / ((480.5 - 213) / 30)

d <- read.csv("data/suicide_rates_by_sex.csv", na.strings = "") |>
  mutate(named = !is.na(country), x = sx(female_per_100k), y = sy(male_per_100k)) |>
  arrange(named)                                   # highlighted countries drawn on top
at <- function(name) filter(d, country == name)

# line of equal rates, clipped to the plot box (right edge x = 600, top y = 196)
L <- min(ux(600 + OX), uy(196 + OY))
ang <- atan2(sy(0) - sy(1), sx(1) - sx(0)) * 180 / pi            # on-screen angle of y = x
along <- function(v, off) { a <- ang * pi / 180; c(sx(v) + off * sin(a), sy(v) + off * cos(a)) }   # offset perpendicular to the line
m_lab <- along(18.4, -8); f_lab <- along(19.9, 15)

# dots as exact-radius circles (r = 4.6 px)
circle <- function(cx, cy, r = 4.6, n = 28) { t <- seq(0, 2 * pi, length.out = n + 1)[-1]; data.frame(px_x = cx + r * cos(t), px_y = cy + r * sin(t)) }
dot_polys <- bind_rows(lapply(seq_len(nrow(d)), function(i) cbind(circle(d$x[i], d$y[i]), id = i,
  fill = ifelse(d$named[i], RED, TAN), edge = ifelse(d$named[i], "#7a2a35", "#c19e6c"), alpha = ifelse(d$named[i], 0.8, 0.75))))

yt <- seq(0, 30, 5)
labels_named <- bind_rows(
  at("Uruguay") |> transmute(x = x + 10, y = y, label = country, hjust = 0),
  at("Japan")   |> transmute(x = x - 15, y = y + 13, label = country, hjust = 0),
  at("Sweden")  |> transmute(x = x + 10, y = y, label = country, hjust = 0),
  at("Denmark") |> transmute(x = x + 8,  y = y + 14, label = country, hjust = 0))
us <- at("United States"); kr <- at("South Korea")

rt <- function(x, y, label, size, colour = GREY, hjust = 0, vjust = 0, ...)
  annotate("richtext", x = x, y = y, label = label, hjust = hjust, vjust = vjust, size = px(size), family = "Lato", colour = colour,
           fill = NA, label.colour = NA, label.padding = unit(0, "pt"), label.margin = unit(0, "pt"), lineheight = 1.15, ...)

p <- ggplot() +
  # grid, axis, tick labels
  annotate("segment", x = sx(0), xend = 600 + OX, y = sy(yt[-1]), yend = sy(yt[-1]), colour = "#dddddd", linetype = "44", linewidth = lw(1)) +
  annotate("segment", x = sx(0), xend = 600 + OX, y = sy(0), yend = sy(0), colour = "#999999", linewidth = lw(1)) +
  annotate("text", x = 70 + OX, y = sy(yt), label = yt, hjust = 1, vjust = 0.5, size = px(15), family = "Lato", colour = GREY) +
  annotate("text", x = sx(yt), y = 500 + OY, label = yt, hjust = 0.5, vjust = 0, size = px(15), family = "Lato", colour = GREY) +
  annotate("text", x = 47 + OX, y = 179 + OY, label = "Male suicide deaths (per 100,000)", hjust = 0, vjust = 0, size = px(14.5),
           family = "Lato", fontface = "bold", colour = GREY) +
  annotate("text", x = 341 + OX, y = 527 + OY, label = "Female suicide deaths (per 100,000)", hjust = 0.5, vjust = 0, size = px(14.5),
           family = "Lato", fontface = "bold", colour = GREY) +
  # y = x and its labels
  annotate("segment", x = sx(0), y = sy(0), xend = sx(L), yend = sy(L), colour = LINE, linewidth = lw(1.1)) +
  annotate("text", x = m_lab[1], y = m_lab[2], label = "Male suicides are more common", angle = ang, vjust = 0, size = px(13.5),
           family = "Lato", colour = LINE) +
  annotate("text", x = f_lab[1], y = f_lab[2], label = "Female suicides are more common", angle = ang, vjust = 0, size = px(13.5),
           family = "Lato", colour = LINE) +
  annotate("segment", x = c(360, 391) + OX, y = c(297, 340) + OY, xend = c(357, 394) + OX, yend = c(277, 359) + OY,
           colour = LINE, linewidth = lw(1), arrow = arrow(length = unit(4.5, "pt"), type = "open")) +
  annotate("text", x = 600 + OX, y = 397 + OY + c(0, 16.5, 33), hjust = 1, vjust = 0, size = px(13.5), family = "Lato", colour = INK,
           label = c("No dots are on this side of the line:", "there are no countries with reported data",
                     "where female suicides are more common")) +
  # dots
  geom_polygon(data = dot_polys, aes(px_x, px_y, group = id, fill = I(fill), colour = I(edge), alpha = I(alpha)),
               linewidth = lw(0.8)) +
  # highlighted-country labels and annotations
  geom_text(data = labels_named, aes(x, y, label = label, hjust = hjust), vjust = 0.5, size = px(14.5), family = "Lato", colour = RED) +
  rt(191 + OX, 292.5 + OY, "In the <b>US</b>, rates among<br>men are 4-times higher", 14.5, RED) +
  rt(333 + OX, 246 + OY, "In <b>South Korea</b>, rates<br>among men are twice<br>as high as among women", 14.5, RED) +
  annotate("curve", x = 186 + OX, y = 271 + OY, xend = us$x + 3, yend = us$y - 7, curvature = 0.35, colour = "#555555",
           linewidth = lw(1), arrow = arrow(length = unit(4.5, "pt"), type = "open")) +
  annotate("curve", x = 328 + OX, y = 209 + OY, xend = kr$x + 5, yend = kr$y - 6, curvature = 0.35, colour = "#555555",
           linewidth = lw(1), arrow = arrow(length = unit(4.5, "pt"), type = "open")) +
  # header and footer
  annotate("text", x = 47 + OX, y = c(50, 75) + OY, label = c("Suicide rates tend to be higher among", "men than women"),
           hjust = 0, vjust = 0, size = px(25), family = "Playfair Display SemiBold", colour = INK) +
  annotate("text", x = 47 + OX, y = 101 + OY + c(0, 19.5, 39), hjust = 0, vjust = 0, size = px(16.2), family = "Lato", colour = GREY,
           label = c("Reported death rate from suicide per 100,000 people. Suicide deaths",
                     "are underreported in many countries due to social stigma and cultural",
                     "or legal concerns. This can affect comparisons across countries.")) +
  rt(47 + OX, 566 + OY, "<b>Note:</b> Annual estimate for 2020–2022, depending on data availability for each country.", 14, MUTED) +
  rt(47 + OX, 585 + OY, "<b>Data source:</b> WHO Mortality Database (2024)", 14, MUTED) +
  annotate("text", x = 606 + OX, y = 585 + OY, label = "CC BY", hjust = 1, vjust = 0, size = px(14), family = "Lato", colour = MUTED) +
  scale_y_reverse() +
  coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE) +
  theme_void() +
  theme(plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/suicide-rates-men-vs-women_ggplot.svg"
svglite(out, width = W / 72, height = H / 72); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)   # pt -> px page size