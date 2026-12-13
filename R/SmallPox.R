# Smallpox: when was it eliminated in each country?
# ggplot2 + sf rebuild of the Our World in Data map, written to SVG with svglite.
#
# Inputs (same folder):
#   world_countries_110m.geojson    Natural Earth 1:110m country borders (via world-atlas), without Antarctica
#   smallpox_elimination_decade.csv one row per country: decade of elimination (Fenner et al. 1988), read from the
#                                   published map; "No data" = hatched in the original; blank = too small to read
#
# Projection: Robinson (ESRI:54030), placed with the same scale and offset fitted to the original map
# (d3's unit Robinson = 1.17827 × PROJ metres ÷ 6,378,137). The page is 620 × 590 px, drawn on a pixel canvas
# with y pointing down; positions are the original screenshot's coordinates shifted by (−16, −10).

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(sf); library(ggplot2); library(ggtext); library(svglite) })
sf_use_s2(FALSE)

W <- 620; H <- 590; OX <- -16; OY <- -10
INK <- "#2d2e2d"; GREY <- "#5b5b5b"; MUTED <- "#6e6e6e"
px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt

decades <- c("Before 1900" = "#542787", "1900s" = "#7f73ad", "1910s" = "#b1abd1", "1920s" = "#d8dbeb",
             "1930s" = "#f7f7f7", "1940s" = "#fde0b5", "1950s" = "#fcb962", "1960s" = "#e08313", "1970s" = "#b25905")

# ---- data + geometry ----
elim <- read.csv("data/smallpox_elimination_decade.csv", na.strings = "") |> select(name, decade)
world <- st_read("data/world_countries_110m.geojson", quiet = TRUE) |>
  st_cast("MULTIPOLYGON") |>                     # uniform type, so st_coordinates() numbers parts consistently
  left_join(elim, by = "name") |>
  mutate(fill = case_when(decade == "No data" ~ "#ffffff",
                          decade %in% names(decades) ~ decades[decade],
                          TRUE ~ "#e8e8e8"))

# Robinson in metres -> page pixels (fitted: 112.6 px per d3 unit, map centre at x = 298.9, y = 434.58)
K <- 112.6 * 1.178273 / 6378137
to_px <- function(g) {
  g <- st_transform(g, "ESRI:54030")
  st_geometry(g) <- st_geometry(g) * matrix(c(K, 0, 0, -K), 2) + c(298.9 + OX, 434.58 + OY)
  st_set_crs(g, NA)
}
world_px <- to_px(world)

# polygons as a data frame: one group per polygon part, one subgroup per ring (holes stay open)
poly_df <- function(g) {
  co <- as.data.frame(st_coordinates(g))
  co$fill <- g$fill[co$L3]
  co$part <- paste(co$L3, co$L2); co$ring <- paste(co$L3, co$L2, co$L1)
  co
}
countries <- poly_df(world_px)

# hatching for "No data": 45° lines clipped to those countries
nod <- world_px |> filter(decade == "No data") |> st_union()
bb <- st_bbox(nod); gap <- 4 / sqrt(2) * 2
cs <- seq(bb[["xmin"]] + bb[["ymin"]] - 50, bb[["xmax"]] + bb[["ymax"]] + 50, by = gap)
lines <- st_sfc(lapply(cs, function(c) st_linestring(rbind(c(bb[["xmin"]] - 5, c - bb[["xmin"]] + 5),
                                                          c(bb[["xmax"]] + 5, c - bb[["xmax"]] - 5)))))
hatch <- st_intersection(lines, nod) |> st_cast("MULTILINESTRING") |> st_coordinates() |> as.data.frame() |>
  mutate(id = paste(L1, L2))

# ---- legend ----
LX <- c(47, 109, 171, 234, 296, 358, 420, 483, 545) + OX; LW <- 61; LY <- 186 + OY; LH <- 13
legend_df <- bind_rows(lapply(seq_along(decades), function(i) {
  x0 <- LX[i]
  if (i == 1) data.frame(x = c(x0, x0 + 9, x0 + LW - 1, x0 + LW - 1, x0 + 9), y = c(LY + LH / 2, LY, LY, LY + LH, LY + LH))
  else data.frame(x = c(x0, x0 + LW - 1, x0 + LW - 1, x0), y = c(LY, LY, LY + LH, LY + LH))
} |> mutate(key = names(decades)[i], fill = decades[[i]])))
legend_lab <- data.frame(x = LX + LW / 2 - c(6, rep(0, 8)), y = 174 + OY, label = names(decades))
legend_lab$label[1] <- "Before\n1900"

rt <- function(x, y, label, size, colour = GREY, hjust = 0)
  annotate("richtext", x = x + OX, y = y + OY, label = label, hjust = hjust, vjust = 0, size = px(size), family = "Lato",
           colour = colour, fill = NA, label.colour = NA, label.padding = unit(0, "pt"), label.margin = unit(0, "pt"),
           lineheight = 1.2)

p <- ggplot() +
  # map
  geom_polygon(data = countries, aes(X, Y, group = part, subgroup = ring, fill = I(fill)), colour = "#ffffff",
               linewidth = lw(0.6)) +
  geom_path(data = hatch, aes(X, Y, group = id), colour = "#cfcfcf", linewidth = lw(1.1)) +
  # legend
  geom_polygon(data = legend_df, aes(x, y, group = key, fill = I(fill)),
               colour = ifelse(legend_df$key == "1930s", "#d6d6d6", NA), linewidth = lw(0.6)) +
  geom_text(data = legend_lab, aes(x, y, label = label), vjust = 0, lineheight = 0.95, size = px(14.5),
            family = "Lato", colour = INK) +
  # annotations
  rt(194, 248, sprintf("Smallpox was first declared<br>eliminated in <b style='color:%s'>Iceland</b> in 1872", decades[["Before 1900"]]), 14.5) +
  annotate("path", x = c(297, 297, 284) + OX, y = c(254, 293, 293) + OY, colour = "#9a9a9a", linewidth = lw(1)) +
  rt(497, 551, sprintf("The last country to<br>eliminate the disease<br>was <b style='color:%s'>Somalia</b> in 1977", decades[["1970s"]]),
     14.5, hjust = 1) +
  annotate("path", x = c(419, 437, 437) + OX, y = c(414, 414, 499) + OY, colour = "#9a9a9a", linewidth = lw(1)) +
  # header and footer
  annotate("text", x = 46 + OX, y = c(50, 81) + OY, label = c("Smallpox: when was it eliminated", "in each country?"),
           hjust = 0, vjust = 0, size = px(28.5), family = "Playfair Display SemiBold", colour = INK) +
  annotate("text", x = 46 + OX, y = c(108, 129) + OY, hjust = 0, vjust = 0, size = px(16.5), family = "Lato", colour = GREY,
           label = c("The decade in which smallpox was eliminated by country.", "Smallpox was declared globally eradicated in 1980.")) +
  rt(46, 584, "<b>Data source:</b> Fenner et al. (1988)", 14, MUTED) +
  annotate("text", x = 606 + OX, y = 584 + OY, label = "CC BY", hjust = 1, vjust = 0, size = px(14), family = "Lato", colour = MUTED) +
  scale_y_reverse() +
  coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE, clip = "on") +   # clip (not drop) shapes past the page edge
  theme_void() +
  theme(plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/smallpox-elimination-by-country_ggplot.svg"
svglite(out, width = W / 72, height = H / 72); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)   # pt -> px page size