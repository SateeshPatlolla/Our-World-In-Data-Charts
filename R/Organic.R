# How do the environmental impacts of organic farming compare to conventional farming?
# ggplot2 rebuild of the Our World in Data chart by Hannah Ritchie, written to SVG with svglite.
#
# Data: organic-vs-conventional-hashemi-2024.csv, built by Organic_data.R from the paper's Supplementary Data 1:
#       one row per paired comparison per kg of food, with the % difference of organic vs conventional
#       (negative = organic is better). Comparisons beyond the axis (−100% to +200%) are left off the chart.
#       The older organic_vs_conventional.csv holds values read off the published chart instead.
# The dot layout is a deterministic beeswarm "dodge", the same algorithm as the D3 version.
# The page is 800 × 600 px: a blank canvas in pixel units with y pointing down.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(ggtext); library(svglite) })

W <- 800; H <- 600
BG <- "#f7f6f0"; INK <- "#2d2e2d"; GREY <- "#5b5b5b"; MUTED <- "#6e6e6e"
PURPLE <- "#6d3d92"; MAGENTA <- "#c8106a"
R <- 3.2                                         # dot radius (px)
px <- function(s) s / ggplot2::.pt               # text size in px -> geom_text size
lw <- function(w) w / 0.75 / ggplot2::.pt        # stroke width in px -> linewidth
xpx <- function(v) 308.2 + v / 0.5571            # 0% at x = 308.2, 1.795 px per percentage point

rows <- tribble(
  ~impact,                    ~top, ~bot, ~label,                         ~sub,                                  ~effect,
  "Ecotoxicity",              128,  197,  "Ecotoxicity",                  "Harm of chemical\ninputs to wildlife", "Organic has\nlower ecotoxicity",
  "Greenhouse gas emissions", 197,  273,  "Greenhouse\ngas emissions",    "",                                     "No statistical\ndifference",
  "Acidification",            273,  346,  "Acidification",                "Measure of\nwater pollution",          "No statistical\ndifference",
  "Eutrophication",           346,  427,  "Eutrophication",               "Measure of\nwater pollution",          "No statistical\ndifference",
  "Land use",                 427,  490,  "Land use",                     "",                                     "Conventional uses\nless land"
) |> mutate(mid = (top + bot) / 2,
            n_label = lengths(strsplit(label, "\n")), n_sub = ifelse(sub == "", 0, lengths(strsplit(sub, "\n"))))

# ---- beeswarm dodge: each dot takes the smallest vertical offset that doesn't overlap a placed dot ----
dodge <- function(cx, r, pad = 0.35) {
  d <- 2 * r + pad
  ord <- order(cx, seq_along(cx))
  dy <- rep(NA_real_, length(cx)); placed <- integer(0)
  for (i in ord) {
    near <- placed[abs(cx[placed] - cx[i]) < d]
    cands <- 0
    if (length(near)) {
      h <- sqrt(d^2 - (cx[near] - cx[i])^2)
      cands <- c(0, as.vector(rbind(dy[near] + h, dy[near] - h)))
    }
    cands <- cands[order(abs(cands), -cands)]            # nearest the centre line; ties go up
    ok <- vapply(cands, function(cnd) all((cx[near] - cx[i])^2 + (dy[near] - cnd)^2 >= d^2 - 1e-6), logical(1))
    dy[i] <- cands[which(ok)[1]]
    placed <- c(placed, i)
  }
  dy
}

AXIS <- c(-100, 200)
all_studies <- read.csv("data/organic-vs-conventional-hashemi-2024.csv", fileEncoding = "UTF-8")
off_axis <- filter(all_studies, pct_difference < AXIS[1] | pct_difference > AXIS[2])
if (nrow(off_axis)) message(nrow(off_axis), " comparisons beyond the axis left off the chart: ",
                            paste(sprintf("%s %+.0f%%", off_axis$impact, off_axis$pct_difference), collapse = ", "))
studies <- all_studies |>
  filter(between(pct_difference, AXIS[1], AXIS[2])) |>
  left_join(select(rows, impact, mid), by = "impact") |>
  mutate(cx = xpx(pct_difference)) |>
  group_by(impact) |>
  mutate(cy = mid + dodge(cx, R)) |>                       # canvas y points down, so "up" is negative dy
  ungroup() |>
  mutate(colour = case_when(side == "organic better" ~ PURPLE, side == "conventional better" ~ MAGENTA, TRUE ~ MUTED))

# circles as polygons, so the radius is exact in pixels
circle <- function(cx, cy, r, n = 24) { t <- seq(0, 2 * pi, length.out = n + 1)[-1]; data.frame(x = cx + r * cos(t), y = cy + r * sin(t)) }
dot_polys <- bind_rows(lapply(seq_len(nrow(studies)), function(i)
  cbind(circle(studies$cx[i], studies$cy[i], R), id = i, colour = studies$colour[i])))

ticks <- c(-100, -50, 0, 50, 100, 150, 200)
tick_lab <- ifelse(ticks == 0, "0%", paste0(ifelse(ticks > 0, "+", "−"), abs(ticks), "%"))

# row labels: name (15 px) then subtitle (11.5 px), block centred on the row
row_text <- rows |> mutate(y0 = mid - (n_label * 17 + n_sub * 13) / 2 + 12)
label_lines <- bind_rows(lapply(seq_len(nrow(row_text)), function(i) {
  r <- row_text[i, ]
  l <- strsplit(r$label, "\n")[[1]]; s <- if (r$sub == "") character(0) else strsplit(r$sub, "\n")[[1]]
  rbind(data.frame(y = r$y0 + (seq_along(l) - 1) * 17, text = l, size = 15, colour = INK),
        if (length(s)) data.frame(y = r$y0 + length(l) * 17 + (seq_along(s) - 1) * 13 - 2, text = s, size = 11.5, colour = MUTED))
}))
effect_lines <- bind_rows(lapply(seq_len(nrow(rows)), function(i) {
  e <- strsplit(rows$effect[i], "\n")[[1]]
  data.frame(y = rows$mid[i] - 6 + (seq_along(e) - 1) * 16, text = e)
}))
rt <- function(x, y, label, size, colour = MUTED, hjust = 0)
  annotate("richtext", x = x, y = y, label = label, hjust = hjust, vjust = 0, size = px(size), family = "Lato",
           colour = colour, fill = NA, label.colour = NA, label.padding = unit(0, "pt"), label.margin = unit(0, "pt"))

p <- ggplot() +
  # grid, zero line, separators
  annotate("segment", x = xpx(ticks[ticks != 0]), xend = xpx(ticks[ticks != 0]), y = 128, yend = 490,
           colour = "#e2e1db", linetype = "42", linewidth = lw(1)) +
  annotate("segment", x = xpx(0), xend = xpx(0), y = 128, yend = 490, colour = "#555555", linewidth = lw(1.2)) +
  annotate("segment", x = 18, xend = W - 18, y = rows$top[-1], yend = rows$top[-1], colour = "#a9a9a6", linewidth = lw(1.2)) +
  annotate("text", x = xpx(ticks), y = 503, label = tick_lab, vjust = 0, size = px(13.5), family = "Lato", colour = GREY) +
  # dots
  geom_polygon(data = dot_polys, aes(x, y, group = id, fill = I(colour))) +
  # row labels and overall effect
  geom_text(data = label_lines, aes(x = 113, y = y, label = text, colour = I(colour), size = I(px(size))),
            hjust = 1, vjust = 0, family = "Lato") +
  geom_text(data = effect_lines, aes(x = 684, y = y, label = text), hjust = 0, vjust = 0, size = px(13.5),
            family = "Lato", colour = GREY) +
  annotate("text", x = 684, y = 127, label = "Overall effect", hjust = 0, vjust = 0, size = px(13), family = "Lato",
           fontface = "bold", colour = GREY) +
  # direction labels
  annotate("text", x = xpx(0) - 6, y = 529, label = "⟵ Organic is better", hjust = 1, vjust = 0,
           size = px(14.5), family = "Lato", colour = PURPLE) +
  annotate("text", x = xpx(0) + 6, y = 529, label = "Conventional is better ⟶", hjust = 0, vjust = 0,
           size = px(14.5), family = "Lato", colour = MAGENTA) +
  # header
  annotate("text", x = 16, y = c(37, 64), label = c("How do the environmental impacts of organic farming compare",
                                                   "to conventional farming?"),
           hjust = 0, vjust = 0, size = px(23.5), family = "Playfair Display SemiBold", colour = INK) +
  rt(16, 90, "One dot is one paired study, which compares the impact of organic versus conventional agriculture across crop and", 14, GREY) +
  rt(16, 107, sprintf("livestock products. This is measured <b style='color:%s'>per kilogram of food</b>.", INK), 14, GREY) +
  # footer
  rt(16, 568, "<b>Data source:</b> Hashemi et al. (2024)", 11.5) +
  rt(16, 583, "<b>OurWorldinData.org</b> — Research and data to make progress against the world’s largest problems.", 11) +
  rt(W - 16, 583, "Licensed under <b>CC-BY</b> by the author <b>Hannah Ritchie</b>.", 11, hjust = 1) +
  scale_x_continuous(limits = c(0, W), expand = c(0, 0)) +
  scale_y_reverse(limits = c(H, 0), expand = c(0, 0)) +
  coord_fixed(clip = "off") +
  theme_void() +
  theme(plot.background = element_rect(fill = BG, colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/organic-vs-conventional-impacts_ggplot.svg"
svglite(out, width = W / 72, height = H / 72, bg = BG); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)   # pt -> px page size