# Country with highest female life expectancy, 1840–2023
# ggplot2 rebuild of the Our World in Data chart, written to SVG with svglite.
#
# Data: female_life_expectancy_record.csv — for each year, the record female life expectancy at birth and the
#       country holding it (Human Mortality Database 2024; UN WPP 2024), read off the published chart
#       (±0.2 years; 2023 = Hong Kong 88.1 as stated in the chart).
# Page: drawn in the original's coordinates, 622 × 430 px with y pointing down (shifted by (−15, −8)),
#       and written at 1.5× so it is legible.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(ggtext); library(svglite) })

W <- 622; H <- 430; OX <- -15; OY <- -8; DISPLAY <- 1.5
INK <- "#2d2e2d"; GREY <- "#5b5b5b"; MUTED <- "#767676"; NOTE <- "#8c8c8c"
countries <- c("Australia" = "#55ac8e", "Denmark" = "#f6c021", "Hong Kong" = "#4c699d", "Iceland" = "#e46e5b",
               "Japan" = "#38aaba", "Netherlands" = "#882e38", "Norway" = "#18460a", "Sweden" = "#cc0b64")
px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt
# axes calibrated on the original: 1860 at x = 124 (2.4357 px per year); 50 years at y = 321.5 (6.5167 px per year)
sx <- function(yr) 124 + (yr - 1860) * 2.4357 + OX
sy <- function(le) 321.5 - (le - 50) * 6.5167 + OY

d <- read.csv("data/female_life_expectancy_record.csv") |> mutate(x = sx(year), y = sy(life_expectancy))
last <- filter(d, year == 2023); au <- filter(d, year == 1921)

circle <- function(cx, cy, r = 2.6, n = 20) { t <- seq(0, 2 * pi, length.out = n + 1)[-1]; data.frame(px_x = cx + r * cos(t), px_y = cy + r * sin(t)) }
dot_polys <- bind_rows(lapply(seq_len(nrow(d)), function(i) cbind(circle(d$x[i], d$y[i]), id = i, fill = countries[[d$country[i]]])))

yt <- c(50, 60, 70, 80); xt <- seq(1840, 2020, 20)
col <- function(name, bold = TRUE) sprintf(if (bold) "<b style='color:%s'>%s</b>" else "<span style='color:%s'>%s</span>", countries[[name]], name)
rt <- function(x, y, label, size, colour, hjust = 0, lineheight = 1.3)
  annotate("richtext", x = x + OX, y = y + OY, label = label, hjust = hjust, vjust = 0, size = px(size), family = "Lato", colour = colour,
           fill = NA, label.colour = NA, label.padding = unit(0, "pt"), label.margin = unit(0, "pt"), lineheight = lineheight)
legend_df <- data.frame(name = names(countries), y = 290 + (seq_along(countries) - 1) * 12.4 + OY)

p <- ggplot() +
  # grid and axes
  annotate("segment", x = 76 + OX, xend = 525 + OX, y = sy(yt), yend = sy(yt), colour = "#dddddd", linetype = "33", linewidth = lw(1)) +
  annotate("segment", x = sx(xt), xend = sx(xt), y = 68 + OY, yend = 345 + OY, colour = "#eeeeee", linetype = "33", linewidth = lw(1)) +
  annotate("segment", x = sx(xt), xend = sx(xt), y = 347 + OY, yend = 352 + OY, colour = "#999999", linewidth = lw(1)) +
  annotate("text", x = 72 + OX, y = sy(yt), label = paste(yt, "years"), hjust = 1, vjust = 0.5, size = px(10.2), family = "Lato", colour = GREY) +
  annotate("text", x = sx(xt), y = 364 + OY, label = xt, vjust = 0, size = px(10.2), family = "Lato", colour = GREY) +
  annotate("text", x = 298 + OX, y = 381 + OY, label = "Year", vjust = 0, size = px(9.8), family = "Lato", colour = GREY) +
  # dots
  geom_polygon(data = dot_polys, aes(px_x, px_y, group = id, fill = I(fill)), alpha = 0.9) +
  # annotations
  rt(525, 102, sprintf("%s: %.1f years<br>in 2023", col("Hong Kong", FALSE), last$life_expectancy), 8.8, NOTE, lineheight = 1.15) +
  annotate("segment", x = last$x + 6, xend = last$x + 13, y = last$y + 2, yend = last$y + 2, colour = "#aaaaaa", linewidth = lw(1)) +
  rt(445, 146.5, sprintf("%s and %s have held<br>the records for the last 40 years.", col("Hong Kong"), col("Japan")), 10.9, INK, lineheight = 1.45) +
  rt(380, 194.5, sprintf("Before that, %s, %s, %s,<br>and %s competed for the top.", col("Iceland"), col("Norway"), col("Australia"), col("Sweden")),
     10.9, INK, lineheight = 1.45) +
  rt(292, 268, sprintf("%s: %.1f years<br>in 1921", col("Australia", FALSE), au$life_expectancy), 8.8, NOTE, lineheight = 1.15) +
  annotate("curve", x = 296 + OX, y = 250 + OY, xend = au$x + 4, yend = au$y + 2, curvature = 0.45, colour = "#999999",
           linewidth = lw(1), arrow = arrow(length = unit(3.5, "pt"), type = "open")) +
  rt(258, 340, "Life expectancy fluctuated greatly<br>in the past due to the impact of<br>frequent epidemics and famines.", 10.6, GREY,
     lineheight = 1.27) +
  annotate("curve", x = 254 + OX, y = 322 + OY, xend = 209 + OX, yend = 320 + OY, curvature = -0.3, colour = "#999999",
           linewidth = lw(1), arrow = arrow(length = unit(3.5, "pt"), type = "open")) +
  # legend
  geom_rect(data = legend_df, aes(xmin = 534 + OX, xmax = 542 + OX, ymin = y - 4, ymax = y + 4, fill = I(countries[name]))) +
  geom_text(data = legend_df, aes(546 + OX, y, label = name), hjust = 0, vjust = 0.5, size = px(9), family = "Lato", colour = INK) +
  # header and footer
  annotate("text", x = 37 + OX, y = 39 + OY, label = "Country with highest female life expectancy", hjust = 0, vjust = 0,
           size = px(17.4), family = "Playfair Display SemiBold", colour = INK) +
  annotate("text", x = 37 + OX, y = 55 + OY, label = "Female life expectancy at birth.", hjust = 0, vjust = 0, size = px(10.6),
           family = "Lato", colour = GREY) +
  rt(37, 402, "<b>Data source:</b> Human Mortality Database (2024); UN, World Population Prospects (2024)", 9.2, MUTED) +
  rt(609, 402, "OurWorldinData.org/life-expectancy | CC BY", 9.2, MUTED, hjust = 1) +
  rt(37, 415, "<b>Note:</b> Records shown for countries in the Human Mortality Database, where high quality mortality data is available.", 9.2, MUTED) +
  scale_y_reverse() +
  coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE) +
  theme_void() +
  theme(plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/highest-female-life-expectancy_ggplot.svg"
svglite(out, width = W / 72, height = H / 72); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%g' height='%g'", W * DISPLAY, H * DISPLAY), svg), out)  # 1.5× display size