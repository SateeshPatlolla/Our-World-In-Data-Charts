# When do mental health disorders begin in someone's life? (Our World in Data, Hannah Ritchie) — ggplot2 rebuild, written to SVG.
#
# Inputs:
#   age_of_onset_curves.csv   disorder × age (5–54, half-year steps): density ≈ share of first onsets per year of age.
#                             Traced from the published chart (data: Solmi et al. 2022); all curves share one vertical scale.
#   age_of_onset_summary.csv  group, peak and median age as stated in the chart, and where the peak dot sits on the traced curve.
#
# Drawn on a 1130 × 1456 px canvas (y down), with the same coordinates as the D3 version.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(systemfonts); library(svglite) })

W <- 1130; H <- 1456
BG <- "#fffbf5"; INK <- "#2d2e2d"; GREY <- "#5b5b5b"; AXIS <- "#666666"; MUTED <- "#858585"
px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt

curves <- read.csv("data/age_of_onset_curves.csv")
summ <- read.csv("data/age_of_onset_summary.csv")
groups <- unique(summ$group)

ROWS <- data.frame(colour = c("#4c6a9c", "#6d3e91", "#883039"), boxTop = c(177.7, 575.2, 974.0), boxBottom = c(531.8, 930.6, 1328.1),
                   title = c(214.7, 612.2, 1014.6), panelTitle = c(257.3, 649.8, 1054.2), base = c(441.8, 848.2, 1250.5),
                   dx = c(0, -2.66, 0), titleDx = c(0, 0, 2.7), panelDx = c(0, -2.7, 0))
COLX <- c(0, 359.2, 718.1); PX_PER_YEAR <- 6.398; AGE0_X <- 27.3; PX_PER_DENSITY <- 4000 * 1130 / 2550

# ---- text helpers (styled pieces measured with the real fonts) ----
tw <- function(txt, size, bold = FALSE) string_width(txt, family = "Lato", weight = if (bold) "bold" else "normal", size = size, res = 720) / 10
sp <- function(size) tw("a a", size) - tw("aa", size)
rich <- function(x, y, parts, size, anchor = "start") {
  lead <- vapply(parts, function(p) grepl("^ ", p[1]), logical(1)) * sp(size)
  w <- vapply(parts, function(p) tw(trimws(p[1]), size, p[3] %in% "1") + grepl(" $", p[1]) * sp(size), numeric(1))
  total <- sum(lead + w); xstart <- if (anchor == "end") x - total else x
  x0 <- xstart + c(0, cumsum(lead + w)[-length(w)]) + lead
  lapply(seq_along(parts), function(i)
    annotate("text", x = x0[i], y = y, label = trimws(parts[[i]][1]), hjust = 0, vjust = 0, size = px(size), family = "Lato",
             fontface = if (parts[[i]][3] %in% "1") "bold" else "plain", colour = parts[[i]][2]))
}
txt <- function(x, y, label, size, colour, hjust = 0, fontface = "plain", family = "Lato")
  annotate("text", x = x, y = y, label = label, hjust = hjust, vjust = 0, size = px(size), family = family, fontface = fontface, colour = colour)
bez <- function(P0, P1, P2, P3, n = 40) { t <- seq(0, 1, length.out = n)
  data.frame(x = (1 - t)^3 * P0[1] + 3 * (1 - t)^2 * t * P1[1] + 3 * (1 - t) * t^2 * P2[1] + t^3 * P3[1],
             y = (1 - t)^3 * P0[2] + 3 * (1 - t)^2 * t * P1[2] + 3 * (1 - t) * t^2 * P2[2] + t^3 * P3[2]) }
arrow_head <- function(tip, from, colour = "#555555") {
  a <- atan2(tip[2] - from[2], tip[1] - from[1])
  data.frame(x = tip[1] - 6.5 * cos(a + c(0.42, 0, -0.42)) * c(1, 0, 1), y = tip[2] - 6.5 * sin(a + c(0.42, 0, -0.42)) * c(1, 0, 1))
}

L <- list(); add <- function(...) L <<- c(L, list(...))
areas <- list(); lines <- list(); boxes <- list(); dots <- list()

for (r in seq_along(groups)) {
  R <- ROWS[r, ]; col <- R$colour
  boxes[[r]] <- data.frame(xmin = 20.8, xmax = 1107.4, ymin = R$boxTop, ymax = R$boxBottom, colour = col)
  add(txt(36.7 + R$titleDx, R$title, groups[r], 24, col, fontface = "bold"))
  ss <- summ[summ$group == groups[r], ]
  for (c in seq_len(nrow(ss))) {
    s <- ss[c, ]; first <- r == 1 && c == 1
    ax <- function(a) AGE0_X + COLX[c] + R$dx + a * PX_PER_YEAR
    ay <- function(v) R$base - v * PX_PER_DENSITY
    cv <- curves[curves$disorder == s$disorder, ]
    id <- paste(r, c)
    areas[[id]] <- data.frame(x = c(ax(cv$age), rev(ax(cv$age))), y = c(ay(cv$density), rep(R$base, nrow(cv))), id = id, fill = col)
    lines[[id]] <- data.frame(x = ax(cv$age), y = ay(cv$density), id = id, colour = col)
    add(txt(ax(4.1) + R$panelDx, R$panelTitle, s$disorder, 18.6, GREY, fontface = "bold"),
        annotate("segment", x = ax(3.9), xend = ax(54.9), y = R$base + 0.5, yend = R$base + 0.5, colour = "#999999", linewidth = lw(1.2)))
    ticks <- c(10, 20, 30, 40, 50); ticks <- ticks[abs(ticks - s$median_age) >= 4]
    add(txt(ax(ticks), R$base + 23, ticks, 14.6, AXIS, hjust = 0.5))
    mx <- ax(s$median_age)
    add(annotate("polygon", x = mx + c(-4.7, 0, 4.7), y = R$base - c(0, 8.6, 0), fill = col))
    if (!first) add(txt(mx, R$base + 25.5, s$median_age, 15.6, col, hjust = 0.5, fontface = "bold"),
                    txt(ax(30), R$base + 56.5, "Age at onset", 15, AXIS, hjust = 0.5))
    pa <- s$peak_age_plotted; pv <- approx(cv$age, cv$density, pa)$y; pxx <- ax(pa); pyy <- ay(pv)
    if (!first) add(annotate("segment", x = pxx, xend = pxx, y = pyy, yend = R$base, colour = col, linewidth = lw(1), linetype = "22"),
                    txt(pxx + 3.3, pyy - 13.5, paste(s$peak_age, "years"), 16.1, col, hjust = 0.5))
    dots[[id]] <- data.frame(x = pxx, y = pyy, colour = col)      # peak dot, drawn on top of the curve
    if (first) {
      add(rich(125.3, 314.7, list(c("The circle refers to the peak age", GREY)), 16.3),
          rich(125.3, 333.3, list(c("of onset, which is ", GREY), c(paste(s$peak_age, "years"), col, "1")), 16.3),
          rich(230, 500.7, list(c("The triangle refers to the median", GREY)), 16.3),
          rich(230, 519.3, list(c("age of onset, which is ", GREY), c(paste(s$median_age, "years"), col, "1")), 16.3))
      b1 <- bez(c(120.5, 318), c(98, 328), c(98, 360), c(pxx - 5, pyy - 6)); b2 <- bez(c(226.5, 497), c(205, 490), c(205, 465), c(mx + 6.5, R$base + 5.5))
      add(annotate("path", x = b1$x, y = b1$y, colour = "#555555", linewidth = lw(1.1)),
          annotate("path", x = b2$x, y = b2$y, colour = "#555555", linewidth = lw(1.1)))
      h1 <- arrow_head(c(pxx - 5, pyy - 6), c(98, 360)); h2 <- arrow_head(c(mx + 6.5, R$base + 5.5), c(205, 465))
      add(annotate("polygon", x = h1$x, y = h1$y, fill = "#555555"), annotate("polygon", x = h2$x, y = h2$y, fill = "#555555"))
    }
  }
}
dots <- bind_rows(dots)
circle <- function(cx, cy, r, n = 36) { t <- seq(0, 2 * pi, length.out = n + 1)[-1]; data.frame(x = cx + r * cos(t), y = cy + r * sin(t)) }
dotpoly <- bind_rows(lapply(seq_len(nrow(dots)), function(i) cbind(circle(dots$x[i], dots$y[i], 3.6), id = i, colour = dots$colour[i])))

p <- ggplot() +
  geom_rect(data = bind_rows(boxes), aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax, colour = I(colour)), fill = "white", linewidth = lw(1.8)) +
  geom_polygon(data = bind_rows(areas), aes(x, y, group = id, fill = I(fill)), alpha = 0.16) +
  L +
  geom_path(data = bind_rows(lines), aes(x, y, group = id, colour = I(colour)), linewidth = lw(2.7), linejoin = "round", lineend = "round") +
  geom_polygon(data = dotpoly, aes(x, y, group = id, fill = I(colour)), colour = "white", linewidth = lw(1.4)) +
  # header
  txt(21, 53.4, "When do mental health disorders begin in someone’s life?", 33.2, INK, family = "Playfair Display SemiBold") +
  txt(21, 88.4 + 25.2 * 0:2, c("The age of onset for mental health disorders, based on when someone first experiences symptoms,",
                               "a diagnosis, or hospitalization (which varies depending on the condition). Each curve shows when people",
                               "who will ever develop the condition first do so. Taller means more first onsets at that age."), 21.4, GREY) +
  # footer
  rich(21, 1365.6, list(c("Note: ", MUTED, "1"), c("Data reflects the age of ", MUTED), c("first", MUTED, "1"),
                        c(" symptoms or diagnosis; many people will have recurring or repeated periods of mental health conditions across their life.", MUTED)), 16.1) +
  rich(21, 1384.2, list(c("The area under each curve is the same, so the height is proportional to how concentrated the age of onset it, not how common a given disorder is.", MUTED)), 16.1) +
  rich(21, 1408, list(c("Data source: ", MUTED, "1"), c("Solmi et al. (2022). Age at onset of mental disorders worldwide: large-scale meta-analysis of 192 epidemiological studies.", MUTED)), 16.1) +
  rich(21, 1431, list(c("OurWorldinData.org", MUTED, "1"), c(" — Research and data to make progress against the world’s largest problems.", MUTED)), 15.2) +
  rich(1108, 1431, list(c("Licensed under ", MUTED), c("CC-BY", MUTED, "1"), c(" by the author ", MUTED), c("Hannah Ritchie", MUTED, "1"), c(".", MUTED)), 15.2, "end") +
  scale_y_reverse() +
  coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE, clip = "on") +
  theme_void() +
  theme(plot.background = element_rect(fill = BG, colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/age-of-onset-mental-health_ggplot.svg"
svglite(out, width = W / 72, height = H / 72, bg = BG); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)