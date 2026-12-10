# Death rate from road injuries — ggplot2 rebuild of the Our World in Data chart, written to SVG with svglite.
# Input: death-rate-from-road-injuries.csv (OWID download; WHO Global Health Estimates 2024, 2000–2021)
# Page is 810 × 810 (svglite: 72 user units per inch), so sizes below are in pixels.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(svglite) })

cols <- c("United States" = "#286bbb", "Italy" = "#c2a788", "France" = "#80b5a3",
          "Canada" = "#a78bbd", "Germany" = "#b13507")

d <- read.csv("data/projections-extreme-poverty-wb/global-health/death-rate-from-road-injuries.csv", check.names = FALSE) |>
  filter(Entity %in% names(cols)) |>
  transmute(country = factor(Entity, levels = rev(names(cols))),   # US drawn last (on top)
            year = Year, rate = `Death rate from road injury among both sexes`) |>
  arrange(country, year)

y0 <- min(d$year); y1 <- max(d$year)
y_max <- ceiling(max(d$rate) + 1)
GREY <- "#5b5b5b"; MUTED <- "#767676"
px <- 1 / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt
xu <- (y1 - y0) / (779 - 62); yu <- y_max / (702 - 176)     # one pixel in data units
last <- function(k) d$rate[d$country == k & d$year == y1]

# direct labels, placed as in the D3 version (year, rate, hjust, bold)
labs_df <- tribble(
  ~country,        ~year,            ~rate,                       ~hjust, ~face,
  "United States", y1 + 6 * xu,      last("United States") + 44 * yu, 1, "bold",
  "Italy",         y1 + 6 * xu,      last("Italy") + 36 * yu,         1, "plain",
  "France",        2000.7,           14.55,                          0, "plain",
  "Canada",        2000.15,          10.55,                          0, "plain",
  "Germany",       2009.5,           4.25,                         0.5, "bold")

x_breaks <- c(2000, 2005, 2010, 2015, y1)
p <- ggplot(d, aes(year, rate, colour = country)) +
  geom_line(linewidth = lw(3.6), linejoin = "round") +
  geom_point(size = 4.68, stroke = 0) +                            # renders as r = 5 px in svglite
  geom_text(data = labs_df, aes(year, rate, label = country, hjust = hjust, fontface = face, colour = country),
            size = 20.5 * px, family = "Lato", inherit.aes = FALSE) +
  # x tick labels drawn as text so the first/last sit flush with the plot edges, as in OWID
  annotate("text", x = x_breaks, y = -Inf, label = x_breaks, vjust = 1.85, size = 19 * px, colour = GREY,
           family = "Lato", hjust = c(0, .5, .5, .5, 1)) +
  scale_colour_manual(values = cols, guide = "none") +
  scale_x_continuous(breaks = x_breaks, labels = NULL, expand = c(0, 0)) +
  scale_y_continuous(breaks = seq(0, y_max, 5), expand = c(0, 0)) +
  coord_cartesian(xlim = c(y0, y1), ylim = c(0, y_max), clip = "off") +
  labs(title = "Death rate from road injuries",
       subtitle = paste("Estimated annual number of deaths from road injuries",
                        "per 100,000 people. Deaths include those from drivers",
                        "and passengers, motorcyclists, cyclists, and pedestrians.", sep = "\n"),
       x = NULL, y = NULL,
       caption = "**Data source:** World Health Organization, Global Health Estimates (2024)",
       tag = "CC BY") +
  theme_minimal(base_family = "Lato", base_size = 19) +
  theme(
    plot.title = element_text(family = "Playfair Display", face = "bold", size = 37, colour = "#2d2e2d",
                              margin = margin(b = 10, l = -7)),
    plot.subtitle = element_text(size = 21.5, colour = GREY, lineheight = 1.15, margin = margin(b = 40, l = -7)),
    plot.title.position = "plot", plot.caption.position = "plot",
    axis.text.y = element_text(size = 19, colour = GREY, margin = margin(r = 6)),
    axis.ticks.x = element_line(colour = "#999999", linewidth = lw(1)), axis.ticks.length.x = unit(6, "pt"),
    axis.line.x = element_line(colour = "#999999", linewidth = lw(1)),
    panel.grid.major.y = element_line(colour = "#dddddd", linetype = "55", linewidth = lw(1)),
    panel.grid.major.x = element_blank(), panel.grid.minor = element_blank(),
    plot.caption = ggtext::element_markdown(hjust = 0, size = 18.5, colour = MUTED, margin = margin(t = 58, l = -7)),
    plot.tag = element_text(size = 18.5, colour = MUTED, hjust = 1),
    plot.tag.position = c(1.013, 0.013),
    plot.background = element_rect(fill = "white", colour = NA),
    plot.margin = margin(34, 31, 16, 32)
  )

out <- "plots/death-rate-from-road-injuries_ggplot.svg"
svglite(out, width = 810 / 72, height = 810 / 72); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", "width='810' height='810'", svg), out)   # pt -> px page size