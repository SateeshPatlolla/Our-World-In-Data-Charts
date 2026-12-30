# U.S. births by mother's age, 1950–2023, in the style of the household-types ranked area chart
# (R/Household_Types_Ranked_Area.R): each year the age groups are stacked by rank, the most common at the top,
# and bands cross over with an S-shaped transition when two groups swap rank.
#
# Input: births-by-age-of-mother.csv (OWID download; UN World Population Prospects 2024, estimates 1950–2023),
#   grouped into the same six age groups as R/Births_by_Mothers_Age.R. Shares and ranks are computed from it.
# Drawn on an 880 × 934 px canvas (y down): an OWID-style header (title, subtitle) above the household-chart
# layout, with the year axis only along the bottom. Writes SVG and a 2× PNG.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(tidyr); library(ggplot2); library(svglite) })

# ---------------------------------------------------------------------------------------------------------------
# 1. Data
# ---------------------------------------------------------------------------------------------------------------
COUNTRY <- "United States"
age_to_group <- c("10–14 years" = "under_20", "15–19 years" = "under_20", "20–24 years" = "a20_24",
                  "25–29 years" = "a25_29", "30–34 years" = "a30_34", "35–39 years" = "a35_39",
                  "40–44 years" = "a40_plus", "45–49 years" = "a40_plus", "50–54 years" = "a40_plus")
df <- read.csv("data/projections-extreme-poverty-wb/births-by-age-of-mother/births-by-age-of-mother.csv", check.names = FALSE) |>
  filter(Entity == COUNTRY) |>
  pivot_longer(-c(Entity, Code, Year), names_to = "age", values_to = "births") |>
  mutate(household_type = age_to_group[age]) |>
  group_by(year = Year, household_type) |>
  summarise(births = sum(births, na.rm = TRUE), .groups = "drop_last") |>
  mutate(share_pct = 100 * births / sum(births), rank = rank(-share_pct, ties.method = "first")) |>
  ungroup()

TYPES <- c("under_20", "a20_24", "a25_29", "a30_34", "a35_39", "a40_plus")
NAMES <- list(under_20 = "UNDER 20", a20_24 = "AGED 20–24", a25_29 = "AGED 25–29", a30_34 = "AGED 30–34",
              a35_39 = "AGED 35–39", a40_plus = "40 AND OLDER")
FILL <- c(under_20 = "#A2B7A6", a20_24 = "#D8C567", a25_29 = "#F6F0D7", a30_34 = "#D69F9E",
          a35_39 = "#A085A5", a40_plus = "#EFE2AE")

# End labels are the rounded shares from the data
LABEL_START <- NULL
LABEL_END   <- NULL

Y0 <- min(df$year); Y1 <- max(df$year)

# ---------------------------------------------------------------------------------------------------------------
# 2. Canvas, scales, fonts
# ---------------------------------------------------------------------------------------------------------------
HEADER <- 54                              # extra height for the OWID header (the top axis it replaces freed the rest)
W <- 880; H <- 880 + HEADER
X0 <- 168; X1 <- 720                      # x of first and last year
TOP <- 86 + HEADER; BOTTOM <- 757 + HEADER   # stack extent
GAP <- 5                                  # white space between bands
xs <- function(yr) X0 + (yr - Y0) / (Y1 - Y0) * (X1 - X0)
installed <- unique(systemfonts::system_fonts()$family)
pick_font <- function(...) { f <- c(...)[c(...) %in% installed]; if (length(f)) f[1] else "sans" }
MONO  <- pick_font("IBM Plex Mono", "Courier Prime", "DejaVu Sans Mono", "Courier New")
SERIF <- pick_font("Lora", "Georgia", "DejaVu Serif")
TITLE_SERIF <- pick_font("Playfair Display", "Georgia")   # header title (always bold, see the SVG rewrite)
SANS  <- pick_font("Lato", "Helvetica", "DejaVu Sans")
DARK <- "#2b2b2b"; GREY <- "#7a7a7a"
px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt
mono_w <- function(s, size) systemfonts::string_width(s, family = MONO, size = size, res = 72)

# ---------------------------------------------------------------------------------------------------------------
# 3. Band edges per year: stack by rank from the top, GAP px between bands
# ---------------------------------------------------------------------------------------------------------------
AVAIL <- (BOTTOM - TOP) - GAP * (length(TYPES) - 1)
edges <- df |>
  arrange(year, rank) |>
  group_by(year) |>
  mutate(h = share_pct / sum(share_pct) * AVAIL,
         top = TOP + cumsum(lag(h + GAP, default = 0)), bot = top + h) |>
  ungroup()

# With annual data a year is only 7.5 px wide, so a one-year crossing would be a vertical cliff. Two passes of a
# 3-year moving average on the band edges spread each rank swap over about 4 years (an S about 30 px wide; wider
# leaves large white holes where bands cross). The ends use the years available, so end labels stay on their bands.
smooth_edges <- function(v, k = 1, passes = 2) {
  for (p in seq_len(passes)) v <- sapply(seq_along(v), function(i) mean(v[max(1, i - k):min(length(v), i + k)]))
  v
}
edges <- edges |> group_by(household_type) |> arrange(year, .by_group = TRUE) |>
  mutate(top = smooth_edges(top), bot = smooth_edges(bot)) |> ungroup()

# Between years, each edge eases from one year's position to the next (smoothstep), which turns rank swaps into
# S-shaped crossings. A faint wobble gives the hand-cut paper edge of the original.
ease <- function(t) t * t * (3 - 2 * t)
wobble <- function(x, seed) 0.55 * sin(0.21 * x + seed) + 0.35 * sin(0.53 * x + 1.7 * seed) + 0.25 * sin(1.37 * x + 2.9 * seed)
STEPS <- 12                               # points per year
band_path <- function(type, k) {
  e <- edges |> filter(household_type == type) |> arrange(year)
  t <- seq(0, 1, length.out = STEPS + 1)[-(STEPS + 1)]
  pts <- bind_rows(lapply(seq_len(nrow(e) - 1), function(i) tibble(
    x = xs(e$year[i]) + t * (xs(e$year[i + 1]) - xs(e$year[i])),
    top = e$top[i] + (e$top[i + 1] - e$top[i]) * ease(t),
    bot = e$bot[i] + (e$bot[i + 1] - e$bot[i]) * ease(t))),
    tibble(x = xs(e$year[nrow(e)]), top = e$top[nrow(e)], bot = e$bot[nrow(e)]))
  pts <- pts |> mutate(top = top + wobble(x, 2 * k), bot = pmax(bot + wobble(x, 2 * k + 1), top + 0.5))
  tibble(household_type = type, x = c(pts$x, rev(pts$x)), y = c(pts$top, rev(pts$bot)))
}
bands <- bind_rows(lapply(seq_along(TYPES), function(k) band_path(TYPES[k], k)))

# ---------------------------------------------------------------------------------------------------------------
# 4. End labels: name in dark, share in grey; small bands get a single line; blocks pushed apart if they collide
# ---------------------------------------------------------------------------------------------------------------
LINE <- 16; NAME_SIZE <- 11.5
spread_blocks <- function(centre, height, pad = 4) {
  o <- order(centre); c <- centre[o]; h <- height[o]
  for (iter in 1:60) for (i in seq_along(c)[-1]) {
    need <- (h[i] + h[i - 1]) / 2 + pad
    if (c[i] - c[i - 1] < need) { mid <- (c[i] + c[i - 1]) / 2; c[i - 1] <- mid - need / 2; c[i] <- mid + need / 2 }
  }
  out <- numeric(length(c)); out[o] <- c; out
}
end_labels <- function(yr, side, fixed) {
  e <- edges |> filter(year == yr) |> arrange(rank)
  blocks <- lapply(seq_len(nrow(e)), function(i) {
    type <- e$household_type[i]; pct <- if (is.null(fixed)) round(e$share_pct[i]) else fixed[[type]]
    nm <- NAMES[[type]]
    if (i == 1) {                                                     # the top band carries the "of U.S. births" note
      lines <- tibble(text = c(nm, paste0(pct, "% of U.S."), "births", paste("in", yr)), col = c(rep(DARK, length(nm)), rep(GREY, 3)), inline = NA_character_)
    } else if (e$bot[i] - e$top[i] >= 40) {
      lines <- tibble(text = c(nm, paste0(pct, "%")), col = c(rep(DARK, length(nm)), GREY), inline = NA_character_)
    } else {                                                          # one line: NAME  pct%
      lines <- tibble(text = paste(nm, collapse = " "), col = DARK, inline = paste0(pct, "%"))
    }
    lines |> mutate(type = type, centre = (e$top[i] + e$bot[i]) / 2, n = n(), line = row_number())
  })
  lab <- bind_rows(blocks)
  heights <- lab |> distinct(type, centre, n) |> mutate(h = n * LINE)
  heights$c2 <- spread_blocks(heights$centre, heights$h)
  lab <- lab |> left_join(select(heights, type, c2), by = "type") |>
    mutate(y = c2 + (line - (n + 1) / 2) * LINE)
  if (side == "left") {
    lab |> mutate(x_pct = X0 - 10, x = ifelse(is.na(inline), X0 - 10, X0 - 10 - mono_w(paste0(inline, " "), NAME_SIZE)), hjust = 1)
  } else {
    lab |> mutate(x = X1 + 8, x_pct = X1 + 8 + mono_w(paste0(text, " "), NAME_SIZE), hjust = 0)
  }
}
left  <- end_labels(Y0, "left",  LABEL_START)
right <- end_labels(Y1, "right", LABEL_END)
inline_pct <- bind_rows(left, right) |> filter(!is.na(inline))

# ---------------------------------------------------------------------------------------------------------------
# 5. Annotations: centred in a band at a given year
# ---------------------------------------------------------------------------------------------------------------
centre_at <- function(type, yr) { e <- edges |> filter(household_type == type, year == yr); (e$top + e$bot) / 2 }
# x_year = where the text is anchored (hjust 0.5 = centred, 0 = starts there); year = where the band centre is measured
notes <- tribble(
  ~type,      ~x_year, ~hjust, ~year, ~text,
  "a20_24",    1966,    0.5,   1966,  c("During the baby boom, most", "mothers were in their early twenties."),
  "a25_29",    2000,    0.5,   2000,  c("From 1983, women in their", "late twenties had more babies", "than any other age group."),
  "under_20",  1972.5,  0.5,   1972,  c("Teen births", "peaked in", "the 1970s."),
  "a30_34",    1997,    0.5,   1997,  c("Births to women", "in their early thirties have", "risen since the mid-1970s.")
) |>
  rowwise() |>
  reframe(x = xs(x_year), hjust = hjust, text = text, n = length(text), line = seq_along(text), c = centre_at(type, year)) |>
  mutate(y = c + (line - (n + 1) / 2) * 18)

# ---------------------------------------------------------------------------------------------------------------
# 6. Axis along the bottom: a tick every year, longer ticks at decades and the first year
# ---------------------------------------------------------------------------------------------------------------
ticks <- tibble(year = Y0:Y1, long = year %% 10 == 0 | year == Y0)
axis_labels <- unique(c(Y0, seq(ceiling(Y0 / 10) * 10, Y1, 10)))
AX_BOT <- 775 + HEADER

# OWID header: serif title and grey subtitle on the left
MARGIN <- 38

# ---------------------------------------------------------------------------------------------------------------
# 7. Chart
# ---------------------------------------------------------------------------------------------------------------
draw_order <- edges |> group_by(household_type) |> summarise(r = mean(rank)) |> arrange(desc(r)) |> pull(household_type)
bands <- bands |> mutate(household_type = factor(household_type, levels = draw_order)) |> arrange(household_type)

p <- ggplot() +
  geom_polygon(data = bands, aes(x, y, group = household_type, fill = I(FILL[as.character(household_type)])),
               colour = "white", linewidth = lw(2)) +
  # header
  annotate("text", x = MARGIN, y = 22, label = "Americans are having children later in life", hjust = 0, vjust = 1,
           size = px(26), family = TITLE_SERIF, fontface = "bold", colour = "#2d2e2d") +
  annotate("text", x = MARGIN, y = 62, hjust = 0, vjust = 1, lineheight = 1.15, size = px(15.5), family = SANS, colour = "#5b5b5b",
           label = "Since 2021, more than half of American babies have been born to mothers aged 30 or older,\nup from just 17% in the mid-1970s, when teen births were at their peak.") +
  # axis
  geom_segment(data = ticks, aes(x = xs(year), xend = xs(year), y = AX_BOT, yend = AX_BOT + ifelse(long, 8, 4)), colour = DARK, linewidth = lw(1)) +
  annotate("text", x = xs(axis_labels), y = AX_BOT + 28, label = axis_labels, vjust = 0, size = px(11), family = MONO, colour = DARK) +
  # end labels
  geom_text(data = bind_rows(left, right), aes(x, y, label = text, colour = I(col), hjust = hjust), vjust = 0.5, size = px(NAME_SIZE), family = MONO) +
  geom_text(data = inline_pct, aes(x_pct, y, label = inline, hjust = hjust), colour = GREY, vjust = 0.5, size = px(NAME_SIZE), family = MONO) +
  # annotations
  geom_text(data = notes, aes(x, y, label = text, hjust = hjust), vjust = 0.5, size = px(13.5), family = SERIF, colour = DARK) +
  # source
  annotate("text", x = W - MARGIN, y = 836 + HEADER, label = "SOURCE: UN WORLD POPULATION PROSPECTS 2024, VIA OUR WORLD IN DATA", hjust = 1, size = px(9), family = MONO, colour = "#555555") +
  annotate("text", x = MARGIN, y = 836 + HEADER, label = "SHARE OF ALL U.S. BIRTHS, BY MOTHER'S AGE", hjust = 0, size = px(9), family = MONO, colour = "#9a9a9a") +
  scale_y_reverse() +
  coord_fixed(xlim = c(0, W), ylim = c(H, 0), expand = FALSE, clip = "on") +
  theme_void() +
  theme(plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(0, 0, 0, 0))

# ---------------------------------------------------------------------------------------------------------------
# 8. Write SVG + 2× PNG
# ---------------------------------------------------------------------------------------------------------------
out <- "plots/us-births-ranked-area_ggplot.svg"
svglite(out, width = W / 72, height = H / 72, fix_text_size = FALSE); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
svg <- sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg)
svg <- sub("<svg ", "<svg xml:space='preserve' ", svg, fixed = TRUE)
svg <- gsub(sprintf("font-family: \"?%s\"?;", MONO), "font-family: &quot;IBM Plex Mono&quot;, &quot;DejaVu Sans Mono&quot;, Menlo, monospace;", svg)
# The title is the only bold serif text, so they can be told apart from the notes even when both fall back to Georgia
svg <- gsub(sprintf("(font-weight: bold;fill: #[0-9A-F]+; )font-family: \"?%s\"?;", TITLE_SERIF), "\\1font-family: &quot;Playfair Display&quot;, Georgia, serif;", svg)
svg <- gsub(sprintf("font-family: \"?%s\"?;", SANS), "font-family: Lato, &quot;Helvetica Neue&quot;, Helvetica, Arial, sans-serif;", svg)
svg <- gsub(sprintf("font-family: \"?%s\"?;", SERIF), "font-family: Lora, Georgia, serif;", svg)
writeLines(svg, out)

out_png <- sub("\\.svg$", ".png", out)
if (requireNamespace("rsvg", quietly = TRUE)) {
  rsvg::rsvg_png(out, out_png, width = W * 2, height = H * 2)
} else {
  ragg::agg_png(out_png, width = W * 2, height = H * 2, res = 144, background = "white"); print(p); invisible(dev.off())
}
