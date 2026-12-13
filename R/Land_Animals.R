# How many land animals are killed for meat and eggs? (2024)
# ggplot2 rebuild of the Our World in Data pictogram by Pablo Rosado, written to SVG with svglite.
#
# Data: FAOSTAT (2025); Our World in Data estimates following methodology by Faunalytics.
#       One icon = 1 billion animals. Meat counts come from OWID's "Land animals killed for meat production" CSV
#       (FAOSTAT); the egg-production count is an OWID estimate that isn't in that CSV, so it is set by hand.
# Icons: animal_icons.csv holds vector outlines of eight openly licensed icons (converted from SVG; one row per
#        outline point, with the SVG path it belongs to and that path's fill rule). Coordinates are 0–1.
#        chicken, pig, cow: Healthicons (MIT) · rabbit, egg: Material Design Icons (Apache-2.0) ·
#        duck, sheep: game-icons.net by Lorc/Delapouite (CC BY 3.0) · chick: Fluent Emoji (MIT), filled as a silhouette.
#
# The page is 850 × 638 px: a blank canvas in pixel units with y pointing down.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(ggtext); library(svglite) })

W <- 850; H <- 638
BG <- "#fffbf5"; INK <- "#2d2e2d"; GREY <- "#5b5b5b"; MUTED <- "#858585"
NAVY <- "#00295b"; MAROON <- "#883039"; BROWN <- "#9a5129"
px <- function(s) s / ggplot2::.pt                          # text size in px -> geom_text size

# ---- data: world animals killed for meat, in billions ----
YEAR <- 2024
EGG_CHICKENS <- 14                                                   # OWID estimate: laying hens + culled male chicks
world <- read.csv("data/land-animals-killed-for-meat-production/land-animals-killed-for-meat-production.csv") |>
  filter(entity == "World", year == YEAR)
stopifnot(nrow(world) == 1)
killed <- function(...) sum(unlist(world[paste0("land_animals_killed__animal_", c(...))])) / 1e9
# icon groups: geese join ducks, goats join sheep, and the cow stands for cattle, turkeys, and the rest
meat <- round(c(
  chicken = killed("chickens"),
  duck    = killed("ducks", "geese"),
  pig     = killed("pigs"),
  sheep   = killed("sheep", "goats"),
  rabbit  = killed("rabbits"),
  cow     = killed("cattle", "turkeys", "other_land_animals")
))
others <- meat[names(meat) != "chicken"]

# ---- one row per section, icons listed in drawing order ----
sections <- tribble(
  ~section, ~billions,              ~colour, ~heading,                                                         ~heading_y, ~row_y,
  1,        unname(meat["chicken"]), NAVY,   "chickens were killed in meat production",                         101,        136,
  2,        EGG_CHICKENS,           MAROON,  "chickens were killed in egg production",                          387,        417,
  3,        sum(others),            BROWN,   "ducks, pigs, sheep, and other land animals were killed in meat production", 484, 518.5
)
icon_list <- bind_rows(
  tibble(section = 1, icon = rep("chicken", meat["chicken"])),
  tibble(section = 2, icon = c(rep("hen", ceiling(EGG_CHICKENS / 2)), rep("chick", floor(EGG_CHICKENS / 2)))),  # laying hens, and male chicks culled after hatching
  tibble(section = 3, icon = rep(names(others), others))
)
stopifnot(all(count(icon_list, section)$n == sections$billions))      # one icon per billion

# icon box sizes (px) and vertical nudges, measured from the original
box <- tribble(
  ~icon,     ~bw, ~bh, ~dy,
  "chicken",  33,  33,   0,
  "hen",      32,  27,  -1,
  "chick",    18,  18,   4,
  "duck",     30,  33,   0,
  "pig",      43,  24,   1,
  "sheep",    36,  34,   0,
  "rabbit",   26,  33,   0,
  "cow",      45,  31,   0
)

# ---- grid positions: 16 per row, 51.1 px apart; chicken rows 47.4 px apart ----
X0 <- 41; PITCH <- 51.1; ROW_GAP <- 47.4; PER_ROW <- 16
placed <- icon_list |>
  group_by(section) |>
  mutate(i = row_number() - 1, col = i %% PER_ROW, row = i %/% PER_ROW) |>
  ungroup() |>
  left_join(sections, by = "section") |>
  left_join(box, by = "icon") |>
  mutate(cx = X0 + col * PITCH, cy = row_y + row * ROW_GAP + dy, id = row_number())

# ---- icon outlines, fitted to each box ----
outlines <- read.csv("data/animal_icons_2.csv")
fit <- function(name, cx, cy, bw, bh, id, colour) {
  g <- filter(outlines, icon == name)
  k <- min(bw / diff(range(g$x)), bh / diff(range(g$y)))
  g |> mutate(px = cx + (x - mean(range(x))) * k, py = cy - (y - mean(range(y))) * k,
              shape = paste(id, path), sub = paste(id, ring), colour = colour)
}
shapes <- bind_rows(lapply(seq_len(nrow(placed)), function(j) {
  a <- placed[j, ]
  base <- if (a$icon == "hen") "chicken" else a$icon
  out <- fit(base, a$cx, a$cy, a$bw, a$bh, a$id, a$colour)
  if (a$icon == "hen") {                          # three eggs around the hen's feet
    out <- bind_rows(out,
      fit("egg", a$cx - 14, a$cy + 17, 6, 8, paste0(a$id, "e1"), a$colour),
      fit("egg", a$cx - 8,  a$cy + 21, 6, 8, paste0(a$id, "e2"), a$colour),
      fit("egg", a$cx + 15, a$cy + 17, 6, 8, paste0(a$id, "e3"), a$colour))
  }
  out
}))

# ---- text ----
headings <- sections |>
  mutate(label = sprintf("<b><span style='color:%s'>%d billion</span> %s</b>", colour, billions, heading))
note <- paste0(
  "<b>Note:</b> Chickens killed in egg production include male chickens, most culled soon after hatching, and laying hens. Some are later sold for meat, so adding up<br>",
  "the numbers would count those chickens twice. The duck icons include geese, the sheep include goats, and the cow includes cattle, turkeys, and the rest.")
rt <- function(x, y, label, size, colour = MUTED, hjust = 0)
  geom_richtext(data = data.frame(x = x, y = y, label = label), aes(x, y, label = label), hjust = hjust, vjust = 0,
                size = px(size), family = "Lato", colour = colour, fill = NA, label.colour = NA,
                label.padding = unit(0, "pt"), label.margin = unit(0, "pt"), lineheight = 1.25)

p <- ggplot() +
  geom_polygon(data = filter(shapes, rule == "evenodd"), aes(px, py, group = shape, subgroup = sub, fill = I(colour)),
               rule = "evenodd") +
  geom_polygon(data = filter(shapes, rule == "winding"), aes(px, py, group = shape, subgroup = sub, fill = I(colour)),
               rule = "winding") +
  # header
  annotate("text", x = 16, y = 41, label = "How many land animals are killed for meat and eggs?", hjust = 0, vjust = 0,
           size = px(24.6), family = "Playfair Display SemiBold", colour = INK) +
  annotate("text", x = 16, y = 69, label = sprintf("Each icon represents 1 billion animals killed worldwide in %d.", YEAR), hjust = 0, vjust = 0,
           size = px(15), family = "Lato", colour = GREY) +
  # section headings
  geom_richtext(data = headings, aes(x = 16, y = heading_y, label = label), hjust = 0, vjust = 0, size = px(15.8),
                family = "Lato", colour = INK, fill = NA, label.colour = NA,
                label.padding = unit(0, "pt"), label.margin = unit(0, "pt")) +
  # footer
  rt(16, 585, note, 11.2) +                     # multi-line text anchors at its last line
  rt(16, 602, "<b>Data source:</b> FAOSTAT (2025); Our World in Data estimates following methodology by Faunalytics", 11.2) +
  rt(16, 620, "<b>OurWorldinData.org</b> — Research and data to make progress against the world’s largest problems.", 10.2) +
  rt(834, 620, "Licensed under <b>CC-BY</b> by the author <b>Pablo Rosado</b>", 10.2, hjust = 1) +
  annotate("text", x = 834, y = 547, hjust = 1, vjust = 0, size = px(8.5), family = "Lato", colour = "#a3a3a3",
           label = "Icons: Healthicons, Fluent Emoji (MIT) · Material Design Icons (Apache-2.0) · game-icons.net by Lorc & Delapouite (CC BY 3.0)") +
  scale_x_continuous(limits = c(0, W), expand = c(0, 0)) +
  scale_y_reverse(limits = c(H, 0), expand = c(0, 0)) +
  coord_fixed(clip = "off") +
  theme_void() +
  theme(plot.background = element_rect(fill = BG, colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/land-animals-killed-for-food_ggplot.svg"
svglite(out, width = W / 72, height = H / 72, bg = BG); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)   # pt -> px page size