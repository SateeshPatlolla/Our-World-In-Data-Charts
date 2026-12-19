# Population change in Europe, 2022–2023 — R / ggplot2 + sf recreation (Our World in Data style)
# Packages: install.packages(c("sf", "ggplot2", "dplyr", "readr", "rnaturalearth", "rnaturalearthdata"))
#
# Data: europe_population_change_2022_2023.csv (same folder) — Increase/Decrease per country, read from the
# OWID map after fitting Natural Earth outlines to it. Underlying source: UN World Population Prospects 2024.
# Projection: Lambert conformal conic fitted to the OWID map (parallels 26.04°/63°, central meridian 13.88°E).

library(sf)
library(ggplot2)
library(dplyr)
library(readr)
library(rnaturalearth)

cls <- read_csv("data/europe_population_change_2022_2023.csv", show_col_types = FALSE)
# world-atlas (used for the classification) and rnaturalearth spell a few names differently
name_fix <- c("Bosnia and Herz." = "Bosnia and Herzegovina", "Macedonia" = "North Macedonia",
              "Faeroe Is." = "Faroe Islands", "N. Cyprus" = "Northern Cyprus", "Åland" = "Aland")
cls <- cls |> mutate(name = coalesce(name_fix[country], country))

crs_owid <- "+proj=lcc +lat_1=26.04 +lat_2=63 +lat_0=50 +lon_0=13.88 +datum=WGS84 +units=m"
world <- ne_countries(scale = 50, returnclass = "sf") |>
  select(name, name_long, admin) |>
  mutate(change = coalesce(cls$change_2022_2023[match(name, cls$name)],
                           cls$change_2022_2023[match(name_long, cls$name)],
                           cls$change_2022_2023[match(admin, cls$name)])) |>
  st_transform(crs_owid)

unmatched <- setdiff(cls$name[cls$change_2022_2023 %in% c("Increase", "Decrease")],
                     c(world$name, world$name_long, world$admin))
if (length(unmatched)) message("Not matched in rnaturalearth: ", paste(unmatched, collapse = ", "))

labels <- tribble(
  ~label,    ~lon,  ~lat,
  "Iceland", -18.5, 67.6, "Norway", 7.5, 63.8, "Finland", 26.5, 62.6, "Russia", 46, 59,
  "Ireland", -10.8, 53.1, "UK", -1.9, 53.0, "Poland", 19.3, 52.2, "Belarus", 28, 53.3,
  "Ukraine", 31.5, 49.0, "France", 2.4, 46.4, "Romania", 24.8, 45.7, "Italy", 11.8, 43.6,
  "Spain", -3.8, 39.7, "Portugal", -11.3, 39.3, "Greece", 21.2, 36.3, "Cyprus", 33.3, 34.0
) |> st_as_sf(coords = c("lon", "lat"), crs = 4326) |> st_transform(crs_owid)

fills <- c("Increase" = "#5bb9c2", "Decrease" = "#e78a78")

p <- ggplot() +
  geom_sf(data = filter(world, !change %in% names(fills)), fill = "white", colour = "#ccc", linewidth = 0.2) +
  geom_sf(data = filter(world, change %in% names(fills)), aes(fill = change), colour = "#555", linewidth = 0.2) +
  geom_sf_text(data = labels, aes(label = label), size = 4, colour = "#333") +
  scale_fill_manual(values = fills, breaks = c("Increase", "Decrease"),
                    labels = c("Increase ↑", "Decrease ↓"), name = NULL) +
  coord_sf(crs = crs_owid, xlim = c(-2726799, 3201463), ylim = c(-1978276, 3476179), expand = FALSE) +
  labs(title = "Population change in Europe",
       subtitle = "Population difference between 2022 and 2023.",
       caption = "Data source: UN World Population Prospects (2024) · classes read from the OWID map          CC BY") +
  theme_void(base_size = 13) +
  theme(panel.background = element_rect(fill = "#faf9f3", colour = "#ccc"),
        plot.background = element_rect(fill = "white", colour = NA),
        legend.position = c(0.02, 0.98), legend.justification = c(0, 1), legend.direction = "horizontal",
        legend.background = element_rect(fill = "white", colour = "#888"), legend.margin = margin(6, 8, 6, 8),
        legend.key.width = unit(16, "mm"), legend.text = element_text(size = 11), legend.text.position = "top",
        plot.title = element_text(family = "serif", face = "bold", size = 22, colour = "#4a4a4a"),
        plot.subtitle = element_text(size = 13, colour = "#5b5b5b", margin = margin(t = 4, b = 10)),
        plot.caption = element_text(hjust = 0, size = 10.5, colour = "#5b5b5b", margin = margin(t = 10)),
        plot.title.position = "plot", plot.caption.position = "plot",
        plot.margin = margin(15, 15, 10, 15))

ggsave("plots/europe_population_change_r.png", p, width = 7.6, height = 7.4, dpi = 300, bg = "white")