# Global deaths from disasters over more than a century: bubble timeline in ggplot2.
# Data: disaster_deaths.csv (EM-DAT via Our World in Data, World totals 1900-2020) and
#       disaster_annotations.csv (label text and positions, shared with the D3 version).
# Drawn on a pixel canvas (1650 x 1595, y downwards) so the layout matches the D3 version.

library(ggplot2)
library(dplyr)
library(svglite)
library(systemfonts)

deaths <- read.csv("data/disaster_deaths.csv")
notes  <- read.csv("data/disaster_annotations.csv", stringsAsFactors = FALSE, na.strings = character(0), encoding = "UTF-8")

W <- 1650; H <- 1595
px <- function(s) s / ggplot2::.pt          # font size in px -> ggplot size
lw <- function(w) w / 0.75 / ggplot2::.pt   # line width in px -> linewidth
X  <- function(year) 260 + (year - 1900) * (1456 - 260) / 120
R_PER_SQRT <- 76 / sqrt(3.7e6); R_MIN <- 1.5  # bubble AREA is proportional to deaths
darker <- function(col, k = 0.9) { v <- col2rgb(col) * 0.7^k; rgb(v[1], v[2], v[3], maxColorValue = 255) }

rows <- data.frame(
  disaster = c("All disasters", "Droughts", "Floods", "Earthquakes", "Volcanic activity", "Storms", "Extreme temperature", "Landslides", "Wildfires"),
  cy   = c(327, 522, 685, 827, 956, 1073, 1184, 1288, 1391),
  fill = c("#a64c5b", "#698ac5", "#4f6893", "#b38175", "#d2ba3d", "#9273b9", "#bd6673", "#119b73", "#cd6c50"))
rows$stroke <- ifelse(rows$disaster %in% c("All disasters", "Floods"), "#ffffff", sapply(rows$fill, darker))

b <- deaths |> left_join(rows, by = "disaster") |>
  mutate(cx = X(year), r = pmax(R_MIN, R_PER_SQRT * sqrt(deaths)), id = row_number())

# circles as polygons, so radii are exact
th <- seq(0, 2 * pi, length.out = 73)
circ <- b |> slice(rep(seq_len(n()), each = length(th))) |>
  mutate(t = rep(th, nrow(b)), px_x = cx + r * cos(t), px_y = cy + r * sin(t))

# ---- text and line helpers --------------------------------------------------------------
TX <- list(); SEG <- list()
txt <- function(x, y, label, size, colour, hjust = 0, family = "Lato", fontface = "plain")
  TX[[length(TX) + 1]] <<- data.frame(x, y, label = as.character(label), size, colour, hjust, family, fontface)
seg <- function(x, y, colour = "#333333", width = 1.1, arrow = FALSE)
  SEG[[length(SEG) + 1]] <<- data.frame(x, y, colour, width, arrow, group = length(SEG) + 1)
sw <- function(s, size, face = "plain")
  string_width(s, family = "Lato", bold = face == "bold", size = size, res = 720) / 10
pieces <- function(x, y, parts, size, hjust = 0) {   # parts: list(list(text, colour, face))
  w <- sapply(parts, function(p) sw(p[[1]], size, p[[3]])); x0 <- x - hjust * sum(w)
  for (i in seq_along(parts)) txt(x0 + sum(w[seq_len(i - 1)]), y, parts[[i]][[1]], size, parts[[i]][[2]], 0, fontface = parts[[i]][[3]])
}

# ---- header ----
txt(15, 63, "Global deaths from disasters over more than a century", 58, "#3c3c3b", family = "Playfair Display")
txt(17.5, 101, "The size of the bubble represents the estimated annual death toll. The largest years are labeled with this total figure,", 27.9, "#333333")
txt(17.5, 129, "alongside large-scale events that contributed to the majority \u2013 although usually not all \u2013 of these deaths.", 27.9, "#333333")

# ---- axis, row labels ----
for (yr in seq(1900, 2020, 10)) txt(X(yr) + 6.5, 1472, yr, 22.6, "#333333", 0.5)
txt(818, 1509, "Year", 25, "#333333", 0.5, fontface = "bold")
LAB <- list(list("All disasters", 344), list("Droughts", 536), list("Floods", 694), list("Earthquakes", 834),
  list(c("Volcanic", "activity"), c(949, 982)), list("Storms", 1084), list(c("Extreme", "temperature"), c(1174, 1207)),
  list("Landslides", 1298), list("Wildfires", 1400))
for (l in LAB) for (i in seq_along(l[[1]])) txt(201, l[[2]][i], l[[1]][i], 31.5, "#4d4d4d", 1, fontface = "bold")

# ---- annotations (from the shared table) ----
anchor_h <- c(start = 0, middle = 0.5, end = 1)
for (k in seq_len(nrow(notes))) {
  n <- notes[k, ]; lines <- strsplit(n$text, "|", fixed = TRUE)[[1]]; dy <- if (n$kind == "band") 24 else 21.5
  for (i in seq_along(lines)) txt(n$x, n$y + (i - 1) * dy, lines[i], n$size, n$colour, anchor_h[[n$anchor]])
  bb <- b[b$disaster == n$disaster & b$year == n$year, ]
  if (n$kind == "tiny") seg(c(bb$cx, bb$cx), c(n$y + 3, bb$cy - bb$r - 1.5), width = 0.8, arrow = TRUE)
  if (nzchar(n$arrow_from)) {   # quadratic curve from the label to the bubble's edge
    p0 <- as.numeric(strsplit(n$arrow_from, " ")[[1]])
    a <- atan2(p0[2] - bb$cy, p0[1] - bb$cx); p1 <- c(bb$cx + cos(a) * (bb$r + 2.5), bb$cy + sin(a) * (bb$r + 2.5))
    m <- (p0 + p1) / 2; d <- p1 - p0; ctl <- m + n$bend * c(-d[2], d[1])
    t <- seq(0, 1, length.out = 30)
    seg((1-t)^2 * p0[1] + 2*(1-t)*t * ctl[1] + t^2 * p1[1], (1-t)^2 * p0[2] + 2*(1-t)*t * ctl[2] + t^2 * p1[2], arrow = TRUE)
  }
}

# ---- footer ----
pieces(14, 1554, list(list("Data source:", "#6f6f6e", "bold"),
  list(" EM-DAT, CRED / UCLouvain, Brussels, Belgium \u2013 www.emdat.be (D. Guha-Sapir).", "#6f6f6e", "plain")), 20.8)
pieces(13, 1578, list(list("OurWorldinData.org", "#484394", "plain"),
  list(" \u2013 Research and data to make progress against the world\u2019s largest problems.", "#575756", "plain")), 20.8)
pieces(1634.5, 1577, list(list("Licensed under ", "#575756", "plain"), list("CC-BY", "#484394", "plain"),
  list(" by the author Hannah Ritchie.", "#575756", "plain")), 20.8, hjust = 1)

TX <- bind_rows(TX); SEG <- bind_rows(SEG)
grid <- data.frame(x = X(seq(1900, 2020, 10)))

p <- ggplot() +
  annotate("rect", xmin = 0, xmax = W, ymin = 0, ymax = H, fill = "white") +
  annotate("rect", xmin = 10, xmax = 1636, ymin = 184, ymax = 414, fill = "#ebebeb") +
  geom_segment(data = grid, aes(x = x, xend = x, y = 414, yend = 1438), colour = "#f1f1f1", linewidth = lw(1.3)) +
  # every fill first, then every outline on top, so nested years stay visible
  geom_polygon(data = circ, aes(px_x, px_y, group = id, fill = fill), colour = NA) +
  geom_polygon(data = circ, aes(px_x, px_y, group = id, colour = stroke), fill = NA, linewidth = lw(0.8)) +
  geom_path(data = SEG, aes(x, y, group = group, linewidth = lw(width)), colour = "#333333",
            arrow = arrow(length = unit(6.5, "pt"), angle = 24, type = "closed")) +
  geom_text(data = TX, aes(x, y, label = label, colour = colour, hjust = hjust, family = family, fontface = fontface),
            size = px(TX$size), vjust = 0) +
  scale_fill_identity() + scale_colour_identity() + scale_linewidth_identity() +
  scale_y_reverse() + coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE) +
  theme_void() + theme(plot.margin = margin(0, 0, 0, 0))

out <- "plots/global-deaths-from-disasters_r.svg"
svglite(out, width = W / 72, height = H / 72, web_fonts = NULL)
print(p); dev.off()
s <- paste(readLines(out, warn = FALSE), collapse = "\n")
s <- sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), s)
writeLines(s, out)
cat("wrote", out, "\n")