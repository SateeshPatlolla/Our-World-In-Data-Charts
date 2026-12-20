# U.S. household types, 1976–2021: ranked stacked area chart ("bump area"), rebuilt in ggplot2.
#
# Each year the household types are stacked by rank: the most common at the top, the least common at the bottom.
# When two types swap rank, their bands cross over one year with an S-shaped transition.
#
# Input: household_types_digitized.csv: year, household_type, share_pct, rank
#   Shares were measured from the published chart (source: Current Population Survey / IPUMS), so they are
#   approximate (about ± 0.5 percentage points); rank is the stacking order read from the same chart.
#   With your own data, leave out the rank column and it is computed from share_pct.
# Drawn on an 880 × 880 px canvas (y down) with the same coordinates as the D3 version; writes SVG and a 2× PNG.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(tidyr); library(ggplot2); library(svglite) })

# ---------------------------------------------------------------------------------------------------------------
# 1. Data
# ---------------------------------------------------------------------------------------------------------------
df <- read.csv("data/household_types_digitized.csv")
if (!"rank" %in% names(df)) df <- df |> group_by(year) |> mutate(rank = rank(-share_pct, ties.method = "first")) |> ungroup()

TYPES <- c("married_children", "married_no_children", "one_person", "extended", "single_mother", "composite", "single_father")
NAMES <- list(married_children = c("MARRIED COUPLE", "WITH CHILDREN"), married_no_children = c("MARRIED COUPLE", "WITH NO CHILDREN"),
              one_person = "ONE-PERSON", extended = "EXTENDED", single_mother = "SINGLE MOTHER", composite = "COMPOSITE",
              single_father = "SINGLE FATHER")
FILL <- c(married_children = "#D8C567", married_no_children = "#F6F0D7", one_person = "#D69F9E", extended = "#A2B7A6",
          single_mother = "#E4D58E", composite = "#A085A5", single_father = "#EFE2AE")

# End labels: the published chart's rounded figures (digitized shares can be half a point off).
# Set to NULL to label with round(share_pct) instead.
LABEL_START <- c(married_children = 37, married_no_children = 23, one_person = 21, extended = 7, single_mother = 7, composite = 4, single_father = 1)
LABEL_END   <- c(one_person = 28, married_no_children = 22, married_children = 21, composite = 11, extended = 9, single_mother = 6, single_father = 2)

Y0 <- min(df$year); Y1 <- max(df$year)

# ---------------------------------------------------------------------------------------------------------------
# 2. Canvas, scales, fonts
# ---------------------------------------------------------------------------------------------------------------
W <- 880; H <- 880
X0 <- 168; X1 <- 720                      # x of first and last year
TOP <- 86; BOTTOM <- 757                  # stack extent
GAP <- 5                                  # white space between bands
xs <- function(yr) X0 + (yr - Y0) / (Y1 - Y0) * (X1 - X0)
installed <- unique(systemfonts::system_fonts()$family)
pick_font <- function(...) { f <- c(...)[c(...) %in% installed]; if (length(f)) f[1] else "sans" }
MONO  <- pick_font("IBM Plex Mono", "Courier Prime", "DejaVu Sans Mono", "Courier New")
SERIF <- pick_font("Lora", "Georgia", "DejaVu Serif")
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
    if (i == 1) {                                                     # the top band carries the "of U.S. households" note
      lines <- tibble(text = c(nm, paste0(pct, "% of U.S."), "Households", paste("in", yr)), col = c(rep(DARK, length(nm)), rep(GREY, 3)), inline = NA_character_)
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
  ~type,              ~x_year, ~hjust, ~year, ~text,
  "married_children",  1986.5,  0.5,   1986,  c("As people wait longer to have kids,", "households of married couples", "with children are less common."),
  "one_person",        2010,    0.5,   2010,  c("It is most common to", "live alone these days."),
  "composite",         1998.6,  0,     2008,  c("It is also more common now to live with", "roommates and/or non-family.")
) |>
  rowwise() |>
  reframe(x = xs(x_year), hjust = hjust, text = text, n = length(text), line = seq_along(text), c = centre_at(type, year)) |>
  mutate(y = c + (line - (n + 1) / 2) * 18)

# ---------------------------------------------------------------------------------------------------------------
# 6. Axes: a tick every year, longer ticks at decades and the first year
# ---------------------------------------------------------------------------------------------------------------
ticks <- tibble(year = Y0:Y1, long = year %% 10 == 0 | year == Y0)
axis_labels <- c(Y0, seq(ceiling(Y0 / 10) * 10, Y1, 10))
AX_TOP <- 70; AX_BOT <- 775

# ---------------------------------------------------------------------------------------------------------------
# 7. Chart
# ---------------------------------------------------------------------------------------------------------------
draw_order <- edges |> group_by(household_type) |> summarise(r = mean(rank)) |> arrange(desc(r)) |> pull(household_type)
bands <- bands |> mutate(household_type = factor(household_type, levels = draw_order)) |> arrange(household_type)

p <- ggplot() +
  geom_polygon(data = bands, aes(x, y, group = household_type, fill = I(FILL[as.character(household_type)])),
               colour = "white", linewidth = lw(2)) +
  # axes
  geom_segment(data = ticks, aes(x = xs(year), xend = xs(year), y = AX_TOP - ifelse(long, 8, 4), yend = AX_TOP), colour = DARK, linewidth = lw(1)) +
  geom_segment(data = ticks, aes(x = xs(year), xend = xs(year), y = AX_BOT, yend = AX_BOT + ifelse(long, 8, 4)), colour = DARK, linewidth = lw(1)) +
  annotate("text", x = xs(axis_labels), y = AX_TOP - 14, label = axis_labels, vjust = 0, size = px(11), family = MONO, colour = DARK) +
  annotate("text", x = xs(axis_labels), y = AX_BOT + 28, label = axis_labels, vjust = 0, size = px(11), family = MONO, colour = DARK) +
  # end labels
  geom_text(data = bind_rows(left, right), aes(x, y, label = text, colour = I(col), hjust = hjust), vjust = 0.5, size = px(NAME_SIZE), family = MONO) +
  geom_text(data = inline_pct, aes(x_pct, y, label = inline, hjust = hjust), colour = GREY, vjust = 0.5, size = px(NAME_SIZE), family = MONO) +
  # annotations
  geom_text(data = notes, aes(x, y, label = text, hjust = hjust), vjust = 0.5, size = px(13.5), family = SERIF, colour = DARK) +
  # source
  annotate("text", x = W - 38, y = 836, label = "SOURCE: CURRENT POPULATION SURVEY / IPUMS", hjust = 1, size = px(9), family = MONO, colour = "#555555") +
  annotate("text", x = 38, y = 836, label = "VALUES DIGITIZED FROM THE PUBLISHED CHART", hjust = 0, size = px(9), family = MONO, colour = "#9a9a9a") +
  scale_y_reverse() +
  coord_fixed(xlim = c(0, W), ylim = c(H, 0), expand = FALSE, clip = "on") +
  theme_void() +
  theme(plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(0, 0, 0, 0))

# ---------------------------------------------------------------------------------------------------------------
# 8. Write SVG + 2× PNG
# ---------------------------------------------------------------------------------------------------------------
out <- "plots/household-types-ranked-area_ggplot.svg"
svglite(out, width = W / 72, height = H / 72, fix_text_size = FALSE); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
svg <- sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg)
svg <- sub("<svg ", "<svg xml:space='preserve' ", svg, fixed = TRUE)
svg <- gsub(sprintf("font-family: \"?%s\"?;", MONO), "font-family: &quot;IBM Plex Mono&quot;, &quot;DejaVu Sans Mono&quot;, Menlo, monospace;", svg)
svg <- gsub(sprintf("font-family: \"?%s\"?;", SERIF), "font-family: Lora, Georgia, serif;", svg)
writeLines(svg, out)

out_png <- sub("\\.svg$", ".png", out)
if (requireNamespace("rsvg", quietly = TRUE)) {
  rsvg::rsvg_png(out, out_png, width = W * 2, height = H * 2)
} else {
  ragg::agg_png(out_png, width = W * 2, height = H * 2, res = 144, background = "white"); print(p); invisible(dev.off())
}