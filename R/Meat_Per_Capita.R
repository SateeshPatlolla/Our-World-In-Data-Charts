# Per capita meat and fish consumption, 2024 — ggplot2 rebuild of the Our World in Data chart (SVG via svglite)
# Input: per-capita-meat-type.csv (OWID download; FAO Food Balances, 2026)
# Page is 850 × 600 (svglite: 72 user units per inch), so sizes are in the original's pixels.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(tidyr); library(ggplot2); library(svglite); library(systemfonts) })

year      <- 2024
countries <- c("Argentina", "Brazil", "China", "Ethiopia", "Germany", "India", "Japan", "Portugal", "Spain", "United States", "World")
cats <- c("Poultry" = "#bc8e5a", "Beef and buffalo" = "#883039", "Sheep and goat" = "#6d3e91",
          "Pork" = "#d73c50", "Other meats" = "#585c64", "Fish and seafood" = "#4c6a9c")
ink  <- c("Poultry" = "black", "Beef and buffalo" = "white", "Sheep and goat" = "white",
          "Pork" = "white", "Other meats" = "white", "Fish and seafood" = "white")

d <- read.csv("data/per-capita-meat-type/per-capita-meat-type.csv", check.names = FALSE) |>
  filter(Year == year, Entity %in% countries) |>
  pivot_longer(all_of(names(cats)), names_to = "source", values_to = "kg") |>
  mutate(kg = coalesce(kg, 0)) |>                                # missing (e.g. no pork) counts as 0
  group_by(Entity) |>
  mutate(share = kg / sum(kg)) |>
  ungroup()

# keep the original row order: countries A–Z, World last (factor levels run bottom-to-top)
ord <- rev(countries)
d <- d |>
  mutate(Entity = factor(Entity, levels = ord),
         source = factor(source, levels = rev(names(cats)))) |>   # ggplot stacks the last level at the left
  arrange(Entity, desc(source)) |>
  group_by(Entity) |>
  mutate(end = cumsum(share), mid = end - share / 2) |>
  ungroup()

# label = 2 significant figures; shown only if the text (13.5 px Lato) + 6 px fits inside the segment
# (reproduces exactly which labels OWID shows and hides)
plot_w <- 824 - 97.41
d <- d |>
  mutate(label = paste0(formatC(signif(share * 100, 2), format = "fg", digits = 2), "%"),
         label = sub("\\.0%$", "%", trimws(label)),
         text_w = string_width(label, family = "Lato", size = 13.5),
         show = text_w + 6 <= share * plot_w)

GREY <- "#5b5b5b"; MUTED <- "#767676"
px <- 1 / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt

p <- ggplot(d, aes(share, Entity)) +
  geom_col(aes(fill = source), width = 23.83 / 36.664, alpha = 0.8, colour = NA) +
  geom_text(data = filter(d, show), aes(x = mid, label = label, colour = source),
            size = 13.5 * px, family = "Lato", show.legend = FALSE) +
  scale_fill_manual(values = cats, breaks = names(cats), name = NULL) +
  scale_colour_manual(values = ink, guide = "none") +
  scale_x_continuous(breaks = seq(0, 1, .2), labels = \(v) paste0(v * 100, "%"), expand = c(0, 0)) +
  scale_y_discrete(expand = expansion(add = c(0.6, 0.45))) +
  coord_cartesian(xlim = c(0, 1), clip = "off") +
  guides(fill = guide_legend(nrow = 1, override.aes = list(alpha = 0.8),
                             keywidth = unit(13.5, "pt"), keyheight = unit(13.5, "pt"))) +
  labs(title = sprintf("Per capita meat and fish consumption <span style='font-family:Lato;font-size:18pt;color:%s'>**%d**</span>", MUTED, year),
       subtitle = "Measured in kilograms per person per year.",
       x = NULL, y = NULL,
       caption = paste0("**Data source:** Food and Agriculture Organization of the United Nations (2026)<br>",
                        "**Note:** Data refers to food available for consumption. Actual consumption may be lower after correction for food wastage."),
       tag = "OurWorldinData.org/meat-production | CC BY") +
  theme_minimal(base_family = "Lato", base_size = 13.5) +
  theme(
    plot.title = ggtext::element_markdown(family = "Playfair Display", face = "bold", size = 25, colour = "#2d2e2d", margin = margin(b = 8)),
    plot.subtitle = element_text(size = 15, colour = GREY, margin = margin(b = 10)),
    plot.title.position = "plot", plot.caption.position = "plot",
    legend.position = "top", legend.justification = "left", legend.location = "plot",
    legend.text = element_text(size = 14.5, colour = GREY, margin = margin(l = 5, r = 12)),
    legend.margin = margin(0, 0, 0, 0), legend.box.spacing = unit(2, "pt"), legend.key.spacing.x = unit(0, "pt"),
    axis.text.y = element_text(face = "bold", colour = GREY, size = 13.5, margin = margin(r = 5)),
    axis.text.x = element_blank(),            # drawn below as annotations so 0% / 100% can be edge-anchored like OWID
    panel.grid.major.x = element_line(colour = "#dddddd", linetype = "44", linewidth = lw(1)),
    panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
    plot.caption = ggtext::element_markdown(hjust = 0, size = 13, colour = MUTED, lineheight = 1.45, margin = margin(t = 52)),
    plot.tag = element_text(size = 13, colour = MUTED, hjust = 1), plot.tag.position = c(0.981, 0.0475),
    plot.background = element_rect(fill = "white", colour = NA),
    plot.margin = margin(18, 26, 12, 16)
  ) +
  annotate("segment", x = 0, xend = 0, y = -Inf, yend = Inf, colour = "#999999", linewidth = lw(1)) +  # zero line on top
  annotate("text", x = seq(0, 1, .2), y = -Inf, label = paste0(seq(0, 100, 20), "%"), vjust = 1.9,
           hjust = c(0, .5, .5, .5, .5, 1), size = 13.5 * px, colour = GREY, family = "Lato")

out <- "plots/per-capita-meat-and-fish-2024_ggplot.svg"
svglite(out, width = 850 / 72, height = 600 / 72); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", "width='850' height='600'", svg), out)   # pt -> px page size