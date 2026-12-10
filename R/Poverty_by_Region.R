# Total population living in extreme poverty by world region, 1990–2040
# ggplot2 rebuild of the Our World in Data chart, saved as SVG (svglite).
# Input: projections-extreme-poverty-wb.csv  (OWID download; Lakner et al. 2025, updated with World Bank PIP Sept 2026)

library(dplyr)
library(ggplot2)
library(scales)
library(svglite)

csv <- "data/projections-extreme-poverty-wb/projections-extreme-poverty-wb.csv"
d <- read.csv(csv, check.names = FALSE) |>
  rename(region = Entity, year = Year, people = `Number of people in poverty ($3 a day)`) |>
  filter(region != "World", year >= 1990, year <= 2040)

# stack order top -> bottom (ggplot stacks the first factor level on top)
regions <- c(
  "South Asia (WB)"                                          = "#9a5129",
  "East Asia and Pacific (WB)"                               = "#e56e5a",
  "Sub-Saharan Africa (WB)"                                  = "#286bbb",
  "Middle East, North Africa, Afghanistan and Pakistan (WB)" = "#18470f",
  "Latin America and Caribbean (WB)"                         = "#6d3e91",
  "Europe and Central Asia (WB)"                             = "#00847e",
  "North America (WB)"                                       = "#883039")
labels <- c("South Asia", "East Asia and Pacific", "Sub-Saharan Africa", "MENA, Afghanistan\nand Pakistan",
            "Latin America and\nCaribbean", "Europe and Central\nAsia", "North America")
d$region <- factor(d$region, levels = names(regions))

# end labels: centre of each band in 2040, then spread so they don't overlap
lab <- d |>
  filter(year == max(year)) |>
  arrange(desc(region)) |>                       # bottom of the stack first
  mutate(top = cumsum(people), mid = top - people / 2,
         text = paste0(labels[as.integer(region)], " (WB)"),
         lines = 1 + grepl("\n", text))
spread <- function(y, h, gap) {                  # push labels apart from the bottom up
  for (i in seq_along(y)[-1]) y[i] <- max(y[i], y[i - 1] + (h[i - 1] + h[i]) / 2 + gap)
  y
}
lab$y <- spread(lab$mid, lab$lines * 0.11e9, 0.03e9)

proj_start <- 2027
x_end <- 2040

p <- ggplot(d, aes(year, people, fill = region)) +
  geom_area(alpha = 0.8, colour = NA) +
  geom_area(aes(colour = region), fill = NA, linewidth = 0.25, alpha = 0.7, show.legend = FALSE) +
  geom_vline(xintercept = proj_start, colour = "#cccccc", linetype = "22", linewidth = 0.4) +
  annotate("text", x = proj_start - 0.35, y = 2.58e9, label = "→ Projections by the World Bank",
           hjust = 1, vjust = 1, size = 3.1, colour = "#999999") +
  # connectors + labels
  geom_segment(data = lab, aes(x = x_end + 0.2, xend = x_end + 1.1, y = mid, yend = y, colour = region),
               inherit.aes = FALSE, linewidth = 0.25, show.legend = FALSE) +
  geom_text(data = lab, aes(x = x_end + 1.3, y = y, label = text, colour = region),
            inherit.aes = FALSE, hjust = 0, size = 3.5, lineheight = 0.95, family = "Lato", show.legend = FALSE) +
  scale_fill_manual(values = regions, guide = "none") +
  scale_colour_manual(values = regions) +
  scale_x_continuous(breaks = seq(1990, 2040, 10), expand = c(0, 0)) +
  scale_y_continuous(breaks = seq(0, 2.5e9, 0.5e9),
                     labels = \(v) ifelse(v == 0, "0", ifelse(v < 1e9, paste(v / 1e6, "million"), paste(v / 1e9, "billion"))),
                     limits = c(0, 2.6e9), expand = c(0, 0)) +
  coord_cartesian(xlim = c(1990, 2040), clip = "off") +
  labs(title = "Total population living in extreme poverty by world region <span style='font-family:Lato;font-size:14pt;color:#767676'>**1990 to 2040**</span>",
       subtitle = "Extreme poverty is defined as living below the International Poverty Line of $3 per day. This data is adjusted for\ninflation and differences in living costs between countries. Projections are from the World Bank. From\n2027–2030 they are based on growth forecasts from the World Bank and IMF. From 2031, they are based on\nobserved 2015–2024 growth rates.",
       x = NULL, y = NULL,
       caption = "**Data source:** Lakner et al. (2025) (updated using World Bank PIP in September 2026)<br>**Note:** This data is expressed in international-$ at 2021 prices. It relates to income (measured after taxes and benefits) or to<br>consumption, per capita. &nbsp; Data: OurWorldinData.org/poverty | CC BY") +
  theme_minimal(base_family = "Lato", base_size = 11) +
  theme(plot.title = ggtext::element_markdown(family = "Playfair Display", face = "bold", size = 17, colour = "#2d2e2d"),
        plot.title.position = "plot", plot.caption.position = "plot",
        plot.subtitle = element_text(size = 11.3, colour = "#5b5b5b", lineheight = 1.15, margin = margin(b = 18)),
        plot.caption = ggtext::element_markdown(hjust = 0, colour = "#767676", size = 9.8, lineheight = 1.35, margin = margin(t = 12)),
        axis.text = element_text(colour = "#5b5b5b", size = 10.2),
        axis.ticks.x = element_line(colour = "#999999"), axis.line.x = element_line(colour = "#999999"),
        panel.grid.major.y = element_line(colour = "#dddddd", linetype = "44", linewidth = 0.35),
        panel.grid.major.x = element_blank(), panel.grid.minor = element_blank(),
        plot.background = element_rect(fill = "white", colour = NA),
        plot.margin = margin(14, 150, 10, 12))     # right margin holds the end labels

svglite("plots/extreme-poverty-by-region-1990-2040_ggplot.svg", width = 850 / 96 * 1.0, height = 600 / 96 * 1.0)
print(p)
dev.off()