# The deadliest earthquakes in human history: world map in ggplot2 + sf.
# Data: earthquakes.csv (NGDC/NOAA figures as published on the chart, with epicentre coordinates),
#       earthquake_callouts.csv and plate_labels.csv (label layout, shared with the D3 version),
#       world_countries.geojson / country_borders.geojson (Natural Earth 1:50m via world-atlas),
#       plate_boundaries.geojson (PB2002, Bird 2003; microplates folded into the major plates named on the map).
# Drawn on a pixel canvas (2324 x 1573) so the layout matches the D3 version.

library(ggplot2)
library(dplyr)
library(sf)
library(svglite)
library(systemfonts)
sf_use_s2(FALSE)

W <- 2324; H <- 1573
Y  <- function(y) H - y                      # coord_sf is y-up: flip pixel rows
px <- function(s) s / ggplot2::.pt
lw <- function(w) w / 0.75 / ggplot2::.pt
SANS <- "Liberation Sans"; SERIF <- "Playfair Display"
RED <- "#bf1e2e"; LAND <- "#bdbec0"; HIT <- "#d2626d"; INK <- "#58585a"; MUTED <- "#86878a"; LINK <- "#4c54a5"

quakes   <- read.csv("data/earthquakes.csv", stringsAsFactors = FALSE)
callouts <- read.csv("data/earthquake_callouts.csv", stringsAsFactors = FALSE, na.strings = "")
plates   <- read.csv("data/plate_labels.csv", stringsAsFactors = FALSE)

# ---- projection: Robinson fitted to the original (510.64 px per unit radius, centred on 10.28°E) ----
LON0 <- 10.28; K <- 510.641; TX <- 1128.58; TY <- 889.44; R <- 6378137
CRS <- sprintf("+proj=robin +lon_0=0 +R=%s +units=m +no_defs", R)   # longitudes are pre-shifted by LON0
to_px <- function(g) {                       # metres -> canvas pixels (y-up)
  g <- st_geometry(g); g <- g * (K / R) + c(TX, H - TY); st_crs(g) <- NA; g }
shift <- function(x) {                       # cut shapes at the seam (LON0 - 180) in lon/lat, then rotate so the centre is 0°
  st_crs(x) <- NA                              # planar cut on lon/lat (s2 is off)
  seam <- LON0 - 180
  west <- suppressWarnings(st_intersection(x, st_as_sfc(st_bbox(c(xmin = -180, ymin = -90, xmax = seam, ymax = 90)))))
  east <- suppressWarnings(st_intersection(x, st_as_sfc(st_bbox(c(xmin = seam, ymin = -90, xmax = 180, ymax = 90)))))
  st_geometry(west) <- st_geometry(west) + c(360 - LON0, 0)
  st_geometry(east) <- st_geometry(east) + c(-LON0, 0)
  out <- rbind(west, east); st_crs(out) <- 4326; out }
prep <- function(x) {                        # keeps attributes
  x <- st_transform(shift(st_make_valid(x)), CRS)
  st_make_valid(st_sf(st_drop_geometry(x), geometry = to_px(x))) }
frame <- st_as_sfc(st_bbox(c(xmin = 0, ymin = Y(1440), xmax = W, ymax = Y(195))))

countries <- st_read("data/world_countries.geojson", quiet = TRUE)
countries$hit <- countries$name %in% quakes$country
land     <- prep(countries) |> st_intersection(frame)
borders  <- prep(st_read("data/country_borders.geojson", quiet = TRUE)) |> st_intersection(frame)
boundary <- prep(st_read("data/plate_boundaries.geojson", quiet = TRUE)) |> st_intersection(frame)

ep <- st_coordinates(to_px(st_transform(shift(st_as_sf(quakes, coords = c("lon", "lat"), crs = 4326)), CRS)))
quakes$mx <- ep[, 1] + quakes$marker_dx               # numbered markers, nudged as in the original
quakes$my <- ep[, 2] - quakes$marker_dy               # (offsets are in y-down pixels)

# ---- text, lines, markers ----
TX_ <- list(); PATHS <- list(); MK <- list()
txt <- function(x, y, label, size, colour, hjust = 0, family = SANS, fontface = "plain")
  TX_[[length(TX_) + 1]] <<- data.frame(x, y = Y(y), label = as.character(label), size, colour, hjust, family, fontface)
sw <- function(s, size, family = SANS) string_width(s, family = family, size = size, res = 720) / 10
pieces <- function(x, y, parts, size, hjust = 0) {    # parts: list(list(text, colour))
  w <- sapply(parts, function(p) sw(p[[1]], size)); x0 <- x - hjust * sum(w)
  for (i in seq_along(parts)) txt(x0 + sum(w[seq_len(i - 1)]), y, parts[[i]][[1]], size, parts[[i]][[2]])
}
marker <- function(x, y_up, rank) {
  MK[[length(MK) + 1]] <<- data.frame(x = x, y = y_up, rank = rank)
  TX_[[length(TX_) + 1]] <<- data.frame(x = x, y = y_up - ifelse(rank >= 10, 6.4, 7.5), label = as.character(rank),
    size = ifelse(rank >= 10, 18, 21), colour = "#5b5b5d", hjust = 0.5, family = SANS, fontface = "plain")
}

# header
txt(21.6, 79.2, "The deadliest earthquakes in human history", 81.1, "#2d2e2d", family = SERIF)
txt(21.9, 129.4, "Mapped are the top 10 rankings of known earthquakes by death toll.", 38, "#818285", family = SERIF)
txt(23.1, 175.8, "Since two events are ranked equally in 8th place, a total of 11 are included. Tectonic plate boundaries are also shown in red.", 38, "#818285", family = SERIF)

# plate labels
for (k in seq_len(nrow(plates))) {
  l <- strsplit(plates$text[k], "|", fixed = TRUE)[[1]]
  for (i in seq_along(l)) txt(plates$x[k], plates$y[k] + (i - 1) * plates$line_gap[k], l[i], plates$size[k], RED, 0.5, SERIF)
}

# callouts
BOX <- callouts |> filter(!is.na(box_x0)) |> transmute(xmin = box_x0, xmax = box_x1, ymin = Y(box_y1), ymax = Y(box_y0))
for (k in seq_len(nrow(callouts))) {
  c <- callouts[k, ]; d <- quakes[quakes$id == c$id, ]
  l1 <- sprintf("%s, %s, %d%s", d$place, d$country, d$year, ifelse(d$id == "haiti", " *", ""))
  l2 <- paste(format(d$deaths, big.mark = ","), "deaths")
  l3 <- if (is.na(d$magnitude)) "Magnitude Unknown" else paste("Magnitude", d$magnitude, "earthquake")
  txt(c$text_x, c$text_y, l1, 17.5, INK, fontface = "bold")
  txt(c$text_x, c$text_y + 19.4, l2, 17.2, "#616264")
  txt(c$text_x, c$text_y + 38.8, l3, 17.2, "#616264")
  if (!is.na(c$box_marker_x)) marker(c$box_marker_x, Y(c$box_marker_y), d$rank)
  if (!is.na(c$leader)) {
    p <- do.call(rbind, lapply(strsplit(strsplit(c$leader, ";")[[1]], " "), as.numeric))
    PATHS[[length(PATHS) + 1]] <- data.frame(x = p[, 1], y = Y(p[, 2]), g = k)
  }
}
for (k in seq_len(nrow(quakes))) marker(quakes$mx[k], quakes$my[k], quakes$rank[k])

# footer
txt(10.4, 1477.8, "*The death toll figure for the 2010 Haitian earthquake in Port-au-Prince is still disputed. Here we present the adopted figure by the NGDC of the NOAA (for consistency with other earthquakes); this is the figure", 20.2, MUTED)
txt(16.7, 1499.6, "reported by the Haitian government. Some sources suggest a lower figure of 220,000. In the latter case, this event would fall to 7th place in the above rankings.", 20.2, MUTED)
txt(10, 1532.8, "Data source: National Geophysical Data Center / World Data Service (NGDC/WDS): Significant Earthquake Database. National Geophysical Data Center, NOAA.", 18.6, MUTED)
pieces(8.6, 1557, list(list("This is a visualization from ", MUTED), list("OurWorldinData.org", LINK),
  list(", where you find data and research on how the world is changing.", MUTED)), 18.6)
pieces(2308.8, 1557.4, list(list("Licensed under ", MUTED), list("CC-BY-SA", LINK),
  list(" by the authors Hannah Ritchie and Max Roser.", MUTED)), 18.6, hjust = 1)

TX_ <- bind_rows(TX_); PATHS <- bind_rows(PATHS); MK <- bind_rows(MK)
th <- seq(0, 2 * pi, length.out = 49)
CIRC <- MK |> mutate(id = row_number()) |> slice(rep(seq_len(n()), each = length(th))) |>
  mutate(cx = x + 12 * cos(rep(th, nrow(MK))), cy = y + 12 * sin(rep(th, nrow(MK))))

p <- ggplot() +
  annotate("rect", xmin = 0, xmax = W, ymin = 0, ymax = H, fill = "white") +
  geom_sf(data = land, aes(fill = ifelse(hit, HIT, LAND)), colour = NA) +
  geom_sf(data = borders, colour = "#2b2b2c", linewidth = lw(0.7)) +
  geom_sf(data = boundary, colour = "#e9b0b6", linewidth = lw(2.2)) +
  geom_rect(data = BOX, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax), fill = "#f2f2f2") +
  geom_path(data = PATHS, aes(x, y, group = g), colour = "#555556", linewidth = lw(1.5),
            arrow = arrow(length = unit(7, "pt"), angle = 24, type = "closed")) +
  geom_polygon(data = CIRC, aes(cx, cy, group = id), fill = "white", colour = "#5b5b5d", linewidth = lw(1.6)) +
  geom_text(data = TX_, aes(x, y, label = label, colour = colour, hjust = hjust, family = family, fontface = fontface),
            size = px(TX_$size), vjust = 0) +
  scale_fill_identity() + scale_colour_identity() +
  coord_sf(xlim = c(0, W), ylim = c(0, H), expand = FALSE, datum = NA) +
  theme_void() + theme(plot.margin = margin(0, 0, 0, 0))

out <- "plots/deadliest-earthquakes_r.svg"
svglite(out, width = W / 72, height = H / 72, web_fonts = NULL)
print(p); dev.off()
s <- paste(readLines(out, warn = FALSE), collapse = "\n")
s <- sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), s)
writeLines(s, out)
cat("wrote", out, "\n")