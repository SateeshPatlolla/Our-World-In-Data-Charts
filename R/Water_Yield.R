# The impact of water availability on crop yields: dot-and-whisker chart in ggplot2.
# Data: water_yield.csv (values read from the published Our World in Data chart; Rezaei et al. 2023).
# Drawn on a pixel canvas (1680 x 2207, y downwards) so the layout matches the D3 version.

library(ggplot2)
library(dplyr)
library(svglite)
library(systemfonts)

d <- read.csv("data/water_yield.csv")

W <- 1680; H <- 2207
px <- function(s) s / ggplot2::.pt
lw <- function(w) w / 0.75 / ggplot2::.pt
INK <- "#323232"; MUTED <- "#848588"
COLOUR <- c(C3 = "#be272e", C4 = "#3d6c8a")

# panel layout (px): axis maps the % domain to a pixel range; rows give each crop's centre y
panels <- list(
  "Drought stress" = list(box = c(74, 206, 1598, 1156), title = c(99.5, 268), dom = c(-40, 0), rng = c(504, 1464.3),
    ticks = c(-40, -30, -20, -10, 0), grid = c(366, 985), zero = c(361, 985), labelX = 280, tickY = 1032.5, axisTitle = c(863, 1111.5),
    rows = c(Wheat = 412.8, Rice = 537.8, Maize = 659.3, Millet = 785.1, Sorghum = 913.2)),
  "Waterlogging" = list(box = c(74, 1191, 1598, 2007), title = c(103, 1256), dom = c(-75, 0), rng = c(558.9, 1473.7),
    ticks = c(-75, -50, -25, 0), grid = c(1288, 1845), zero = c(1285, 1845), labelX = 301, tickY = 1887.5, axisTitle = c(890, 1969),
    rows = c(Wheat = 1353.8, Maize = 1487.4, Millet = 1624.1, Sorghum = 1761.9)))
sx <- function(P, v) P$rng[1] + (v - P$dom[1]) / diff(P$dom) * diff(P$rng)

TX <- list(); LN <- list(); BOX <- list(); DOT <- list()
txt <- function(x, y, label, size, colour, hjust = 0, family = "Lato", fontface = "plain")
  TX[[length(TX) + 1]] <<- data.frame(x, y, label = as.character(label), size, colour, hjust, family, fontface)
ln <- function(x1, x2, y1, y2, colour, width) LN[[length(LN) + 1]] <<- data.frame(x1, x2, y1, y2, colour, width)
sw <- function(s, size, face = "plain") string_width(s, family = "Lato", bold = face == "bold", size = size, res = 720) / 10
pieces <- function(x, y, parts, size) {   # parts: list(list(text, colour, face))
  w <- sapply(parts, function(p) sw(p[[1]], size, p[[3]]))
  for (i in seq_along(parts)) txt(x + sum(w[seq_len(i - 1)]), y, parts[[i]][[1]], size, parts[[i]][[2]], 0, fontface = parts[[i]][[3]])
}

# ---- header ----
txt(44.5, 92, "The impact of water availability on crop yields", 67.4, "#2d2d2d", family = "Playfair Display")
pieces(51.5, 152, list(list("C3 crops are shown in ", INK, "plain"), list("red", COLOUR[["C3"]], "bold"),
  list(", C4 crops in ", INK, "plain"), list("blue", "#0b466a", "bold"), list(".", INK, "plain")), 44.7)

# ---- panels ----
for (s in names(panels)) {
  P <- panels[[s]]
  BOX[[length(BOX) + 1]] <- data.frame(xmin = P$box[1], ymin = P$box[2], xmax = P$box[3], ymax = P$box[4])
  txt(P$title[1], P$title[2], s, 53, "#000000", fontface = "bold")
  if (s == "Drought stress") txt(96.5, 321.5, "Water availability is reduced by 40% to 50%, on average", 39.9, INK)
  for (v in P$ticks) {
    if (v != 0) ln(sx(P, v), sx(P, v), P$grid[1], P$grid[2], "#ededed", 1.5)
    txt(sx(P, v), P$tickY, paste0(v, "%"), 38.2, INK, 0.5)
  }
  ln(sx(P, 0), sx(P, 0), P$zero[1], P$zero[2], "#666666", 2.5)
  txt(P$axisTitle[1], P$axisTitle[2], "Yield decline", 43.2, INK, 0.5)
  for (k in which(d$stress == s)) {
    r <- d[k, ]; y <- P$rows[[r$crop]]; col <- COLOUR[[r$pathway]]
    txt(P$labelX, y + 13.5, r$crop, 46.4, INK, 1)
    ln(sx(P, r$ci_low_pct), sx(P, r$ci_high_pct), y, y, col, 3)
    for (v in c(r$ci_low_pct, r$ci_high_pct)) ln(sx(P, v), sx(P, v), y - 10, y + 10, col, 3)
    DOT[[length(DOT) + 1]] <- data.frame(x = sx(P, r$yield_change_pct), y = y, colour = col)
  }
}

# ---- footer ----
pieces(32.5, 2062.5, list(list("Note:", MUTED, "bold"),
  list(" Based on a meta-analysis of tens to hundreds of experiments per crop on responses to changes in climatic conditions.", MUTED, "plain")), 28.9)
pieces(31, 2106, list(list("Source:", MUTED, "bold"),
  list(" Adapted from Rezaei et al. (2023). Climate change impacts on crop yields. Nature Reviews Earth & Environment.", MUTED, "plain")), 28.9)
txt(31.5, 2145, "OurWorldinData.org \u2014 Research and data to make progress against", 28.5, MUTED)
txt(31.5, 2178.5, "the world\u2019s largest problems.", 28.5, MUTED)
txt(1648, 2148, "Licensed under CC-BY by the", 28.5, MUTED, 1)
txt(1648, 2182, "author Hannah Ritchie.", 28.5, MUTED, 1)

TX <- bind_rows(TX); LN <- bind_rows(LN); BOX <- bind_rows(BOX); DOT <- bind_rows(DOT)
th <- seq(0, 2 * pi, length.out = 73)   # dots as exact 25 px circles
CIRC <- DOT |> mutate(id = row_number()) |> slice(rep(seq_len(n()), each = length(th))) |>
  mutate(px_x = x + 25 * cos(rep(th, nrow(DOT))), px_y = y + 25 * sin(rep(th, nrow(DOT))))

p <- ggplot() +
  annotate("rect", xmin = 0, xmax = W, ymin = 0, ymax = H, fill = "#f7f6f1") +
  geom_rect(data = BOX, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax), fill = "white") +
  geom_segment(data = LN, aes(x = x1, xend = x2, y = y1, yend = y2, colour = colour, linewidth = lw(width)), lineend = "butt") +
  geom_polygon(data = CIRC, aes(px_x, px_y, group = id, fill = colour)) +
  geom_text(data = TX, aes(x, y, label = label, colour = colour, hjust = hjust, family = family, fontface = fontface),
            size = px(TX$size), vjust = 0) +
  scale_fill_identity() + scale_colour_identity() + scale_linewidth_identity() +
  scale_y_reverse() + coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE) +
  theme_void() + theme(plot.margin = margin(0, 0, 0, 0))

out <- "plots/water-availability-crop-yields_r.svg"
svglite(out, width = W / 72, height = H / 72, web_fonts = NULL)
print(p); dev.off()
s <- paste(readLines(out, warn = FALSE), collapse = "\n")
s <- sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), s)
writeLines(s, out)
cat("wrote", out, "\n")