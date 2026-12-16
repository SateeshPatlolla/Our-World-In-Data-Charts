# The income gap between the US and other countries, before and after adjusting for living costs
# (Our World in Data, Bertha Rohenkohl and Pablo Arriagada) — ggplot2 rebuild, written to SVG.
#
# Input: gdp_per_capita_2023.csv — GDP per capita in 2023 (constant 2021 prices) in international-$ and market US$,
#        the values published in the original chart (World Bank, 2025).
#
# Drawn on a 1106 × 830 px canvas (y down) with the same coordinates as the D3 version.
# Text widths (needed to place the connector lines) are measured with the real fonts via systemfonts.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(systemfonts); library(svglite) })

W <- 1106; H <- 830
BG <- "#fbf9f3"; INK <- "#2d2e2d"; GREY <- "#5b5b5b"; LABEL <- "#58595b"; MUTED <- "#858585"; GRID <- "#dddddd"
GREEN <- "#456b3d"; BLUE <- "#5287c6"; GREEN_TXT <- "#466c3f"; BLUE_TXT <- "#5389c9"; GREEN_DARK <- "#18470f"; BLUE_DARK <- "#286bbb"
GREEN_LINE <- "#a0b299"; BLUE_LINE <- "#a7c1de"; US_LINE <- "#ab3269"
px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt

xs <- function(v) 96.1 + v / 80000 * (1056.4 - 96.1)
ROW0 <- 161.3; STEP <- 98.9; BH <- 30.6; GAP <- 33.2
fmt <- function(v) formatC(v, format = "d", big.mark = ",")

d <- read.csv("data/gdp_per_capita_2023.csv")
us <- d[d$country == "United States", ]
usX <- xs(us$gdp_per_capita_int_dollars)

# ---- text helpers ----
tw <- function(txt, size, bold = FALSE) string_width(txt, family = "Lato", weight = if (bold) "bold" else "normal", size = size, res = 720) / 10
sp <- function(size) tw("a a", size) - tw("aa", size)
# a line made of styled pieces (list of c(text, colour, "1" for bold)); anchor "start" or "end"; returns layers + extent
rich <- function(x, y, parts, size, anchor = "start", vjust = 0) {
  lead <- vapply(parts, function(p) grepl("^ ", p[1]), logical(1)) * sp(size)
  w <- vapply(parts, function(p) tw(trimws(p[1]), size, p[3] %in% "1") + grepl(" $", p[1]) * sp(size), numeric(1))
  total <- sum(lead + w); xstart <- if (anchor == "end") x - total else x
  x0 <- xstart + c(0, cumsum(lead + w)[-length(w)]) + lead
  layers <- lapply(seq_along(parts), function(i)
    annotate("text", x = x0[i], y = y, label = trimws(parts[[i]][1]), hjust = 0, vjust = vjust, size = px(size), family = "Lato",
             fontface = if (parts[[i]][3] %in% "1") "bold" else "plain", colour = parts[[i]][2]))
  list(layers = layers, x0 = xstart, x1 = xstart + total)
}
txt <- function(x, y, label, size, colour, hjust = 0, vjust = 0, fontface = "plain", family = "Lato")
  annotate("text", x = x, y = y, label = label, hjust = hjust, vjust = vjust, size = px(size), family = family, fontface = fontface, colour = colour)
seg <- function(x1, x2, y, colour) annotate("segment", x = x1, xend = x2, y = y, yend = y, colour = colour, linewidth = lw(1))
head <- function(tx, ty, dir, colour)       # open chevron; dir −1 points left, +1 points right
  annotate("path", x = tx - dir * c(5.5, 0, 5.5), y = ty + c(-3.6, 0, 3.6), colour = colour, linewidth = lw(1))

layers <- list()
add <- function(...) layers <<- c(layers, list(...))

# ---- bars + labels + connectors ----
series <- list(
  list(key = "gdp_per_capita_int_dollars", fill = GREEN, txt = GREEN_TXT, line = GREEN_LINE, unit = "int-$", dy = 0),
  list(key = "gdp_per_capita_market_dollars", fill = BLUE, txt = BLUE_TXT, line = BLUE_LINE, unit = "US$", dy = GAP))
bars <- list()
for (i in seq_len(nrow(d))) for (s in series) {
  r <- d[i, ]; v <- r[[s$key]]; y <- ROW0 + (i - 1) * STEP + s$dy; cy <- y + BH / 2; end <- xs(v); isUS <- r$country == "United States"
  bars[[length(bars) + 1]] <- data.frame(xmin = xs(0), xmax = end, ymin = y, ymax = y + BH, fill = s$fill)
  label <- paste((if (isUS && s$unit == "int-$") "international-$" else s$unit), fmt(v))
  lwid <- tw(label, 18.5); inside <- lwid + 16 < end - xs(0)
  if (inside) {
    add(txt(end - 10.5, cy, label, 18.5, "white", hjust = 1, vjust = 0.5)); start <- end + 2.5
  } else {
    add(seg(end + 2.5, end + 16, cy, s$line), head(end + 2.5, cy, -1, s$line), txt(end + 20, cy, label, 18.5, LABEL, vjust = 0.5))
    start <- end + 20 + lwid + 4
  }
  if (isUS || r$country == "Spain") next
  k <- round(us[[s$key]] / v)
  parts <- if (r$country == "Brazil") list(c(sprintf("%d times poorer", k), s$txt, "1"), c(" than the US ", GREY, "0"), c(paste("in", s$unit), s$txt, "1"))
           else list(c(sprintf("%d times poorer in %s", k, s$unit), s$txt, "1"))
  a <- rich(959, cy, parts, 18.5, "end", vjust = 0.5)
  add(a$layers, seg(start, a$x0 - 4, cy, s$line), seg(963, usX - 2.5, cy, s$line), head(usX - 2.5, cy, 1, s$line))
  if (inside) add(head(start, cy, -1, s$line))
}
bars <- bind_rows(bars)

# curved arrow of the US note
tt <- seq(0, 1, length.out = 30); P0 <- c(940, 257.5); P1 <- c(962, 258); P2 <- c(974, 248); P3 <- c(983, 234)
bz <- sapply(1:2, function(j) (1 - tt)^3 * P0[j] + 3 * (1 - tt)^2 * tt * P1[j] + 3 * (1 - tt) * tt^2 * P2[j] + tt^3 * P3[j])
ang <- atan2(P3[2] - P2[2], P3[1] - P2[1])

names_lines <- list("United States" = c("United", "States"), "Burkina Faso" = c("Burkina", "Faso"))
clab <- bind_rows(lapply(seq_len(nrow(d)), function(i) {
  l <- if (d$country[i] %in% names(names_lines)) names_lines[[d$country[i]]] else d$country[i]
  mid <- ROW0 + (i - 1) * STEP + (GAP + BH) / 2
  data.frame(label = l, y = mid + (seq_along(l) - 1 - (length(l) - 1) / 2) * 22.3)
}))
ticks <- seq(0, 80000, 10000)

p <- ggplot() +
  annotate("segment", x = xs(ticks[-1]), xend = xs(ticks[-1]), y = 141.5, yend = 637.5, colour = GRID, linewidth = lw(1), linetype = "43") +
  annotate("segment", x = xs(0), xend = xs(0), y = 141.5, yend = 637.5, colour = "#bebebe", linewidth = lw(1)) +
  geom_rect(data = bars, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax, fill = I(fill))) +
  layers +
  annotate("segment", x = usX, xend = usX, y = 141.5, yend = 637.5, colour = US_LINE, linewidth = lw(1), linetype = "13") +
  # axis
  txt(xs(ticks), 660, paste0("$", fmt(ticks)), 18.5, MUTED, hjust = 0.5) +
  txt(580, 693.5, "GDP per capita", 18.5, "#7f7f7f", hjust = 0.5, fontface = "bold") +
  geom_text(data = clab, aes(85.5, y, label = label), hjust = 1, vjust = 0.5, size = px(18.5), family = "Lato", fontface = "bold", colour = LABEL) +
  # US note
  rich(772, 251.5, list(c("For the US, the", GREY, "0")), 18.5)$layers +
  rich(772, 273.8, list(c("benchmark, ", GREY, "0"), c("the two", GREY, "1")), 18.5)$layers +
  rich(772, 296, list(c("values are the same", GREY, "1")), 18.5)$layers +
  annotate("path", x = bz[, 1], y = bz[, 2], colour = "#444444", linewidth = lw(1)) +
  annotate("path", x = P3[1] - 6 * cos(ang + c(0.45, 0, -0.45)) * c(1, 0, 1), y = P3[2] - 6 * sin(ang + c(0.45, 0, -0.45)) * c(1, 0, 1),
           colour = "#444444", linewidth = lw(1)) +
  # header
  txt(20.5, 48.5 + c(0, 33.8), c("The income gap between the US and other countries, before and after", "adjusting for living costs"),
      30, INK, family = "Playfair Display SemiBold") +
  rich(20.5, 115, list(c("GDP per capita in 2023, adjusted for inflation. ", GREY), c("International dollars (int-$)", GREEN_DARK, "1"),
                       c(" account for differences in living costs", GREY)), 19.5)$layers +
  rich(20.5, 138, list(c("across countries. ", GREY), c("Market dollars (US$)", BLUE_DARK, "1"),
                       c(" are local currency values converted using market exchange rates.", GREY)), 19.5)$layers +
  # footer
  rich(20.5, 717, list(c("Data source: ", MUTED, "1"), c("World Bank (2025).", MUTED)), 15.8)$layers +
  rich(20.5, 740.5, list(c("Note: ", MUTED, "1"), c("Data expressed in constant 2021 prices. We estimated GDP per capita in market dollars at 2021 prices using the World Bank’s methodology.", MUTED)), 15.8)$layers +
  rich(20.5, 758.8, list(c("This was done by applying annual GDP per capita growth rates in local currency units (LCU) to the World Bank’s current US dollar series.", MUTED)), 15.8)$layers +
  rich(20.5, 786.8, list(c("OurWorldinData.org", MUTED, "1"), c(" — Research and data to make progress against the world’s largest problems.", MUTED)), 15.8)$layers +
  rich(20.5, 806.3, list(c("Licensed under ", MUTED), c("CC-BY", MUTED, "1"), c(" by the authors ", MUTED), c("Bertha Rohenkohl", MUTED, "1"),
                         c(" and ", MUTED), c("Pablo Arriagada", MUTED, "1")), 15.8)$layers +
  scale_y_reverse() +
  coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE, clip = "on") +
  theme_void() +
  theme(plot.background = element_rect(fill = BG, colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/income-gap-us-vs-other-countries_ggplot.svg"
svglite(out, width = W / 72, height = H / 72, bg = BG); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)