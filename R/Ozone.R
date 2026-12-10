# The ozone hole over Antarctica grew rapidly in the 1980s, but stopped growing in the late 1990s
# ggplot2 rebuild of the Our World in Data chart, written to SVG with svglite.
# Input: antarctic-ozone-hole-area.csv (OWID download; NASA Ozone Watch 2025)
#
# Page is 616 × 600 (svglite: 72 user units per inch), so sizes below are in the original's pixels.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(ggtext); library(svglite) })

d <- read.csv("data/projections-extreme-poverty-wb/antarctic-ozone-hole-area/antarctic-ozone-hole-area.csv", check.names = FALSE) |>
  transmute(year = Year, mean = `Seasonal mean hole area`, max = `Maximum hole area`)

# centred 5-year average; 1995 is missing, so windows that include it average the 4 available years.
# Only years whose full window lies inside 1979–2025 are kept (1981–2023), as in the original.
ma5 <- tibble(year = 1981:2023) |>
  rowwise() |>
  mutate(value = mean(d$mean[d$year >= year - 2 & d$year <= year + 2])) |>
  ungroup()

RED <- "#b13507"; DOT <- "#e2a690"; GREY <- "#5b5b5b"; MUTED <- "#767676"
px  <- 1 / ggplot2::.pt                                  # 1 px of text in geom_text units
lw  <- function(w) w / 0.75 / ggplot2::.pt               # stroke width in px -> linewidth
M   <- 1e6
peak <- filter(d, year == 2006)

p <- ggplot() +
  # Montreal Protocol marker
  annotate("segment", x = 1987, xend = 1987, y = 0, yend = 21.8 * M,
           colour = "#8a8f9a", linetype = "33", linewidth = lw(1)) +
  annotate("richtext", x = 1987.7, y = 3.2 * M, hjust = 0, vjust = 0.5, size = 15.5 * px, colour = GREY,
           family = "Lato", fill = NA, label.colour = NA, lineheight = 1.3,
           label = "**Montreal Protocol** signed in 1987<br>to cut ozone-depleting substances") +
  # data
  geom_point(data = d, aes(year, mean), colour = DOT, size = 2.9) +
  geom_line(data = ma5, aes(year, value), colour = RED, linewidth = lw(3), linejoin = "round") +
  # 2006 callout
  annotate("point", x = 2006, y = peak$mean, shape = 21, size = 5.4, stroke = 0.55, colour = RED, fill = NA) +
  annotate("richtext", x = 1995.0, y = 30.2 * M, hjust = 0.5, vjust = 0.5, size = 15.5 * px, colour = GREY,
           family = "Lato", fill = NA, label.colour = NA, lineheight = 1.25,
           label = sprintf("The ozone hole was<br><b style='color:%s'>%.1f million km²</b> in 2006 —<br>larger than sub-Saharan Africa",
                           RED, peak$mean / M)) +
  annotate("curve", x = 2002.9, xend = 2006, y = 29.75 * M, yend = peak$mean + 1.05 * M, curvature = -0.55,
           colour = GREY, linewidth = lw(1), arrow = arrow(length = unit(5, "pt"), type = "open")) +
  # legend, drawn inside the plot as in the original
  annotate("point", x = 2012.8, y = 3.8 * M, colour = DOT, size = 2.9) +
  annotate("text", x = 2013.8, y = 3.8 * M, label = "Annual", hjust = 0, size = 16 * px, colour = GREY, family = "Lato") +
  annotate("segment", x = 2012.2, xend = 2013.4, y = 1.55 * M, yend = 1.55 * M, colour = RED, linewidth = lw(3)) +
  annotate("text", x = 2013.8, y = 1.55 * M, label = "5-year average", hjust = 0, size = 16 * px, colour = RED, family = "Lato") +
  scale_x_continuous(breaks = c(1979, 1990, 2000, 2010, 2025), expand = c(0, 0)) +
  scale_y_continuous(breaks = c(0, 10, 20, 30) * M, labels = \(v) ifelse(v == 0, "0 km²", paste0(v / M, "M km²")),
                     expand = c(0, 0)) +
  coord_cartesian(xlim = c(1979, 2025), ylim = c(0, 30 * M), clip = "off") +
  labs(title = "The ozone hole over Antarctica<br>grew rapidly in the 1980s, but<br>stopped growing in the late 1990s",
       subtitle = "Average area of the ozone hole over Antarctica between\nSeptember 7 and October 13, when it is usually at its largest.",
       x = NULL, y = NULL,
       caption = "**Data source:** NASA Ozone Watch (2025)",
       tag = "Data: OurWorldinData.org | CC BY") +
  theme_minimal(base_family = "Lato", base_size = 16) +
  theme(
    plot.title = element_markdown(family = "Playfair Display", face = "bold", size = 27.5, colour = "#2d2e2d",
                                  lineheight = 1.13, margin = margin(b = 10)),
    plot.subtitle = element_text(size = 17, colour = GREY, lineheight = 1.2, margin = margin(b = 52)),
    plot.title.position = "plot", plot.caption.position = "plot",
    axis.text = element_text(size = 16, colour = GREY),
    axis.text.x = element_text(margin = margin(t = 8)),
    axis.ticks.x = element_line(colour = "#999999", linewidth = lw(1)), axis.ticks.length.x = unit(5, "pt"),
    axis.line.x = element_line(colour = "#999999", linewidth = lw(1)),
    panel.grid.major.y = element_line(colour = "#dddddd", linetype = "44", linewidth = lw(1)),
    panel.grid.major.x = element_blank(), panel.grid.minor = element_blank(),
    plot.caption = element_markdown(hjust = 0, size = 16, colour = MUTED, margin = margin(t = 22)),
    plot.tag = element_text(size = 16, colour = MUTED, hjust = 1), plot.tag.position = c(1.0, 0.019),
    plot.background = element_rect(fill = "white", colour = NA),
    plot.margin = margin(28, 32, 14, 28)
  )

out <- "plots/antarctic-ozone-hole-area_ggplot.svg"
svglite(out, width = 616 / 72, height = 600 / 72); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
svg <- sub("width='[0-9.]+pt' height='[0-9.]+pt'", "width='616' height='600'", svg)   # svglite sizes the page in pt; restate in px
svg <- sub("<style type='text/css'><![CDATA[", "<style type='text/css'><![CDATA[\n    text { font-variant-numeric: lining-nums; }", svg, fixed = TRUE)  # Playfair's lining 1980s/1990s
writeLines(svg, out)