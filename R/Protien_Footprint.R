# How does the carbon footprint of protein-rich foods compare?
# Ridgeline rebuild in ggplot2. Data: protein_footprint_curves.csv / protein_footprint_foods.csv
# (curves traced from the published Our World in Data chart; Poore & Nemecek 2018).
# Drawn on a pixel canvas (1946 x 1900, y downwards) so the layout matches the D3 version.

library(ggplot2)
library(dplyr)
library(svglite)
library(systemfonts)

curves <- read.csv("data/protein_footprint_curves.csv")
foods  <- read.csv("data/protein_footprint_foods.csv") |> arrange(order)

W <- 1946; H <- 1900
px <- function(s) s / ggplot2::.pt          # font size in px -> ggplot size
lw <- function(w) w / 0.75 / ggplot2::.pt   # line width in px -> linewidth
X  <- function(v) 390.5 + v * (1767.5 - 390.5) / 30
BASE <- c(376, 472.3, 568.6, 664.6, 760.8, 857.1, 953.1, 1049.3, 1145.6, 1241.5, 1337.8, 1434, 1649.2)
HEIGHT_PX <- 100
SANS <- "Lato Light"; SERIF <- "Playfair Display"
GREY <- "#6d6d6d"

foods$base <- BASE[foods$order]
cv <- curves |> left_join(foods[, c("food", "base", "colour")], by = "food") |>
  mutate(px_x = X(emissions_kgco2eq), px_y = base - relative_production * HEIGHT_PX)

# polygons: curve then back along the baseline
poly <- cv |> group_by(food) |> group_modify(~ bind_rows(
  .x |> select(px_x, px_y),
  tibble(px_x = rev(range(.x$px_x)), px_y = .x$base[1]))) |> ungroup() |>
  left_join(foods[, c("food", "colour", "order")], by = "food")

# median dots at half the curve height
med <- foods |> filter(!is.na(median_kgco2eq)) |> rowwise() |>
  mutate(h = approx(curves$emissions_kgco2eq[curves$food == food], curves$relative_production[curves$food == food], median_kgco2eq)$y,
         cx = X(median_kgco2eq), cy = base - h * HEIGHT_PX / 2) |> ungroup()

# ---- text helpers -------------------------------------------------------------------------
TX <- list()
txt <- function(x, y, label, size, colour, hjust = 0, family = SANS, fontface = "plain")
  TX[[length(TX) + 1]] <<- data.frame(x, y, label = as.character(label), size, colour, hjust, family, fontface)
lines_txt <- function(x, y, lines, size, colour, dy = size * 1.08, hjust = 0)
  for (i in seq_along(lines)) txt(x, y + (i - 1) * dy, lines[i], size, colour, hjust)
sw <- function(s, size, face = "plain", family = SANS)
  string_width(s, family = family, italic = face == "italic", size = size, res = 720) / 10
# a line made of pieces with different faces/colours: list(list(text, face, colour), ...)
pieces <- function(x, y, parts, size, hjust = 0) {
  widths <- sapply(parts, function(p) sw(p[[1]], size, p[[2]]))
  x0 <- x - hjust * sum(widths)
  for (i in seq_along(parts)) txt(x0 + sum(widths[seq_len(i - 1)]), y, parts[[i]][[1]], size, parts[[i]][[3]], 0, fontface = parts[[i]][[2]])
}
SEG <- list()
seg <- function(x, y, colour, width = 1.5, dash = "solid", arrow = FALSE, group = length(SEG) + 1)
  SEG[[length(SEG) + 1]] <<- data.frame(x, y, colour, width, dash, arrow, group = paste0("g", group))
bez <- function(p0, p1, p2, p3, n = 40) { t <- seq(0, 1, length.out = n)
  list(x = (1-t)^3*p0[1] + 3*(1-t)^2*t*p1[1] + 3*(1-t)*t^2*p2[1] + t^3*p3[1],
       y = (1-t)^3*p0[2] + 3*(1-t)^2*t*p1[2] + 3*(1-t)*t^2*p2[2] + t^3*p3[2]) }
curve_arrow <- function(p0, p1, p2, p3, colour) { b <- bez(p0, p1, p2, p3); seg(b$x, b$y, colour, 2, arrow = TRUE) }

# ---- header ----
txt(12, 62, "How does the carbon footprint of protein-rich foods compare?", 61.5, "#2d2e2d", family = SERIF)
lines_txt(12, 108, c("Greenhouse gas emissions from protein-rich foods are shown per 100 grams of protein across a global sample of",
  "38,700 commercially viable farms in 119 countries.", "The height of the curve represents the amount of production globally with that specific footprint.",
  "The white dot marks the median greenhouse gas emissions for each food product."), 33, GREY, dy = 35)

# ---- grid / axis ----
for (v in seq(5, 30, 5)) seg(c(X(v), X(v)), c(310, 1652), "#dcdcdc", 1, "22")
for (b in BASE) seg(c(240, 1850), c(b + 0.5, b + 0.5), "#e6e6e6", 1.4)
seg(c(X(0), X(0)), c(318, 1690), "#6d6e71", 1.4)
for (v in c(0, 10, 20, 30)) txt(X(v), 1686, v, 31, GREY, 0.5)
txt(1063, 1722, "Greenhouse gas emissions per 100 grams of protein", 33, GREY, 0.5)
txt(1063, 1756, "(kilograms of carbon dioxide equivalents; kgCO\u2082eq)", 28.5, GREY, 0.5)

# ---- row labels ----
LAB <- list("Beef" = list("Beef", "#662d91", 377), "Lamb" = list("Lamb", "#495158", 473),
  "Farmed shrimp" = list(c("Farmed", "shrimp"), "#0077a9", c(554, 598)), "Cheese" = list("Cheese", "#f7941d", 666),
  "Pork" = list("Pork", "#e2607a", 763), "Chicken" = list("Chicken", "#e2607a", 859), "Eggs" = list("Eggs", "#e2607a", 955),
  "Farmed fish" = list(c("Farmed", "fish"), "#283891", c(1040, 1083)), "Tofu" = list("Tofu", "#f36f46", 1148),
  "Beans" = list("Beans", "#056839", 1245), "Peas" = list("Peas", "#056839", 1341), "Nuts" = list("Nuts", "#905745", 1438),
  "Sum of all protein-rich foods" = list(c("Sum of all", "protein-rich", "foods"), "#bf1e2e", c(1583, 1620, 1657)))
for (l in LAB) for (i in seq_along(l[[1]])) txt(228, l[[3]][i], l[[1]][i], 44, l[[2]], 1)

# ---- median labels ----
ML <- list("Beef" = list("25", 1555, 336, 0.5, "#662d91"), "Lamb" = list("Average emissions = 20 kgCO\u2082eq", 1210, 420, 0.5, "#3c3c3c", c(430, 446)),
  "Farmed shrimp" = list("10 kgCO\u2082eq", 842, 520, 0, "#0077a9", c(530, 545)), "Cheese" = list("8.4 kgCO\u2082eq", 788, 618, 0, "#f7941d", c(621, 636)),
  "Pork" = list("6.5", 675, 728, 0, "#e2607a"), "Chicken" = list("4.3", 576, 880, 0, "#e2607a"), "Eggs" = list("3.8", 567, 909, 0, "#e2607a"),
  "Farmed fish" = list("3.5", 562, 1030, 0, "#283891"), "Tofu" = list("1.6", 448, 1075, 0, "#f36f46"), "Beans" = list("0.65", 441, 1203, 0, "#056839"),
  "Peas" = list("0.36", 433, 1299, 0, "#056839"), "Nuts" = list("-0.8", 362, 1401, 0, "#5a3a2c"))
for (f in names(ML)) { m <- ML[[f]]; txt(m[[2]], m[[3]], m[[1]], 25, m[[5]], m[[4]])
  if (length(m) == 6) { xm <- X(foods$median_kgco2eq[foods$food == f]); seg(c(xm, xm), m[[6]], m[[5]], 1.5) } }

# ---- annotations ----
P <- "#662d91"
lines_txt(563, 266, c("The dairy sector provides half of the world\u2019s beef.", "This beef creates 60% lower emissions than dedicated beef herds."), 24.5, P, 26)
seg(c(551, 551), c(296, 311), P, 2); seg(c(551, 1577), c(303.5, 303.5), P, 2); seg(c(1577, 1577), c(296, 311), P, 2)
lines_txt(1488, 190, c("Producing 100 grams of protein from beef", "emits 25 kilograms of CO\u2082eq, on average.",
  "But this ranges from 9kg (10th percentile)", "to 105 kgCO\u2082eq  (90th percentile) ."), 24.5, P, 28)
seg(c(1573, 1639, 1639), c(327.5, 327.5, 280), P, 1.3)

PINK <- "#e2607a"
lines_txt(773, 801, c("61% of pork, 81% of chicken, and 86% of eggs are produced intensively.", "These systems are fairly similar wherever they are in the world."), 25, PINK, 26)
curve_arrow(c(765, 797), c(700, 795), c(660, 788), c(632, 770), PINK)
curve_arrow(c(765, 808), c(690, 806), c(610, 803), c(548, 802), PINK)
curve_arrow(c(765, 821), c(640, 821), c(560, 835), c(528, 893), PINK)
lines_txt(1221, 1012, c("Feed and excreta at the bottom of warm, unaerated", "fish ponds can create more methane than cows."), 25, "#283891", 26)
curve_arrow(c(1215, 1013), c(1203, 1018), c(1198, 1030), c(1198, 1045), "#283891")
lines_txt(735, 1137, c("Only a fraction of the soy used to make tofu and soymilk is linked to deforestation.",
  "More than 96% soy from South America ends up as animal feed or cooking oil."), 25, "#f36f46", 26)
lines_txt(562, 1260, c("Symbiotic bacteria fix nitrogen in the roots of legumes, meaning",
  "they need little or no nitrogen fertilizer, leading to low emissions."), 25, "#056839", 26)
lines_txt(665, 1375, c("Many nut producers are carbon negative \u2013 even after accounting for other emissions and transport.",
  "This is because today, tree nuts are expanding onto cropland, removing CO\u2082 from the air."), 25, "#905745", 26)
curve_arrow(c(657, 1367), c(560, 1367), c(470, 1372), c(413, 1386), "#905745")

RED <- "#bf1e2e"
lines_txt(275, 1496, c("75% of protein production creates between", "-3 and 11 kg CO\u2082eq per 100g protein."), 26, RED, 29)
txt(905, 1496, "25% of production (between 11 and 250 kg CO\u2082eq) generates 70% of emissions from protein.", 25, RED)
pieces(905, 1525, list(list("In total, this is equivalent to 5 billion tonnes of CO\u2082eq \u2013 this is more than the EU\u2019s ", "plain", RED),
  list("total", "italic", RED), list(" emissions.", "plain", RED)), 25)
seg(c(275, 275), c(1539, 1555), RED, 2.2); seg(c(275, 1825), c(1547, 1547), RED, 2.2); seg(c(X(11), X(11)), c(1539, 1555), RED, 2.2)
red_head <- data.frame(x = c(1812, 1840, 1812, 1819), y = c(1538, 1547, 1556, 1547))

# ---- footer ----
NT <- "#676767"; LINK <- "#3b4e9f"
lines_txt(12, 1806, c("Note: Data refers to the greenhouse gas emissions of food products across a global sample of 38,700 commercially viable farms in 119 countries.",
  "Emissions are measured across the full supply-chain, from land use change through to the retailer and includes on-farm, processing, transport, packaging and retail emissions."), 18.8, NT, 21)
pieces(12, 1851, list(list("Data source: Joseph Poore and ThomasNemecek (2018). Reducing food\u2019s environmental impacts through producers and consumers. ", "plain", NT),
  list("Science", "italic", NT), list(".", "plain", NT)), 24.5)
pieces(12, 1880, list(list("OurWorldinData.org", "plain", LINK), list(" \u2013 Research and data to make progress against the world\u2019s largest problems.", "plain", NT)), 24.5)
pieces(1932, 1880, list(list("Licensed under ", "plain", NT), list("CC-BY", "plain", LINK), list(" by the authors Joseph Poore & Hannah Ritchie.", "plain", NT)), 24.5, hjust = 1)

TX <- bind_rows(TX); SEG <- bind_rows(SEG)
outline <- cv |> mutate(line_col = sapply(colour, function(c) { v <- col2rgb(c) * 0.7^0.6; rgb(v[1], v[2], v[3], maxColorValue = 255) }))

p <- ggplot() +
  annotate("rect", xmin = 0, xmax = W, ymin = 0, ymax = H, fill = "white") +
  geom_path(data = SEG |> filter(colour %in% c("#dcdcdc", "#e6e6e6")), aes(x, y, group = group, colour = colour, linewidth = lw(width), linetype = dash)) +
  geom_polygon(data = poly, aes(px_x, px_y, group = food, fill = colour), colour = NA) +
  geom_path(data = outline, aes(px_x, px_y, group = food, colour = line_col), linewidth = lw(1.2)) +
  geom_point(data = med, aes(cx, cy), colour = "white", size = 7 / 1.08) +
  geom_path(data = SEG |> filter(!colour %in% c("#dcdcdc", "#e6e6e6"), !arrow), aes(x, y, group = group, colour = colour, linewidth = lw(width)), lineend = "butt") +
  geom_path(data = SEG |> filter(arrow), aes(x, y, group = group, colour = colour), linewidth = lw(2),
            arrow = arrow(length = unit(7, "pt"), angle = 25, type = "closed")) +
  geom_polygon(data = red_head, aes(x, y), fill = RED) +
  geom_text(data = TX, aes(x, y, label = label, colour = colour, hjust = hjust, family = family, fontface = fontface), size = px(TX$size), vjust = 0) +
  scale_fill_identity() + scale_colour_identity() + scale_linewidth_identity() + scale_linetype_identity() +
  scale_y_reverse() + coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE) +
  theme_void() + theme(plot.margin = margin(0, 0, 0, 0))

out <- "plots/carbon-footprint-protein-foods_r.svg"
svglite(out, width = W / 72, height = H / 72, web_fonts = NULL)
print(p); dev.off()
s <- readLines(out, warn = FALSE) |> paste(collapse = "\n")
s <- sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), s)
writeLines(s, out)
cat("wrote", out, "\n")