# Life satisfaction in Germany: choropleth of German states in ggplot2 + sf.
# Data: germany_life_satisfaction.csv (mean self-reported life satisfaction 2012-2016, Glücksatlas, as published),
#       german_states.geojson (isellsoap/deutschlandGeoJSON, medium resolution).
# Web Mercator fitted to the original; drawn on a pixel canvas (1594 x 2311) so the layout matches the D3 version.

library(ggplot2)
library(dplyr)
library(sf)
library(svglite)
library(systemfonts)
sf_use_s2(FALSE)

W <- 1594; H <- 2311; INK <- "#373736"; SANS <- "Liberation Sans"; SERIF <- "Playfair Display"
Y  <- function(y) H - y
px <- function(s) s / ggplot2::.pt
lw <- function(w) w / 0.75 / ggplot2::.pt

d   <- read.csv("data/germany_life_satisfaction.csv", encoding = "UTF-8", stringsAsFactors = FALSE)
geo <- st_read("data/german_states.geojson", quiet = TRUE) |> left_join(d, by = "id")

# colour bins: breaks that reproduce the original's colouring (its legend shows 7 equal cells from 6.7 to 7.5)
BREAKS <- c(6.86, 6.96, 7.06, 7.16, 7.26, 7.36); DOMAIN <- c(6.7, 7.5)
COLOURS <- c("#f4d463", "#c3c95e", "#93bf5b", "#64ac5a", "#479a55", "#2a874d", "#18743c")
bin <- function(v) COLOURS[findInterval(v, BREAKS) + 1]
geo$fill <- ifelse(is.na(geo$life_satisfaction), "#ffffff", bin(geo$life_satisfaction))

# Web Mercator -> canvas pixels (d3.geoMercator scale 9246.5, translate -937.22, 10938.32), y flipped for coord_sf
S <- 9246.5; TXm <- -937.22; TYm <- 10938.32; R <- 6378137
m <- st_transform(geo, 3857)
g <- st_geometry(m) * (S / R) + c(TXm, H - TYm); st_crs(g) <- NA
geo_px <- st_sf(st_drop_geometry(m), geometry = g)

# ---- text ----
TX <- list()
put <- function(x, y, label, size, colour, hjust = 0, family = SANS)
  TX[[length(TX) + 1]] <<- data.frame(x, y = Y(y), label, size, colour, hjust, family)
put(31.5, 95.5, "Life satisfaction in Germany", 102, "#35322f", family = SERIF)
put(29, 148, "Shown is the self-reported life satisfaction across German", 46.8, "#73706e", family = SERIF)
put(28.5, 205.5, "states (between 2012 to 2016) as reported on a scale from 0 to 10.", 46.8, "#73706e", family = SERIF)
put(843, 258, "Mean self-reported life satisfaction (from 0 to 10)", 32.7, "#353637")
put(844, 341.5, "6.7", 32, "#353637", 0.5); put(1549, 339, "7.5", 32, "#353637", 0.5)
for (k in seq_len(nrow(d))) {
  put(d$value_x[k], d$value_y[k], sprintf("%.2f", d$life_satisfaction[k]), d$value_size[k], INK, 0.5)
  put(d$name_x[k], d$name_y[k], d$state[k], 44.4, INK, 0.5)
}
sw <- function(s, size) string_width(s, family = SANS, size = size, res = 720) / 10
pieces <- function(x, y, parts, size, hjust = 0) {
  w <- sapply(parts, function(p) sw(p[[1]], size)); x <- x - hjust * sum(w)
  for (p in parts) { put(x, y, p[[1]], size, p[[2]]); x <- x + sw(p[[1]], size) } }
GREY <- "#6e6b6a"; LINK <- "#5a56a0"
pieces(29.5, 2254.5, list(list("Data source: Gluecksatlas.de", GREY)), 35.9)
pieces(1575.5, 2254.5, list(list("Licensed under ", GREY), list("CC-BY-SA", LINK), list(" by author Max Roser.", GREY)), 35.9, hjust = 1)
pieces(29.5, 2298, list(list("From ", GREY), list("OurWorldinData.org.", LINK), list(" There you find research and more visualizations on happiness.", GREY)), 35.9)
TX <- bind_rows(TX)

# legend cells drawn to the width of their bins
lx <- function(v) 843 + (v - DOMAIN[1]) / diff(DOMAIN) * (1548 - 843)
edges <- c(DOMAIN[1], BREAKS, DOMAIN[2])
LEG <- data.frame(xmin = lx(head(edges, -1)), xmax = lx(edges[-1]), ymin = Y(310), ymax = Y(268), fill = COLOURS)

p <- ggplot() +
  annotate("rect", xmin = 0, xmax = W, ymin = 0, ymax = H, fill = "white") +
  geom_sf(data = geo_px, aes(fill = fill), alpha = 0.85, colour = INK, linewidth = lw(1.6), linejoin = "round") +
  geom_rect(data = LEG, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax, fill = fill)) +
  geom_text(data = TX, aes(x, y, label = label, colour = colour, hjust = hjust, family = family), size = px(TX$size), vjust = 0) +
  scale_fill_identity() + scale_colour_identity() +
  coord_sf(xlim = c(0, W), ylim = c(0, H), expand = FALSE, datum = NA) +
  theme_void() + theme(plot.margin = margin(0, 0, 0, 0))

out <- "plots/life-satisfaction-germany_r.svg"
svglite(out, width = W / 72, height = H / 72, web_fonts = NULL)
print(p); dev.off()
s <- paste(readLines(out, warn = FALSE), collapse = "\n")
s <- sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), s)
writeLines(s, out)
cat("wrote", out, "\n")