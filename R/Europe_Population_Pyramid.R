# The Demography of Europe (and its five most populous countries) from 1950 to 2100: the world population pyramid
# chart (R/World_Population_Pyramid.R) as a function of location. One SVG per location.
#
# Input: europe_population_by_age_sex_1950_2100.csv (built by R/Europe_Population_data.R) — location, year,
#        age (0–100, 100 = 100+), popM, popF in thousands. UN World Population Prospects 2024: estimates to 2023,
#        medium-variant projection from 2024.
#
# Same drawing as the world chart (silhouettes per milestone year, a thin outline for every year, B-spline curves,
# median ages from the data). What changes per location:
#   * the x scale: a round step (1, 2, 2.5 or 5 × 10^k people) chosen so 5–8 steps cover the largest single-age
#     group; the half-width is (steps + 0.5) × step, as the world chart's 75 million
#   * where each year's label sits on its curve: the age with the most room to the neighbouring curves, kept
#     clear of labels already placed (the world chart places them by hand)
#   * the silhouettes are semi-transparent (FILL_ALPHA). The world's pyramids are nested, so opaque fills painted by
#     year show every year as a ring; Europe's cross (2100 is narrower than 1950 at young ages, wider at old ages), so
#     an opaque shape on top hides the others. Layering per age instead (narrowest year in the centre at each age)
#     was tried and rejected: the centre breaks into horizontal stripes where the narrowest year changes.
#   * "Men" / "Women" sit between the centre line and the innermost year label at the base, where there is room

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(ggtext); library(svglite) })

all_pop <- read.csv("data/europe_population_by_age_sex_1950_2100.csv")
SHORT   <- c("Russian Federation" = "Russia")                                   # short names, used in titles and file names
ARTICLE <- c("United Kingdom")                                                  # names that take "the" in a sentence
short_name <- function(loc) if (loc %in% names(SHORT)) SHORT[[loc]] else loc
LAST_ESTIMATE <- 2023; MAX_AGE <- 98; APEX <- 99
FILL_ALPHA <- 0.3                                                               # opacity of each year's silhouette
W <- 1155; H <- 798; CX <- 574.5; HALF <- 547.5                                  # HALF: px from centre to the outer grid line
ya <- function(a) 722.5 - a * 6.37
SANS <- "Liberation Sans"; SERIF <- "Playfair Display"
px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt

milestones <- data.frame(
  year  = c(1950, 1960, 1970, 1980, 1990, 2018, 2050, 2075, 2100),
  fill  = c("#3e5189", "#3072be", "#3d84b4", "#48a0aa", "#51b4a2", "#58bfa1", "#e6f07d", "#e8e467", "#f1d54b"),
  label = c("#5a5d66", "#3b78bd", "#4a93b2", "#4a9eab", "#55b5a1", "#5bb79f", "#d3d24a", "#d3d24a", "#d8c94a"))
band_fill <- function(yr) milestones$fill[findInterval(yr - 1e-9, milestones$year) + 1]
darker <- function(col, k = 0.9) { m <- col2rgb(col) * 0.7^k; rgb(m[1, ], m[2, ], m[3, ], maxColorValue = 255) }

# ---- d3.curveBasis, ported: returns the sampled spline through the points (x, y) ----
basis <- function(x, y, n = 8) {
  out_x <- x[1]; out_y <- y[1]
  if (length(x) < 3) return(data.frame(x = x, y = y))
  bez <- function(p0, p1, p2, p3) { t <- seq(0, 1, length.out = n + 1)[-1]
    (1 - t)^3 * p0 + 3 * (1 - t)^2 * t * p1 + 3 * (1 - t) * t^2 * p2 + t^3 * p3 }
  cx <- (5 * x[1] + x[2]) / 6; cy <- (5 * y[1] + y[2]) / 6
  out_x <- c(out_x, cx); out_y <- c(out_y, cy)
  for (i in 3:length(x)) {
    x0 <- x[i - 2]; x1 <- x[i - 1]; y0 <- y[i - 2]; y1 <- y[i - 1]
    ex <- (x0 + 4 * x1 + x[i]) / 6; ey <- (y0 + 4 * y1 + y[i]) / 6
    out_x <- c(out_x, bez(cx, (2 * x0 + x1) / 3, (x0 + 2 * x1) / 3, ex)); out_y <- c(out_y, bez(cy, (2 * y0 + y1) / 3, (y0 + 2 * y1) / 3, ey))
    cx <- ex; cy <- ey
  }
  k <- length(x); x0 <- x[k - 1]; x1 <- x[k]; y0 <- y[k - 1]; y1 <- y[k]
  ex <- (x0 + 4 * x1 + x1) / 6; ey <- (y0 + 4 * y1 + y1) / 6
  out_x <- c(out_x, bez(cx, (2 * x0 + x1) / 3, (x0 + 2 * x1) / 3, ex), x1); out_y <- c(out_y, bez(cy, (2 * y0 + y1) / 3, (y0 + 2 * y1) / 3, ey), y1)
  data.frame(x = out_x, y = out_y)
}

# ---- x scale: round step so that 5–8 steps cover the largest value (all in thousands) ----
nice_scale <- function(max_v) {
  steps <- as.vector(outer(c(1, 2, 2.5, 5), 10^(-1:6)))
  cand <- expand.grid(step = steps, n = 5:8) |> filter(step * n >= max_v) |> arrange(step * n, n)
  step <- cand$step[1]; n <- cand$n[1]
  fmt <- if (step >= 1000) function(v) paste(format(v / 1000, trim = TRUE), "Million") else function(v) format(v * 1000, big.mark = ",", trim = TRUE, scientific = FALSE)
  list(step = step, n = n, px = HALF / ((n + 0.5) * step), fmt = fmt)
}

# ---- label ages: for each milestone, the age with the widest gap to other milestone curves (both sides) ----
place_labels <- function(pop, xM, xF) {
  curves <- sapply(milestones$year, function(yr) { r <- pop[pop$year == yr & pop$age <= MAX_AGE, ]; cbind(M = xM(r$popM), F = xF(r$popF)) }, simplify = "array")
  ages <- 0:MAX_AGE; cand <- 4:86; placed <- data.frame(x = numeric(0), y = numeric(0))
  at <- numeric(nrow(milestones))
  for (i in seq_len(nrow(milestones))) {
    gap <- sapply(cand, function(a) {
      k <- a + 1
      g <- min(abs(curves[k, "M", i] - curves[k, "M", -i]), abs(curves[k, "F", i] - curves[k, "F", -i]))
      clear <- if (nrow(placed)) min(sqrt((curves[k, "M", i] - placed$x)^2 + (ya(a) - placed$y)^2)) else Inf
      if (clear < 55) -Inf else g
    })
    gap <- stats::filter(gap, rep(1 / 5, 5), sides = 2); gap[is.na(gap)] <- -Inf    # prefer a stretch of room, not one age
    at[i] <- cand[which.max(gap)]
    placed <- rbind(placed, data.frame(x = curves[at[i] + 1, "M", i], y = ya(at[i])))
  }
  at
}

pyramid_chart <- function(location, out) {
  pop <- all_pop |> filter(location == !!location) |> arrange(year, age)
  name <- short_name(location); if (name %in% ARTICLE) name <- paste("the", name)
  sc <- nice_scale(max(pop$popM, pop$popF))
  xM <- function(v) CX - v * sc$px; xF <- function(v) CX + v * sc$px
  milestones$at <- place_labels(pop, xM, xF)

  side_pts <- function(r, side) data.frame(x = c(if (side == "M") xM(r$popM) else xF(r$popF), CX), y = c(ya(r$age), ya(APEX)))
  rows_of <- function(yr) pop[pop$year == yr & pop$age <= MAX_AGE, ]
  fills <- bind_rows(lapply(rev(seq_len(nrow(milestones))), function(i) {
    r <- rows_of(milestones$year[i]); m <- side_pts(r, "M")
    f <- side_pts(r, "F"); f <- f[nrow(f):1, ]
    p <- rbind(data.frame(x = CX, y = ya(0)), m, f, data.frame(x = CX, y = ya(0)))
    cbind(basis(p$x, p$y), id = milestones$year[i], fill = milestones$fill[i], order = nrow(milestones) - i)
  }))
  years <- sort(unique(pop$year))
  thin <- bind_rows(lapply(years, function(yr) { r <- rows_of(yr); bind_rows(lapply(c("M", "F"), function(s) {
    p <- side_pts(r, s); cbind(basis(p$x, p$y), id = paste(yr, s), col = darker(band_fill(yr))) })) }))
  mlines <- bind_rows(lapply(seq_len(nrow(milestones)), function(i) { r <- rows_of(milestones$year[i]); bind_rows(lapply(c("M", "F"), function(s) {
    p <- side_pts(r, s); cbind(basis(p$x, p$y), id = paste(milestones$year[i], s), proj = milestones$year[i] > LAST_ESTIMATE) })) }))

  curve_labels <- bind_rows(lapply(seq_len(nrow(milestones)), function(i) { r <- rows_of(milestones$year[i]); bind_rows(lapply(c("M", "F"), function(s) {
    key <- if (s == "M") "popM" else "popF"; xf <- if (s == "M") xM else xF; a <- milestones$at[i]; k <- floor(a); t <- a - k
    v <- r[[key]][k + 1] * (1 - t) + r[[key]][k + 2] * t
    lo <- max(0, k - 3); hi <- min(MAX_AGE, k + 3)
    dx <- xf(r[[key]][hi + 1]) - xf(r[[key]][lo + 1]); dy <- ya(hi) - ya(lo)
    ang <- atan2(dy, dx) * 180 / pi; if (ang > 90) ang <- ang - 180; if (ang < -90) ang <- ang + 180
    data.frame(x = xf(v) + 4 * sin(ang * pi / 180), y = ya(a) - 4 * cos(ang * pi / 180), angle = -ang, label = milestones$year[i])
  })) }))

  base_labels <- bind_rows(lapply(c("M", "F"), function(s) {
    key <- if (s == "M") "popM" else "popF"; xf <- if (s == "M") xM else xF
    d <- data.frame(year = milestones$year, col = milestones$label,
                    x = sapply(milestones$year, function(yr) xf(pop[[key]][pop$year == yr & pop$age == 0]))) |> arrange(x)
    for (i in seq_len(nrow(d))[-1]) d$x[i] <- max(d$x[i], d$x[i - 1] + 9.5)
    d$side <- s
    d
  }))
  # "Men" / "Women": centred in the widest gap between the year labels along the base on their side
  # (the world chart's fixed spots, 398 and 728, collide with the labels when births are small)
  widest_gap <- function(xs, lo, hi) { e <- sort(c(lo, xs + 3.5, hi)); g <- which.max(diff(e)); (e[g] + e[g + 1]) / 2 }
  men_x   <- widest_gap(base_labels$x[base_labels$side == "M"], 27.5, CX)
  women_x <- widest_gap(base_labels$x[base_labels$side == "F"], CX, 1122)

  median_age <- function(yr) { r <- pop[pop$year == yr, ]; p <- r$popM + r$popF; cum <- cumsum(p); k <- which(cum >= sum(p) / 2)[1]
    r$age[k] + (sum(p) / 2 - (cum[k] - p[k])) / p[k] }
  med <- data.frame(yr = c(2100, 2075, 2050, 2018, 1950)) |> mutate(m = sapply(yr, median_age)) |> arrange(desc(m))
  med$y <- NA; last <- -Inf; for (i in seq_len(nrow(med))) { med$y[i] <- max(ya(med$m[i]) - 6, last + 19); last <- med$y[i] }

  txt <- function(x, y, label, size, colour = "#777777", family = SANS, hjust = 0, vjust = 0, angle = 0, fontface = "plain")
    annotate("text", x = x, y = y, label = label, size = px(size), family = family, colour = colour, hjust = hjust, vjust = vjust, angle = angle, fontface = fontface)
  ticks <- sc$step * seq_len(sc$n)                          # labelled
  grid  <- sc$step / 2 * seq_len(2 * sc$n + 1)              # every half step, out to (n + 0.5) steps
  major <- grid %% sc$step == 0

  p <- ggplot() +
    annotate("segment", x = 27.5, xend = 1102.5, y = ya(seq(5, 95, 5)), yend = ya(seq(5, 95, 5)),
             colour = ifelse(seq(5, 95, 5) %% 10 == 0, "#dedede", "#efefef"), linewidth = lw(0.6)) +
    annotate("segment", x = c(xM(grid), xF(grid)), xend = c(xM(grid), xF(grid)), y = ya(98), yend = ya(0),
             colour = rep(ifelse(major, "#e4e4e4", "#f1f1f1"), 2), linewidth = lw(0.6)) +
    geom_polygon(data = fills, aes(x, y, group = order, fill = I(fill)), alpha = FILL_ALPHA) +
    geom_path(data = thin, aes(x, y, group = id, colour = I(col)), alpha = 0.35, linewidth = lw(0.45)) +
    geom_path(data = filter(mlines, !proj), aes(x, y, group = id), colour = "#3f3f3f", linewidth = lw(1.2)) +
    geom_path(data = filter(mlines, proj), aes(x, y, group = id), colour = "#555555", linewidth = lw(1), linetype = "43") +
    annotate("segment", x = CX, xend = CX, y = ya(APEX), yend = ya(0) + 3, colour = "#aaaaaa", linewidth = lw(0.6)) +
    annotate("segment", x = 27.5, xend = 1122, y = ya(0) + 0.5, yend = ya(0) + 0.5, colour = "#c8c8c8", linewidth = lw(2)) +
    geom_text(data = curve_labels, aes(x, y, label = label, angle = angle), size = px(18), family = SANS, colour = "#3a3a3a") +
    geom_text(data = base_labels, aes(x + 3.5, 731, label = year, colour = I(col)), angle = 90, hjust = 1, vjust = 0.5, size = px(10.5), family = SANS) +
    txt(c(xM(ticks), xF(ticks)), 83, rep(sc$fmt(ticks), 2), 11.5, hjust = 0.5) +
    txt(4, ya(seq(10, 90, 10)) - 4, paste(seq(10, 90, 10), "years"), 11.5) +
    txt(men_x, 756, "Men", 31, "#3a3a3a", hjust = 0.5) + txt(women_x, 756, "Women", 31, "#3a3a3a", hjust = 0.5) +
    txt(1062, med$y, sprintf("Median age in %d:", med$yr), 8, "#666666") + txt(1065, med$y + 9, sprintf("%.1f years", med$m), 8, "#666666") +
    txt(10, 33, sprintf("The Demography of %s from 1950 to 2100", name), 33.5, "#3b3b3b", family = SERIF) +
    annotate("richtext", x = 10, y = 54, label = sprintf("Shown is the age distribution of the population of %s – by sex – from 1950 to %d and the <i>UN Population Division</i>’s projection until 2100.", name, LAST_ESTIMATE),
             size = px(15.6), family = SERIF, colour = "#555555", hjust = 0, vjust = 0, fill = NA, label.colour = NA, label.padding = unit(0, "pt"), label.margin = unit(0, "pt")) +
    txt(10, 779, "Data source: United Nations Population Division – World Population Prospects 2024; Medium Variant.", 11.8) +
    annotate("richtext", x = 10, y = 794, label = "Chart design after Max Roser’s world population chart at <span style='color:#3c78b5'>OurWorldinData.org</span> (CC-BY).",
             size = px(11.8), family = SANS, colour = "#777777", hjust = 0, vjust = 0, fill = NA, label.colour = NA, label.padding = unit(0, "pt"), label.margin = unit(0, "pt")) +
    scale_y_reverse() +
    coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE, clip = "on") +
    theme_void() +
    theme(plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(0, 0, 0, 0))

  svglite(out, width = W / 72, height = H / 72); print(p); invisible(dev.off())
  svg <- readLines(out, warn = FALSE)
  writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)
  cat(sprintf("%-15s step %s × %d | label ages %s | median ages %s\n", name, sc$fmt(sc$step), sc$n,
              paste(milestones$at, collapse = " "), paste(sprintf("%d %.1f", med$yr, med$m), collapse = ", ")))
}

for (loc in unique(all_pop$location)) {
  slug <- gsub("[^a-z]+", "-", tolower(short_name(loc)))
  pyramid_chart(loc, sprintf("plots/%s-population-pyramid-1950-2100_ggplot.svg", slug))
}
