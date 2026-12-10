# Number of animals in factory farms in the United States (2022)
# ggplot2 rebuild of the Our World in Data infographic by Hannah Ritchie, written to SVG with svglite.
#
# Data: Sentience Institute (2024), based on USDA and US EPA. The six pairs of counts are the published
#       figures; the factory-farmed share is calculated from them.
# Icons: animal_icons.csv holds vector outlines of six openly licensed icons (converted from SVG; one row per
#        outline point, with the SVG path it belongs to and that path's fill rule):
#        chicken, cow, pig: Healthicons (MIT) · fish, turkey, egg: Material Design Icons (Apache-2.0).
#        Coordinates are normalised to 0–1; chicken, cow and pig are mirrored to face right.
#
# The page is 820 × 1134 px. The plot is a blank canvas in pixel units (y pointing down),
# so every position below is a pixel position.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(svglite) })

W <- 820; H <- 1134
BG <- "#fffaf4"; INK <- "#333333"; GREY <- "#666666"; RED <- "#c0272d"; BLUE <- "#2e3191"; LINK <- "#484393"
px <- function(s) s / ggplot2::.pt                      # text size in px -> geom_text size

# ---- data ----
animals <- tribble(
  ~animal,           ~factory,  ~not_factory, ~icon,     ~cy,  ~box_w, ~box_h,
  "Chickens",         9.2e9,     3.5e6,       "chicken",  246,  96,     100,
  "Farmed fish",      530e6,     0,           "fish",     386,  112,    72,
  "Egg-laying hens",  380e6,     6.6e6,       "chicken",  536,  90,     92,
  "Turkeys",          260e6,     420e3,       "turkey",   696,  100,    104,
  "Cows",             66e6,      22e6,        "cow",      851,  130,    100,
  "Pigs",             73e6,      1.0e6,       "pig",      992,  142,    86
) |>
  mutate(share = factory / (factory + not_factory))

# "9.2 billion", "530 million", "1.0 million", "420,000", "0" — two significant figures, as in the original
fmt_count <- function(v) {
  vapply(v, function(x) {
    if (x == 0) return("0")
    unit <- if (x >= 1e9) c(1e9, " billion") else if (x >= 1e6) c(1e6, " million") else c(1, "")
    n <- signif(x / as.numeric(unit[1]), 2)
    num <- if (n < 10) sprintf("%.1f", n) else format(n, big.mark = ",", scientific = FALSE)
    paste0(num, unit[2])
  }, character(1))
}
# one decimal, but two when one decimal would round a share below 100% up to 100%; drop ".0"
fmt_share <- function(s) {
  p <- s * 100
  out <- ifelse(p < 100 & round(p, 1) >= 100, sprintf("%.2f", p), sprintf("%.1f", p))
  sub("\\.0$", "", out)
}
animals <- animals |>
  mutate(red  = sprintf("%s factory-farmed (%s%%)", fmt_count(factory), fmt_share(share)),
         blue = sprintf("%s not factory-farmed", fmt_count(not_factory)))

# ---- icons: fit each outline into its box, centred at (ICON_X, cy) ----
ICON_X <- 190
icons <- read.csv("data/animal_icons.csv")
place_icon <- function(icon_name, cx, cy, box_w, box_h, id) {
  g <- filter(icons, icon == icon_name)
  w <- diff(range(g$x)); h <- diff(range(g$y))
  k <- min(box_w / w, box_h / h)
  g |> mutate(px = cx + (x - mean(range(x))) * k,
              py = cy - (y - mean(range(y))) * k,          # canvas y points down
              shape = paste(id, path), sub = paste(id, ring), id = id)
}
icon_df <- bind_rows(lapply(seq_len(nrow(animals)), function(i) {
  a <- animals[i, ]
  shift <- if (a$animal == "Egg-laying hens") -8 else 0      # hen sits a little higher to leave room for eggs
  place_icon(a$icon, ICON_X, a$cy + shift, a$box_w, a$box_h, a$animal)
}))
# three eggs around the hen's feet, as in the original
hen_cy <- animals$cy[animals$animal == "Egg-laying hens"]
eggs <- bind_rows(
  place_icon("egg", 146, hen_cy + 54, 20, 25, "egg1"),
  place_icon("egg", 172, hen_cy + 58, 20, 25, "egg2"),
  place_icon("egg", 231, hen_cy + 52, 20, 25, "egg3"))
egg_bases <- data.frame(x = c(146, 172, 231) - 9, xend = c(146, 172, 231) + 9,
                        y = hen_cy + c(54, 58, 52) + 13)

# ---- text positions ----
TEXT_X <- 292
txt <- bind_rows(
  animals |> transmute(x = TEXT_X, y = cy - 29, label = animal, colour = INK, face = "bold"),
  animals |> transmute(x = TEXT_X, y = cy,      label = red,    colour = RED,  face = "plain"),
  animals |> transmute(x = TEXT_X, y = cy + 29, label = blue,   colour = BLUE, face = "plain"))

p <- ggplot() +
  # icons: each SVG path drawn with its own fill rule, so eyes and other cut-outs stay open
  geom_polygon(data = filter(bind_rows(icon_df, eggs), rule == "evenodd"),
               aes(px, py, group = shape, subgroup = sub), fill = INK, rule = "evenodd") +
  geom_polygon(data = filter(bind_rows(icon_df, eggs), rule == "winding"),
               aes(px, py, group = shape, subgroup = sub), fill = INK, rule = "winding") +
  geom_segment(data = egg_bases, aes(x, y, xend = xend, yend = y), colour = INK, linewidth = 2.2 / 0.75 / ggplot2::.pt,
               lineend = "round") +
  # row text
  geom_text(data = txt, aes(x, y, label = label, colour = I(colour), fontface = face),
            hjust = 0, vjust = 0, size = px(24.3), family = "Lato") +
  # header
  annotate("text", x = 16, y = c(47, 88), label = c("Number of animals in factory farms", "in the United States"),
           hjust = 0, vjust = 0, size = px(37.5), family = "Playfair Display", colour = INK) +
  annotate("text", x = 15, y = c(117, 137, 157),
           label = c("Estimates are for 2022. “Factory farms” are defined as “concentrated animal feeding",
                     "operation (CAFO)” based on the US EPA’s definition of holding a large number of animals",
                     "in an intensive feeding operation for more than 45 days."),
           hjust = 0, vjust = 0, size = px(20.2), family = "Lato", colour = GREY) +
  # footer
  ggtext::geom_richtext(aes(x = 14, y = 1099, label = "<b>Data source:</b> Sentience Institute (2024) based on the USDA and US EPA."),
                        hjust = 0, vjust = 0, size = px(19), family = "Lato", colour = GREY,
                        fill = NA, label.colour = NA, label.padding = unit(0, "pt")) +
  annotate("text", x = 14, y = 1124, label = "OurWorldinData.org.", hjust = 0, vjust = 0,
           size = px(19), family = "Lato", colour = LINK) +
  ggtext::geom_richtext(aes(x = 806, y = 1124,
                            label = sprintf("Licensed under <span style='color:%s'>CC-BY</span> by the author Hannah Ritchie.", LINK)),
                        hjust = 1, vjust = 0, size = px(19), family = "Lato", colour = GREY,
                        fill = NA, label.colour = NA, label.padding = unit(0, "pt")) +
  annotate("text", x = 806, y = 1052, hjust = 1, vjust = 0, size = px(11.5), family = "Lato", colour = "#9a9a9a",
           label = "Icons: Healthicons (MIT), Material Design Icons (Apache-2.0)") +
  scale_x_continuous(limits = c(0, W), expand = c(0, 0)) +
  scale_y_reverse(limits = c(H, 0), expand = c(0, 0)) +
  coord_fixed(clip = "off") +
  theme_void() +
  theme(plot.background = element_rect(fill = BG, colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/factory-farms-us_ggplot.svg"
svglite(out, width = W / 72, height = H / 72, bg = BG); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)   # pt -> px page size