# Global land use for food production: cascading bars in ggplot2.
# Data: land_use.csv (areas and shares as published on the chart; FAO and Poore & Nemecek 2018),
#       land_use_labels.csv / land_use_lines.csv (label layout, shared with the D3 version).
# Layout: the top row is to scale (land = 141 million km² across 1544 px); every other row fills the width
# of the segment(s) it breaks down, split in proportion to the areas (or to the shares for the supply rows).
# Drawn on a pixel canvas (2212 x 1660, y downwards).

library(ggplot2)
library(dplyr)
library(svglite)
library(systemfonts)

W <- 2212; H <- 1660; X0 <- 383.5; K <- 1544 / 141; OCEAN_CLIP <- 2190; INK <- "#5b5b5b"
Y  <- function(y) H - y
px <- function(s) s / ggplot2::.pt
lw <- function(w) w / 0.75 / ggplot2::.pt
ROWS <- list(c(258.5, 435), c(461.5, 638.5), c(664.5, 841), c(867.5, 1044), c(1114.5, 1226.5), c(1288.5, 1400.5))

seg    <- read.csv("data/land_use.csv", encoding = "UTF-8", stringsAsFactors = FALSE)
labels <- read.csv("data/land_use_labels.csv", encoding = "UTF-8", stringsAsFactors = FALSE)
lines  <- read.csv("data/land_use_lines.csv", stringsAsFactors = FALSE)

# ---- layout ----
seg$x0 <- seg$x1 <- seg$y0 <- seg$y1 <- NA_real_; seg$open <- FALSE
for (r in sort(unique(seg$row))) {
  i <- which(seg$row == r); v <- ifelse(is.na(seg$area_million_km2[i]), seg$share_pct[i], seg$area_million_km2[i])
  if (r == 1) { x0 <- X0; widths <- seg$area_million_km2[i] * K }
  else {
    sp <- match(strsplit(seg$spans[i[1]], "+", fixed = TRUE)[[1]], seg$segment)
    x0 <- min(seg$x0[sp]); widths <- (max(seg$x1[sp]) - x0) * v / sum(v)
  }
  seg$x0[i] <- x0 + c(0, head(cumsum(widths), -1)); seg$x1[i] <- x0 + cumsum(widths)
  seg$y0[i] <- ROWS[[r]][1]; seg$y1[i] <- ROWS[[r]][2]
}
seg$open <- seg$x1 > OCEAN_CLIP; seg$x1 <- pmin(seg$x1, OCEAN_CLIP)
closed <- seg[!seg$open, ]; open <- seg[seg$open, ]
OPEN_EDGE <- bind_rows(lapply(seq_len(nrow(open)), function(k) with(open[k, ],
  data.frame(x = c(x1, x0, x0, x1), y = Y(c(y0, y0, y1, y1)), g = k))))

# ---- text ----
TX <- list()
put <- function(x, y, label, size, colour, face = "plain", family = "Lato")
  TX[[length(TX) + 1]] <<- data.frame(x, y = Y(y), label, size, colour, face, family)
sw <- function(s, size, bold = FALSE, family = "Lato") string_width(s, family = family, bold = bold, size = size, res = 720) / 10
rich <- function(x, y, line, size, hjust, colour = INK, sizes = NULL) {   # **x** = bold
  parts <- strsplit(line, "**", fixed = TRUE)[[1]]; b <- seq_along(parts) %% 2 == 0
  w <- mapply(function(p, bb) sw(p, size, bb), parts, b); x <- x - hjust * sum(w)
  for (k in seq_along(parts)) if (nzchar(parts[k])) { put(x, y, parts[k], size, colour, if (b[k]) "bold" else "plain"); x <- x + w[k] }
}
H_ <- c(start = 0, middle = 0.5, end = 1)
for (k in seq_len(nrow(labels))) {
  n <- labels[k, ]; L <- strsplit(n$text, "|", fixed = TRUE)[[1]]
  for (i in seq_along(L)) rich(n$x, n$y + (i - 1) * n$line_gap, L[i], if (i == 1) n$size else n$size_after_first, H_[[n$anchor]])
}
put(45, 116, "Global land use for food production", 82.1, "#2d2e2d", "bold", "Playfair Display")
FOOT <- "#858585"
rich(43.5, 1528, "*Includes fish and seafood from aquaculture, which uses land for feed. With wild fish included, animal products would be 18% of calories and 40% of protein.", 31.2, 0, FOOT)
rich(44, 1575, "**Data sources:** Food and Agriculture Organization of the United Nations (FAO); Poore and Nemecek (2018).", 31.2, 0, FOOT)
rich(42.5, 1619, "**OurWorldinData.org** \u2014 Research and data to make progress against the world\u2019s largest problems.", 28.4, 0, FOOT)
rich(1297.5, 1619, "Licensed under **CC-BY** by the authors **Hannah Ritchie** and **Max Roser.**", 28.4, 0, FOOT)
TX <- bind_rows(TX)

# ---- lines ----
PATHS <- bind_rows(lapply(seq_len(nrow(lines)), function(k) {
  p <- do.call(rbind, lapply(strsplit(strsplit(lines$points[k], ";")[[1]], " "), as.numeric))
  data.frame(x = p[, 1], y = Y(p[, 2]), g = k, dashed = lines$dashed[k] == 1, arrow = lines$arrow[k] == 1) }))

p <- ggplot() +
  annotate("rect", xmin = 0, xmax = W, ymin = 0, ymax = H, fill = "white") +
  annotate("rect", xmin = 11, xmax = 903, ymin = Y(1414), ymax = Y(1101), fill = "#f4eeee") +
  geom_rect(data = seg, aes(xmin = x0, xmax = x1, ymin = Y(y1), ymax = Y(y0), fill = colour)) +
  geom_rect(data = closed, aes(xmin = x0, xmax = x1, ymin = Y(y1), ymax = Y(y0)), fill = NA, colour = INK, linewidth = lw(2.5)) +
  geom_path(data = OPEN_EDGE, aes(x, y, group = g), colour = INK, linewidth = lw(2.5)) +
  geom_path(data = filter(PATHS, dashed), aes(x, y, group = g), colour = INK, linewidth = lw(1.3), linetype = "54") +   # ~6 px dash, 5 px gap
  geom_path(data = filter(PATHS, !dashed, !arrow), aes(x, y, group = g), colour = INK, linewidth = lw(1.6)) +
  geom_path(data = filter(PATHS, arrow), aes(x, y, group = g), colour = INK, linewidth = lw(1.6),
            arrow = arrow(length = unit(9, "pt"), angle = 22, type = "closed")) +
  geom_text(data = TX, aes(x, y, label = label, colour = colour, fontface = face, family = family), size = px(TX$size), hjust = 0, vjust = 0) +
  scale_fill_identity() + scale_colour_identity() +
  coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE) +
  theme_void() + theme(plot.margin = margin(0, 0, 0, 0))

out <- "plots/global-land-use-for-food_r.svg"
svglite(out, width = W / 72, height = H / 72, web_fonts = NULL)
print(p); dev.off()
s <- paste(readLines(out, warn = FALSE), collapse = "\n")
s <- sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), s)
writeLines(s, out)
cat("wrote", out, "\n")