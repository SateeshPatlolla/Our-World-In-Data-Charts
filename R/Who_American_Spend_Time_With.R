# Who Americans spend their time with, by age and gender
# ggplot2 rebuild of the Our World in Data chart, written to SVG with svglite.
# Input: time-spent-alone-by-age-and-gender.csv (OWID download; U.S. Bureau of Labor Statistics, ATUS 2010–2024)
#
# Page is 850 × 600 pt (svglite uses 72 user units per inch), so every size below
# is given in the same pixel units as the original OWID export.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))   # svglite/ggtext need UTF-8 for the quotes in the note
library(dplyr)
library(tidyr)
library(ggplot2)
library(ggtext)
library(svglite)

csv <- "data/projections-extreme-poverty-wb/time-spent-alone-by-age-and-gender/time-spent-alone-by-age-and-gender.csv"
panels <- c("With family", "With friends", "With coworkers", "With partner", "With children", "Alone")

d <- read.csv(csv, check.names = FALSE) |>
  filter(Entity %in% c("Women", "Men")) |>
  rename(gender = Entity, age = Year) |>
  pivot_longer(all_of(panels), names_to = "panel", values_to = "hours") |>
  mutate(panel  = factor(panel, levels = panels),
         gender = factor(gender, levels = c("Men", "Women")))   # Men drawn first, Women on top

cols  <- c(Women = "#b13507", Men = "#4c6a9c")
grey  <- "#5b5b5b"
px    <- 1 / ggplot2::.pt          # 1 px of text, in geom_text's mm units
lw    <- function(px_width) px_width / 0.75 / ggplot2::.pt   # stroke width in px -> ggplot linewidth

age_lab <- data.frame(panel = factor(panels, levels = panels), age = 47.5, hours = -2.35)

p <- ggplot(d, aes(age, hours, group = gender)) +
  geom_line(colour = "white", linewidth = lw(2.5), linejoin = "round") +        # halo
  geom_line(aes(colour = gender), linewidth = lw(1.5), linejoin = "round", key_glyph = "rect") +   # square swatches
  geom_text(data = age_lab, aes(age, hours, label = "Age"), inherit.aes = FALSE,
            size = 12 * px, fontface = "bold", colour = grey, family = "Lato") +
  facet_wrap(~panel, ncol = 3, scales = "free_x") +
  scale_colour_manual(values = cols, breaks = c("Women", "Men"), name = NULL) +
  scale_x_continuous(breaks = c(15, 30, 40, 50, 60, 70, 80), limits = c(15, 80), expand = c(0, 0)) +
  scale_y_continuous(breaks = seq(0, 8, 2), labels = \(h) paste(h, "h"), expand = c(0, 0)) +
  coord_cartesian(ylim = c(0, 8.45), clip = "off") +
  guides(colour = guide_legend(keywidth = unit(13.5, "pt"), keyheight = unit(13.5, "pt"))) +
  labs(title = "Who Americans spend their time with, by age and gender",
       subtitle = "Measured in hours per day, based on averages from surveys in the United States between 2010 and 2024.",
       x = NULL, y = NULL,
       caption = paste0(
         "**Data source:** U.S. Bureau of Labor Statistics (2025)<br>",
         "**Note:** Activities such as sleeping, grooming, and personal care are not included in the data. Relationships used to categorize people are not<br>",
         "exhaustive and time spent with multiple people counts toward all (e.g., attending a party with friends and partner counts toward both \"friends\"<br>",
         "and \"partner\")."),
       tag = "Data: OurWorldinData.org/time-use | CC BY") +
  theme_minimal(base_family = "Lato", base_size = 12) +
  theme(
    plot.title = element_text(family = "Playfair Display", face = "bold", size = 25, colour = "#2d2e2d", margin = margin(b = 8)),
    plot.subtitle = element_text(size = 15, colour = grey, margin = margin(b = 6)),
    plot.title.position = "plot", plot.caption.position = "plot",
    legend.position = "top", legend.justification = "left", legend.location = "plot",
    legend.text = element_text(size = 14.5, colour = grey, margin = margin(l = 5, r = 12)),
    legend.margin = margin(0, 0, 4, 0), legend.box.spacing = unit(0, "pt"),
    legend.key.spacing.x = unit(0, "pt"),
    strip.text = element_text(face = "bold", size = 13.5, colour = grey, hjust = 0, margin = margin(t = 6, b = 10)),
    axis.text = element_text(size = 12, colour = grey),
    axis.text.x = element_text(margin = margin(t = 4), hjust = c(0, .5, .5, .5, .5, .5, 1)),   # 15 / 80 anchored to panel edges, as in OWID
    axis.ticks.x = element_line(colour = "#999999", linewidth = lw(1)), axis.ticks.length.x = unit(5, "pt"),
    panel.grid.major.y = element_line(colour = "#dddddd", linetype = "44", linewidth = lw(1)),
    panel.grid.major.x = element_blank(), panel.grid.minor = element_blank(),
    axis.line.x = element_line(colour = "#999999", linewidth = lw(1)),
    panel.spacing.x = unit(15, "pt"), panel.spacing.y = unit(30, "pt"),
    plot.caption = element_markdown(hjust = 0, size = 13, colour = "#767676", lineheight = 1.2, margin = margin(t = 34)),
    plot.tag = element_text(size = 13, colour = "#767676", hjust = 1),
    plot.tag.position = c(0.981, 0.0955),
    plot.background = element_rect(fill = "white", colour = NA),
    plot.margin = margin(14, 17, 10, 16)
  )

out <- "plots/who-americans-spend-time-with_ggplot.svg"
suppressWarnings({ svglite(out, width = 850 / 72, height = 600 / 72); print(p); invisible(dev.off()) })  # hjust vector warning is expected
# svglite sizes the page in pt; restate it in px so browsers show it at 850 × 600 like the original
svg <- readLines(out, warn = FALSE)
svg <- sub("width='[0-9.]+pt' height='[0-9.]+pt'", "width='850' height='600'", svg)
writeLines(svg, out)