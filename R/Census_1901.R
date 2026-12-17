# Abitanti censiti fuori della provincia di nascita (Direzione Generale della Statistica, 1901 census, Tav. 6)
# ggplot2 rebuild of the polar area diagram, written to SVG. Same palette and layout as the D3 version.
#
# Inputs (dataframes):
#   census1901_born_outside_province.csv  origin × destination: people counted outside their province of birth,
#                                         per 100,000 born in the origin compartment (read off the plate: band area ∝ count)
#   census1901_compartments.csv           origin compartments in clockwise order, with the sector angle printed on the plate
#                                         (1° = 315 people per 100,000 born)
#
# Geometry is derived from the data: sector angle = angle_deg; inside a sector the destinations are stacked from the
# centre outward in legend order, and each band's outer radius is R·sqrt(cumulative / total), so band area ∝ count.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(systemfonts); library(svglite) })

flows <- read.csv("data/census1901_born_outside_province.csv")
comps <- read.csv("data/census1901_compartments.csv") |> arrange(order)

DEST <- c("Abruzzi", "Umbria", "Basilicata e Calabria", "Puglie", "Marche", "Sardegna", "Sicilia", "Romagne",
          "Ducati", "Campania", "Veneto", "Toscana", "Lazio", "Lombardia", "Liguria", "Piemonte")
PALETTE <- setNames(c("#b0983a", "#1f201a", "#405550", "#827a51", "#974932", "#697158", "#405229", "#41524a",
                      "#7a682b", "#647a64", "#a9802f", "#5e682c", "#545f46", "#866e47", "#b38e63", "#4b3a2d"), DEST)

W <- 1000; H <- 1300; CX <- 470.7; CY <- 706.7; R <- 427
PAPER <- "#c9c3a1"; INK <- "#2d2c1e"; SERIF <- "DejaVu Serif"; SANS <- "Liberation Sans"
px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt
pos <- function(r, a) list(x = CX + r * sin(a * pi / 180), y = CY - r * cos(a * pi / 180))   # a: degrees clockwise from north

# ---- sectors and bands from the dataframes ----
comps <- comps |> mutate(a1 = cumsum(angle_deg), a0 = a1 - angle_deg)
bands <- flows |>
  inner_join(comps |> select(origin, a0, a1), by = "origin") |>
  arrange(origin_order, destination_order) |>
  group_by(origin) |>
  mutate(total = sum(per_100000_born), cum = cumsum(per_100000_born),
         r1 = R * sqrt(cum / total), r0 = R * sqrt((cum - per_100000_born) / total)) |>
  ungroup() |> filter(per_100000_born > 0)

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

NOTE <- c("(Per 100,000 individui nati in ciascun compartimento fu calcolato quanti se ne trovavano in altra provincia del compartimento",
          "medesimo e quanti in ciascuno degli altri compartimenti. L\u2019ampiezza dell\u2019arco dei settori corrisponde per ciascun compartimento",
          "alla proporzione dei censiti fuori della provincia di nascita. Le gradazioni di tinte segnate nei settori corrispondono ai com-",
          "partimenti nei quali tali individui furono censiti).")
note_layers <- lapply(seq_along(NOTE), function(i)
  justified(if (i == 1) 169 else 204.5, 776, 143.8 + (i - 1) * 10.65, NOTE[i], 9.4, justify = i < length(NOTE)))

# sector labels: tangential, rotated with the sector (lower half upside down, as printed)
lab <- comps |> mutate(mid = (a0 + a1) / 2,
                       nx = pos(R + 9, mid)$x, ny = pos(R + 9, mid)$y, gx = pos(R + 24, mid)$x, gy = pos(R + 24, mid)$y,
                       name = toupper(origin), ang = sub("\u00b0", "\u00b0 ", angle_label))

# legend
LX <- c(477.5, 533.5, 587.7, 647.3, 703.2, 759.3, 816.5, 872.5)
leg <- data.frame(dest = DEST, x = LX[(seq_along(DEST) - 1) %% 8 + 1], y = ifelse(seq_along(DEST) <= 8, 1217, 1261.5)) |>
  mutate(label = ifelse(dest == "Basilicata e Calabria", "Basilic. e Calabr.", dest), fill = PALETTE[dest])

p <- ggplot() +
  geom_polygon(data = polys, aes(x, y, group = id, fill = I(fill), colour = I(fill)), linewidth = lw(0.3)) +
  annotate("segment", x = CX, y = CY, xend = seps$x, yend = seps$y, colour = "#1c1b14", alpha = 0.8, linewidth = lw(0.7)) +
  geom_path(data = circle, aes(x, y), colour = "#1c1b14", alpha = 0.8, linewidth = lw(0.8)) +
  geom_text(data = lab, aes(nx, ny, label = name, angle = -mid), size = px(12.5), family = SANS, fontface = "bold", vjust = 0, colour = INK) +
  geom_text(data = lab, aes(gx, gy, label = ang, angle = -mid), size = px(11), family = SERIF, vjust = 0, colour = INK) +
  # header
  txt(35, 25, "Direzione Generale della Statistica.", 10.5, SERIF, "bold") +
  txt(911, 23, "Tav. 6.", 10.5, SERIF, "bold", hjust = 1) +
  spaced(473, 104.5, "ABITANTI CENSITI FUORI DELLA PROVINCIA DI NASCITA", 15.5, 1.6, SERIF) +
  txt(473, 125, "classificati secondo i compartimenti nei quali erano presenti il 10 febbraio 1901.", 12.2, SANS, "bold", hjust = 0.5) +
  note_layers +
  # scale + legend
  txt(124, 1220.5, "Scala del diagramma:", 12, SANS, "bold", hjust = 0.5) +
  txt(124, 1238.5, "1\u00b0 per 315 individui", 11.2, SERIF, hjust = 0.5) +
  txt(124, 1253, "mm.\u00b2 30.75 per 100 individui", 11.2, SERIF, hjust = 0.5) +
  geom_text(data = leg, aes(x, y, label = label), size = px(7.4), family = SERIF, fontface = "bold", vjust = 0, colour = INK) +
  geom_rect(data = leg, aes(xmin = x - 18.9, xmax = x + 18.9, ymin = y + 7, ymax = y + 22.5, fill = I(fill)), colour = "#1c1b14", linewidth = lw(0.8)) +
  scale_y_reverse() +
  coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE, clip = "on") +
  theme_void() +
  theme(plot.background = element_rect(fill = PAPER, colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/abitanti-censiti-fuori-provincia-1901_ggplot.svg"
svglite(out, width = W / 72, height = H / 72, bg = PAPER); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)