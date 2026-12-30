# Who emits the most CO2? Treemap of 2017 emissions by country, grouped by continent (ggplot2).
# Data: co2_2017.csv (Global Carbon Project via Our World in Data; EU members grouped as "EU-28", Turkey in Europe).
# Layout: the same as the D3 version. Continent blocks are sliced in proportion to their totals (Asia left;
# a top band for North America and Europe; a bottom band for Africa, South America, Oceania and aviation & shipping),
# and countries are squarified inside each block with a port of d3.treemapSquarify.
# Drawn on a pixel canvas (2000 x 1826, y downwards).

library(ggplot2)
library(dplyr)
library(svglite)
library(systemfonts)

W <- 2000; H <- 1826; WORLD <- 36153.262            # world total 2017, million tonnes (shares are of this)
px <- function(s) s / ggplot2::.pt
LIGHT <- "Lato Light"; SERIF <- "Playfair Display"

d <- read.csv("data/co2_2017.csv", encoding = "UTF-8", stringsAsFactors = FALSE)
blocks <- data.frame(
  name = c("Asia", "North America", "Europe", "Africa", "South America", "Oceania", "International aviation & shipping"),
  fill = c("#ec3324", "#079353", "#fdb414", "#005a9f", "#95cc6e", "#7c51a1", "#989897"),
  ink  = c("#bf1e2e", "#079353", "#fdb813", "#275cab", "#72b24c", "#6c4099", NA))
blocks$value <- sapply(blocks$name, function(k) sum(d$co2_mt[d$continent == k]))
B <- split(blocks, blocks$name)

# ---- continent blocks ----
X0 <- 62; X1 <- 1940; Y0 <- 308; Y1 <- 1459; G1 <- 6; G2 <- 9; G3 <- 8
total <- sum(blocks$value); rest <- total - B$Asia$value
aw <- (X1 - X0 - G1) * B$Asia$value / total; rx0 <- X0 + aw + G1; rw <- X1 - rx0
pos <- list(Asia = c(X0, Y0, X0 + aw, Y1))
top_row <- c("North America", "Europe"); bottom <- c("Africa", "South America", "Oceania", "International aviation & shipping")
topV <- sum(sapply(top_row, function(k) B[[k]]$value)); th <- (Y1 - Y0 - G2) * topV / rest
cx <- rx0; for (k in top_row) { w <- (rw - G2) * B[[k]]$value / topV; pos[[k]] <- c(cx, Y0, cx + w, Y0 + th); cx <- cx + w + G2 }
botV <- sum(sapply(bottom, function(k) B[[k]]$value)); cx <- rx0
for (k in bottom) { w <- (rw - 3 * G3) * B[[k]]$value / botV; pos[[k]] <- c(cx, Y0 + th + G2, cx + w, Y1); cx <- cx + w + G3 }

# ---- d3.treemapSquarify, ported (golden-ratio target, values sorted largest first) ----
squarify <- function(v, x0, y0, x1, y1, ratio = (1 + sqrt(5)) / 2) {
  n <- length(v); out <- matrix(NA_real_, n, 4); value <- sum(v); i0 <- 1
  while (i0 <= n) {
    dx <- x1 - x0; dy <- y1 - y0; i1 <- i0
    sumV <- v[i1]; minV <- maxV <- sumV
    alpha <- max(dy / dx, dx / dy) / (value * ratio); beta <- sumV^2 * alpha
    minR <- max(maxV / beta, beta / minV); i1 <- i1 + 1
    while (i1 <= n) {
      nv <- v[i1]; s2 <- sumV + nv; mn <- min(minV, nv); mx <- max(maxV, nv)
      beta <- s2^2 * alpha; nr <- max(mx / beta, beta / mn)
      if (nr > minR) break
      sumV <- s2; minV <- mn; maxV <- mx; minR <- nr; i1 <- i1 + 1
    }
    idx <- i0:(i1 - 1)
    if (dx < dy) {                       # dice: a row across the top
      yb <- if (value > 0) y0 + dy * sumV / value else y1
      xs <- x0 + c(0, cumsum(v[idx])) * (x1 - x0) / sumV
      out[idx, ] <- cbind(head(xs, -1), y0, tail(xs, -1), yb); y0 <- yb
    } else {                             # slice: a column down the left
      xb <- if (value > 0) x0 + dx * sumV / value else x1
      ys <- y0 + c(0, cumsum(v[idx])) * (y1 - y0) / sumV
      out[idx, ] <- cbind(x0, head(ys, -1), xb, tail(ys, -1)); x0 <- xb
    }
    value <- value - sumV; i0 <- i1
  }
  out
}
tiles <- bind_rows(lapply(blocks$name, function(k) {
  t <- d[d$continent == k, ] |> arrange(desc(co2_mt)); p <- pos[[k]]
  r <- squarify(t$co2_mt, 0, 0, p[3] - p[1], p[4] - p[2])
  cbind(t, x0 = p[1] + r[, 1], y0 = p[2] + r[, 2], x1 = p[1] + r[, 3], y1 = p[2] + r[, 4], fill = B[[k]]$fill)
}))

# ---- text helpers (subscript ₂ drawn as a small, lowered "2") ----
TX <- list()
put <- function(x, y, label, size, colour, hjust = 0, family = LIGHT)
  TX[[length(TX) + 1]] <<- data.frame(x, y = H - y, label = as.character(label), size, colour, hjust, family)
sw <- function(s, size, family = LIGHT) string_width(s, family = family, size = size, res = 720) / 10
tw <- function(s, size, family = LIGHT) {    # width including a ₂ subscript
  parts <- strsplit(s, "\u2082", fixed = TRUE)[[1]]
  sum(sapply(parts, function(p) sw(p, size, family))) + (length(parts) - 1 + grepl("\u2082$", s)) * sw("2", size * 0.6, family)
}
text <- function(x, y, s, size, colour, hjust = 0, family = LIGHT, sub = c(0.6, 0.22)) {
  parts <- strsplit(s, "\u2082", fixed = TRUE)[[1]]; if (grepl("\u2082$", s)) parts <- c(parts, "")
  x <- x - hjust * tw(s, size, family)
  for (i in seq_along(parts)) {
    if (i > 1) { put(x, y + size * sub[2], "2", size * sub[1], colour, 0, family); x <- x + sw("2", size * sub[1], family) }
    if (nzchar(parts[i])) { put(x, y, parts[i], size, colour, 0, family); x <- x + sw(parts[i], size, family) }
  }
}

# ---- header ----
text(17, 81.5, "Who emits the most CO\u2082?", 79.6, "#2d2e2d", family = SERIF, sub = c(0.4, 0.05))
text(17, 118.5, sprintf("Global carbon dioxide (CO\u2082) emissions were %.1f billion tonnes in 2017.", WORLD / 1000), 34, "#6d6d6d", family = SERIF, sub = c(0.6, 0.12))

# ---- tile labels (same rules as the D3 version) ----
fmtPct <- function(p) if (p >= 10) sprintf("%d%%", round(p)) else if (p >= 1) sprintf("%.1f%%", p) else paste0(signif(p, 2), "%")
fmtVal <- function(v) if (v >= 1000) sprintf("%.1f billion tonnes", v / 1000) else sprintf("%dM tonnes", round(v))
for (k in seq_len(nrow(tiles))) {
  t <- tiles[k, ]; w <- t$x1 - t$x0; h <- t$y1 - t$y0; big <- t$share_global_pct >= 9
  N <- strsplit(t$label, "|", fixed = TRUE)[[1]]
  nw <- function(s) max(sapply(N, function(n) tw(n, s))); nh <- function(s) (length(N) - 1) * s
  L2 <- if (big) paste(fmtVal(t$co2_mt), "CO\u2082") else fmtVal(t$co2_mt)
  L3 <- if (big) paste(fmtPct(t$share_global_pct), "global emissions") else fmtPct(t$share_global_pct)
  ratio <- if (big) 0.55 else 0.68; cap <- if (big) 66 else 40; lab <- NULL
  for (s in seq(cap, 9, by = -0.5)) {
    pad <- max(2, 0.12 * s); sl <- s * ratio
    if (nw(s) <= w - 2 * pad && max(tw(L2, sl), tw(L3, sl)) <= w - 2 * pad && pad + 0.78 * s + nh(s) + 2 * 1.05 * sl + 0.3 * sl <= h) {
      lab <- list(s = s, sl = sl, pad = pad, full = TRUE); break }
  }
  if (is.null(lab)) for (s in seq(min(cap, 24), 6, by = -0.5)) {
    pad <- max(1.5, 0.12 * s); if (nw(s) <= w - 2 * pad && pad + 0.95 * s + nh(s) <= h) { lab <- list(s = s, pad = pad, full = FALSE); break }
  }
  if (is.null(lab)) next
  y0 <- t$y0 + lab$pad + 0.78 * lab$s
  for (i in seq_along(N)) text(t$x0 + lab$pad, y0 + (i - 1) * lab$s, N[i], lab$s, "#ffffff")
  y <- y0 + (length(N) - 1) * lab$s
  if (lab$full) { text(t$x0 + lab$pad, y + 1.05 * lab$sl, L2, lab$sl, "#ffffff"); text(t$x0 + lab$pad, y + 2.1 * lab$sl, L3, lab$sl, "#ffffff") }
}

# ---- continent headings ----
cFmt <- function(v) if (v >= 10000) sprintf("%d", round(v / 1000)) else sprintf("%.1f", v / 1000)
heading <- function(k) c(k, paste(cFmt(B[[k]]$value), "billion tonnes CO\u2082"), paste(fmtPct(B[[k]]$value / WORLD * 100), "global emissions"))
for (k in c("Asia", "North America", "Europe")) { L <- heading(k); dx <- if (k == "North America") 0 else 4; x <- pos[[k]][1] + dx
  text(x, 205.5, L[1], 66.8, B[[k]]$ink); text(x + 4, 251, L[2], 46.3, B[[k]]$ink); text(x + 2, 297, L[3], 46.3, B[[k]]$ink) }
for (a in list(list("Africa", 1229, 1), list("South America", pos[["South America"]][3], 1), list("Oceania", pos[["Oceania"]][1] + 14, 0))) {
  L <- heading(a[[1]]); col <- B[[a[[1]]]]$ink
  text(a[[2]], 1500, L[1], 45.9, col, a[[3]]); text(a[[2]], 1534, L[2], 35, col, a[[3]]); text(a[[2]], 1569, L[3], 35, col, a[[3]]) }

# ---- footer ----
NOTE <- "#6d6e71"; SRC <- "#87888b"
text(19.5, 1640, "Shown are national production-based emissions in 2017. Production-based emissions measure CO\u2082 produced domestically from fossil fuel combustion and cement,", 25.8, NOTE)
text(19.5, 1667, "and do not adjust for emissions embedded in trade (i.e. consumption-based).", 25.8, NOTE)
text(20.5, 1720, "Figures for the 28 countries in the European Union have been grouped as the \u2018EU-28\u2019 since international targets and negotiations are typically set as a collaborative target", 25.8, NOTE)
text(20.5, 1747, "between EU countries. Values may not sum to 100% due to rounding.", 25.8, NOTE)
text(14.5, 1784.5, "Data source: Global Carbon Project (GCP).", 26.2, SRC)
pieces <- function(x, y, parts, size, hjust = 0) {
  w <- sapply(parts, function(p) sw(p[[1]], size)); x <- x - hjust * sum(w)
  for (p in parts) { put(x, y, p[[1]], size, p[[2]]); x <- x + sw(p[[1]], size) } }
pieces(11, 1813.5, list(list("This is a visualization from ", SRC), list("OurWorldinData.org", "#4b53a4"),
  list(", where you find data and research on how the world is changing.", SRC)), 26.2)
pieces(1986, 1813.5, list(list("Licensed under ", "#88898c"), list("CC-BY", "#4c55a5"), list(" by the author Hannah Ritchie.", "#88898c")), 26.2, hjust = 1)
TX <- bind_rows(TX)

p <- ggplot() +
  annotate("rect", xmin = 0, xmax = W, ymin = 0, ymax = H, fill = "white") +
  geom_rect(data = tiles, aes(xmin = x0, xmax = x1, ymin = H - y1, ymax = H - y0, fill = fill), colour = "white", linewidth = 1.5 / 0.75 / .pt) +
  geom_text(data = TX, aes(x, y, label = label, colour = colour, hjust = hjust, family = family), size = px(TX$size), vjust = 0) +
  scale_fill_identity() + scale_colour_identity() +
  coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE) +
  theme_void() + theme(plot.margin = margin(0, 0, 0, 0))

out <- "plots/who-emits-the-most-co2_r.svg"
svglite(out, width = W / 72, height = H / 72, web_fonts = NULL)
print(p); dev.off()
s <- paste(readLines(out, warn = FALSE), collapse = "\n")
s <- sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), s)
writeLines(s, out)
cat("wrote", out, "\n")