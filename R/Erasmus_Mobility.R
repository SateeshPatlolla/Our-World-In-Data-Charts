# Erasmus+ youth meetings abroad, by sending and hosting country (TidyTuesday 2022-03-08)
# Polar area diagram in the style of the 1901 Italian census plate (R/Census_1901.R): same palette, page and layout.
#
# Inputs (dataframes, built by R/Erasmus_data.R):
#   erasmus_flows.csv      origin × destination: participants each sending country sent to each hosting country
#   erasmus_countries.csv  sending countries in clockwise order, with the sector angle (angles sum to 360°)
#
# Geometry is derived from the data: sector angle = angle_deg; inside a sector the destinations are stacked from the
# centre outward in legend order, and each band's outer radius is R·sqrt(cumulative / total), so band area ∝ count.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(systemfonts); library(svglite) })

flows <- read.csv("data/erasmus_flows.csv")
comps <- read.csv("data/erasmus_countries.csv") |> arrange(order)

DEST <- flows |> distinct(destination, destination_order) |> arrange(destination_order) |> pull(destination)
# the plate's 16 tints in legend order, except that the light tan goes to "Other" (outermost, the largest band) so the
# residual reads as background rather than the darkest ring
PALETTE <- setNames(c("#b0983a", "#1f201a", "#405550", "#827a51", "#974932", "#697158", "#405229", "#41524a",
                      "#7a682b", "#647a64", "#a9802f", "#5e682c", "#545f46", "#866e47", "#4b3a2d", "#b38e63"), DEST)

W <- 1000; H <- 1300; CX <- 470.7; CY <- 706.7; R <- 427
PAPER <- "#c9c3a1"; INK <- "#2d2c1e"; SERIF <- "DejaVu Serif"; SANS <- "Liberation Sans"
px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt
pos <- function(r, a) list(x = CX + r * sin(a * pi / 180), y = CY - r * cos(a * pi / 180))   # a: degrees clockwise from north

# scale of the diagram: participants per degree of arc, and page area (px²) per 100 participants
PER_DEG <- sum(comps$abroad) / 360
PX2_PER_100 <- pi * R^2 / 360 / PER_DEG * 100

# ---- sectors and bands from the dataframes ----
comps <- comps |> mutate(a1 = cumsum(angle_deg), a0 = a1 - angle_deg)
bands <- flows |>
  inner_join(comps |> select(origin, a0, a1), by = "origin") |>
  arrange(origin_order, destination_order) |>
  group_by(origin) |>
  mutate(total = sum(participants), cum = cumsum(participants),
         r1 = R * sqrt(cum / total), r0 = R * sqrt((cum - participants) / total)) |>
  ungroup() |> filter(participants > 0)

annulus <- function(r0, r1, a0, a1, id) {
  n <- max(3, ceiling((a1 - a0) / 0.5)); a <- seq(a0, a1, length.out = n)
  o <- pos(r1, a); i <- pos(r0, rev(a))
  data.frame(x = c(o$x, i$x), y = c(o$y, i$y), id = id)
}
polys <- bind_rows(lapply(seq_len(nrow(bands)), function(k) with(bands[k, ],
  cbind(annulus(r0, r1, a0, a1, k), fill = PALETTE[[destination]]))))

seps <- with(pos(R, comps$a0), data.frame(x = x, y = y))
circle <- as.data.frame(pos(R, seq(0, 360, length.out = 721)))

# ---- text helpers ----
tw <- function(txt, size, family, bold = FALSE, italic = FALSE)
  string_width(txt, family = family, weight = if (bold) "bold" else "normal", italic = italic, size = size, res = 720) / 10
txt <- function(x, y, label, size, family = SANS, fontface = "plain", hjust = 0, angle = 0, colour = INK)
  annotate("text", x = x, y = y, label = label, size = px(size), family = family, fontface = fontface, hjust = hjust, vjust = 0,
           angle = angle, colour = colour)
# letter-spaced line (the title is set with tracking on the plate)
spaced <- function(xc, y, label, size, spacing, family, fontface = "bold") {
  ch <- strsplit(label, "")[[1]]; w <- vapply(ch, function(c) tw(c, size, family, fontface == "bold"), numeric(1)) + spacing
  x0 <- xc - (sum(w) - spacing) / 2 + c(0, cumsum(w)[-length(w)])
  annotate("text", x = x0, y = y, label = ch, size = px(size), family = family, fontface = fontface, hjust = 0, vjust = 0, colour = INK)
}
# justified line: words spread to fill [x0, x1]
justified <- function(x0, x1, y, line, size, justify = TRUE) {
  words <- strsplit(line, " ")[[1]]; w <- vapply(words, function(s) tw(s, size, SANS, TRUE, TRUE), numeric(1))
  gap <- if (justify && length(words) > 1) (x1 - x0 - sum(w)) / (length(words) - 1) else tw(" ", size, SANS, TRUE, TRUE)
  xs <- x0 + c(0, cumsum(w + gap)[-length(w)])
  annotate("text", x = xs, y = y, label = words, size = px(size), family = SANS, fontface = "bold.italic", hjust = 0, vjust = 0, colour = INK)
}

NOTE <- c("(For each of the sixteen countries that sent the most young people abroad, the participants in transnational Erasmus+ youth",
          "meetings were counted by the country that hosted the meeting. The width of the arc of each sector corresponds to the number of",
          "participants that the country sent abroad. The shades of tint marked in the sectors correspond to the countries in which the meet-",
          "ings were held. Meetings held in the sending country itself are left out).")
note_layers <- lapply(seq_along(NOTE), function(i)
  justified(if (i == 1) 169 else 204.5, 776, 143.8 + (i - 1) * 10.65, NOTE[i], 9.4, justify = i < length(NOTE)))

# sector labels: tangential, rotated with the sector (lower half upside down, as printed)
lab <- comps |> mutate(mid = (a0 + a1) / 2,
                       nx = pos(R + 9, mid)$x, ny = pos(R + 9, mid)$y, gx = pos(R + 24, mid)$x, gy = pos(R + 24, mid)$y,
                       name = toupper(origin), ang = sub("°", "° ", angle_label))

# legend
LX <- c(477.5, 533.5, 587.7, 647.3, 703.2, 759.3, 816.5, 872.5)
leg <- data.frame(dest = DEST, x = LX[(seq_along(DEST) - 1) %% 8 + 1], y = ifelse(seq_along(DEST) <= 8, 1217, 1261.5)) |>
  mutate(label = ifelse(dest == "United Kingdom", "Utd. Kingdom", dest), fill = PALETTE[dest])

p <- ggplot() +
  geom_polygon(data = polys, aes(x, y, group = id, fill = I(fill), colour = I(fill)), linewidth = lw(0.3)) +
  annotate("segment", x = CX, y = CY, xend = seps$x, yend = seps$y, colour = "#1c1b14", alpha = 0.8, linewidth = lw(0.7)) +
  geom_path(data = circle, aes(x, y), colour = "#1c1b14", alpha = 0.8, linewidth = lw(0.8)) +
  geom_text(data = lab, aes(nx, ny, label = name, angle = -mid), size = px(12.5), family = SANS, fontface = "bold", vjust = 0, colour = INK) +
  geom_text(data = lab, aes(gx, gy, label = ang, angle = -mid), size = px(11), family = SERIF, vjust = 0, colour = INK) +
  # header
  txt(35, 25, "Erasmus+ data, via TidyTuesday (2022-03-08).", 10.5, SERIF, "bold") +
  txt(911, 23, "Tav. 1.", 10.5, SERIF, "bold", hjust = 1) +
  spaced(473, 104.5, "PARTICIPANTS IN ERASMUS+ YOUTH MEETINGS ABROAD", 15.5, 1.6, SERIF) +
  txt(473, 125, "classified by the country that hosted the meeting, academic years 2014–15 to 2019–20.", 12.2, SANS, "bold", hjust = 0.5) +
  note_layers +
  # scale + legend
  txt(124, 1220.5, "Scale of the diagram:", 12, SANS, "bold", hjust = 0.5) +
  txt(124, 1238.5, sprintf("1° per %.1f participants", PER_DEG), 11.2, SERIF, hjust = 0.5) +
  txt(124, 1253, sprintf("px² %s per 100 participants", format(round(PX2_PER_100), big.mark = ",")), 11.2, SERIF, hjust = 0.5) +
  geom_text(data = leg, aes(x, y, label = label), size = px(7.4), family = SERIF, fontface = "bold", vjust = 0, colour = INK) +
  geom_rect(data = leg, aes(xmin = x - 18.9, xmax = x + 18.9, ymin = y + 7, ymax = y + 22.5, fill = I(fill)), colour = "#1c1b14", linewidth = lw(0.8)) +
  scale_y_reverse() +
  coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE, clip = "on") +
  theme_void() +
  theme(plot.background = element_rect(fill = PAPER, colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/erasmus-youth-meetings-abroad_ggplot.svg"
svglite(out, width = W / 72, height = H / 72, bg = PAPER); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)
