# Self-reported life satisfaction vs. GDP per capita (Our World in Data) — ggplot2 rebuild, written to SVG.
#
# Input: happiness_vs_gdp_2024.csv  (made from the OWID data package gdp-vs-happiness.csv)
#   one row per country for 2024 with both values; Bhutan has no survey after 2018, so its 2018 row is used.
#   life_satisfaction: Cantril ladder (0-10), Wellbeing Research Centre / World Happiness Report
#   gdp_per_capita:    GDP per capita, PPP, international-$ at 2021 prices (World Bank et al.)
#
# Drawn on a 598 × 602 px canvas (y down), in the original screenshot's coordinates shifted by (−22, −10),
# so it lines up with the D3 version.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(shadowtext); library(systemfonts); library(svglite) })

W <- 598; H <- 602; OX <- -22; OY <- -10
INK <- "#272827"; GREY <- "#5b5c5b"; MUTED <- "#7f807f"; GRID <- "#cfcfcf"; DOT <- "#cccccc"
BLUE <- "#47669b"; CRIMSON <- "#950038"
px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt

# scales (original pixel coordinates): log x from $650 to $150,000, linear y from 1 to 8
xs <- function(v) 60 + (log10(v) - log10(650)) / (log10(150000) - log10(650)) * 548
ys <- function(v) 485 - (v - 1) / 7 * 291

hl_side <- c(Vietnam = "right", Ecuador = "left", Indonesia = "right", Bhutan = "left", `Sri Lanka` = "right", Lebanon = "right")
d <- read.csv("data/happiness_vs_gdp_2024.csv") |>
  mutate(x = xs(gdp_per_capita) + OX, y = ys(life_satisfaction) + OY,
         side = hl_side[country], col = ifelse(country == "Bhutan", CRIMSON, BLUE))
grey <- filter(d, is.na(side)); hl <- filter(d, !is.na(side))

circle <- function(cx, cy, r, n = 48) { t <- seq(0, 2 * pi, length.out = n + 1)[-1]; data.frame(x = cx + r * cos(t), y = cy + r * sin(t)) }
circles <- function(df, r) bind_rows(lapply(seq_len(nrow(df)), function(i) cbind(circle(df$x[i], df$y[i], r), id = i, col = df$col[i])))

# text placed in pieces (bold / coloured words inside a line), each piece measured with the real font
# (spaces at piece edges are dropped from the drawn text and added as the regular font's space width)
piece_w <- function(txt, size, bold) string_width(txt, family = "Lato", weight = if (bold) "bold" else "normal", size = size, res = 720) / 10   # high res: avoids hinting/rounding at small sizes
pieces <- function(x, y, parts, size, halo = FALSE) {
  # parts: list of c(text, colour, bold "1"/"0")
  sp <- piece_w("a a", size, FALSE) - piece_w("aa", size, FALSE)
  lead <- vapply(parts, function(p) grepl("^ ", p[1]), logical(1)) * sp
  w <- vapply(parts, function(p) piece_w(trimws(p[1]), size, p[3] == "1") + grepl(" $", p[1]) * sp, numeric(1))
  x0 <- x + c(0, cumsum(lead + w)[-length(w)]) + lead
  lapply(seq_along(parts), function(i) {
    args <- list(x = x0[i] + OX, y = y + OY, label = trimws(parts[[i]][1]), hjust = 0, vjust = 0, size = px(size), family = "Lato",
                 fontface = if (parts[[i]][3] == "1") "bold" else "plain", colour = parts[[i]][2])
    if (halo) do.call(annotate, c("shadowtext", args, bg.colour = "white", bg.r = 0.12)) else do.call(annotate, c("text", args))
  })
}
txt <- function(x, y, label, size, colour = GREY, hjust = 0, family = "Lato", fontface = "plain", vjust = 0)
  annotate("text", x = x + OX, y = y + OY, label = label, hjust = hjust, vjust = vjust, size = px(size),
           family = family, fontface = fontface, colour = colour)

# arrow: cubic Bézier from the end of "higher" to Vietnam's ring, with a two-stroke head
vn <- filter(d, country == "Vietnam"); vx <- vn$x - OX; vy <- vn$y - OY
A <- c(318, 246); C1 <- c(338, 246); C2 <- c(vx - 12, vy - 20); B <- c(vx - 6, vy - 7.5)
tt <- seq(0, 1, length.out = 40)
bez <- data.frame(x = (1 - tt)^3 * A[1] + 3 * (1 - tt)^2 * tt * C1[1] + 3 * (1 - tt) * tt^2 * C2[1] + tt^3 * B[1],
                  y = (1 - tt)^3 * A[2] + 3 * (1 - tt)^2 * tt * C1[2] + 3 * (1 - tt) * tt^2 * C2[2] + tt^3 * B[2])
ang <- atan2(B[2] - C2[2], B[1] - C2[1])
head <- data.frame(x = c(B[1] - 6 * cos(ang + 0.45), B[1], B[1] - 6 * cos(ang - 0.45)),
                   y = c(B[2] - 6 * sin(ang + 0.45), B[2], B[2] - 6 * sin(ang - 0.45)))

p <- ggplot() +
  # grid
  annotate("segment", x = 64 + OX, xend = 608 + OX, y = ys(1:8) + OY, yend = ys(1:8) + OY,
           colour = GRID, linewidth = lw(1), linetype = "43") +
  annotate("segment", x = xs(c(1e3, 1e4, 1e5)) + OX, xend = xs(c(1e3, 1e4, 1e5)) + OX, y = 194 + OY, yend = 485 + OY,
           colour = GRID, linewidth = lw(1), linetype = "43") +
  txt(57, ys(1:8), 1:8, 15.5, hjust = 1, vjust = 0.5) +
  txt(xs(c(1e3, 1e4, 1e5)), 508, c("$1,000", "$10,000", "$100,000"), 15.5, hjust = 0.5) +
  txt(44, 171, "Life satisfaction (0-10)", 15.5, fontface = "bold") +
  txt(334, 535, "GDP per capita", 16, hjust = 0.5, fontface = "bold") +
  txt(334, 551, "adjusted for price differences across countries", 12.5, hjust = 0.5) +
  # all countries
  geom_polygon(data = circles(grey, 5), aes(x, y, group = id), fill = DOT, alpha = 0.6) +
  # annotation
  pieces(143, 213, list(c("A number of countries", GREY, "0")), 15, halo = TRUE) +
  pieces(143, 232, list(c("with similar GDP per capita", GREY, "0")), 15, halo = TRUE) +
  pieces(143, 251, list(c("to ", GREY, "0"), c("Bhutan", CRIMSON, "1"), c(" report higher", GREY, "0")), 15, halo = TRUE) +
  pieces(143, 270, list(c("levels of life satisfaction", GREY, "0")), 15, halo = TRUE) +
  annotate("path", x = bez$x + OX, y = bez$y + OY, colour = "#555555", linewidth = lw(1)) +
  annotate("path", x = head$x + OX, y = head$y + OY, colour = "#555555", linewidth = lw(1)) +
  # highlighted countries: white disc + faint ring, solid centre, bold label with a white halo
  geom_polygon(data = circles(hl, 7.5), aes(x, y, group = id, colour = I(scales::alpha(col, 0.6))), fill = "white", linewidth = lw(1.3)) +
  geom_polygon(data = circles(hl, 4.2), aes(x, y, group = id, fill = I(col))) +
  geom_shadowtext(data = hl, aes(x + ifelse(side == "right", 11, -11), y, label = country, colour = I(col),
                                 hjust = ifelse(side == "right", 0, 1)),
                  vjust = 0.5, size = px(16), family = "Lato", fontface = "bold", bg.colour = "white", bg.r = 0.12) +
  # header
  txt(44, 50 + c(0, 33.5), c("Self-reported life satisfaction vs.", "GDP per capita"), 28.5, INK, family = "Playfair Display SemiBold") +
  txt(44, 107 + c(0, 21), c("Self-reported life satisfaction is measured on a scale from 0-10,", "where 10 is the highest score."), 16.5) +
  # footer
  pieces(44, 581, list(c("Note: ", MUTED, "1"), c("Data for 2024. Bhutan is shown for 2018, its latest survey year.", MUTED, "0")), 13) +
  pieces(44, 601, list(c("Data source: ", MUTED, "1"), c("Wellbeing Research Centre (2026); World Bank et al. (2026)", MUTED, "0")), 14.5) +
  txt(608, 601, "CC BY", 14.5, MUTED, hjust = 1) +
  scale_y_reverse() +
  coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE, clip = "on") +
  theme_void() +
  theme(plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/life-satisfaction-vs-gdp_ggplot.svg"
svglite(out, width = W / 72, height = H / 72); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)