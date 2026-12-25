# The IMF reports that fossil fuels received $7 trillion in subsidies in 2022; where do these numbers come from?
# ggplot2 rebuild of the Our World in Data chart (Hannah Ritchie), written to SVG. Same layout and palette as the D3 version.
#
# Input: fossil_fuel_subsidies_2022.csv — one row per component of the IMF estimate (Black et al. 2023):
#        component, group (explicit/implicit), share_pct, label, description, policy, text_colour
#        (label/description/policy lines separated by "|"). Bar segments and label positions are computed from share_pct.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(ggtext); library(svglite) })

df <- read.csv("data/fossil_fuel_subsidies_2022.csv", stringsAsFactors = FALSE, na.strings = "")
W <- 1283; H <- 728; X0 <- 102.1; X1 <- 1227.35
FILL <- c("Production subsidies" = "#8657a7", "Consumption subsidies" = "#a381bd", "Foregone VAT" = "#e1d5e9",
          "Air pollution" = "#fabe78", "Climate change" = "#fcd3a5", "Road use" = "#dcbe9a")
BG <- "#f8f7f2"; BORDER <- "#4e4e4e"; BAR_EDGE <- "#241b27"; INK <- "#2b2b2b"; TEXT <- "#4d4d4d"
PURPLE <- "#6a3497"; ORANGE <- "#d6914e"; ARROW <- "#c6823e"; NOTE <- "#88888a"
SANS <- "Lato"; SERIF <- "Playfair Display"
px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt

# ---- bar geometry from the shares ----
df <- df |> mutate(x1 = X0 + cumsum(share_pct) / sum(share_pct) * (X1 - X0),
                   x0 = lag(x1, default = X0), cx = (x0 + x1) / 2, fill = FILL[component])
by <- split(df, df$component)
explicit_pct <- sum(df$share_pct[df$group == "explicit"])
BARS <- data.frame(y0 = c(184, 502.5), y1 = c(342.5, 575))
segs <- merge(df, BARS) |> select(component, x0, x1, y0, y1, fill)

# ---- text helpers ----
split_lines <- function(s) if (is.na(s) || s == "") character(0) else strsplit(s, "|", fixed = TRUE)[[1]]
txt <- function(x, y, label, size, colour = TEXT, family = SANS, fontface = "plain", hjust = 0.5)
  annotate("text", x = x, y = y, label = label, size = px(size), family = family, colour = colour, fontface = fontface, hjust = hjust, vjust = 0)
lines_at <- function(s, x, y, dy, size, colour = TEXT, fontface = "plain", hjust = 0.5) {
  l <- split_lines(s); if (!length(l)) return(NULL); txt(x, y + (seq_along(l) - 1) * dy, l, size, colour, fontface = fontface, hjust = hjust) }
rich <- function(x, y, label, size, colour, hjust = 0.5, family = SANS)
  annotate("richtext", x = x, y = y, label = label, size = px(size), family = family, colour = colour, hjust = hjust, vjust = 0,
           fill = NA, label.colour = NA, label.padding = unit(0, "pt"), label.margin = unit(0, "pt"))
up_arrow <- function(x, ya, yb) annotate("segment", x = x, xend = x, y = yb, yend = ya, colour = "#333333", linewidth = lw(1.1),
                                          arrow = arrow(length = unit(4.5, "pt"), angle = 22, type = "closed"))

# labels inside the top bar
inside <- unlist(lapply(c("Consumption subsidies", "Air pollution", "Climate change", "Road use"), function(k) {
  d <- by[[k]]; light <- d$text_colour == "light"; nT <- length(split_lines(d$label)); y0 <- if (nT == 2) 229 else 240
  list(lines_at(d$label, d$cx, y0, 21, 20.5, if (light) "white" else INK, "bold"),
       lines_at(d$description, d$cx, y0 + nT * 21 + if (nT == 2) 1.5 else 9, 18.5, 18, if (light) "white" else TEXT))
}), recursive = FALSE)

# policy levers under the bottom bar
nudge <- c("Consumption subsidies" = -8, "Foregone VAT" = 7)
policy <- unlist(lapply(seq_len(nrow(df)), function(i) {
  d <- df[i, ]; ax <- if (i == 1) d$cx - 2 else d$cx
  lx <- if (i == 1) 91.5 else d$cx + ifelse(is.na(nudge[d$component]), 0, nudge[d$component])
  c(list(up_arrow(ax, 580, 595), lines_at(d$policy, lx, if (grepl("|", d$policy, fixed = TRUE)) 612.5 else 612, 17, 17.2, TEXT, "bold")),
    if (i == 1) list(annotate("path", x = c(lx, lx, ax), y = c(598, 595, 595), colour = "#333333", linewidth = lw(1.1))) else list())
}), recursive = FALSE)

prod <- by[["Production subsidies"]]; vat <- by[["Foregone VAT"]]
p <- ggplot() +
  annotate("rect", xmin = 0, xmax = W, ymin = 0, ymax = H, fill = BG) +
  lines_at("The IMF reports that fossil fuels received $7 trillion in subsidies in 2022;|where do these numbers come from?", 25, 46, 31.5, 31, "#333333", hjust = 0) +
  annotate("rect", xmin = 22, xmax = 1257, ymin = c(114, 466.5), ymax = c(451, 638), fill = "white", colour = BORDER, linewidth = lw(1.2)) +
  # headings + arrows
  rich(202, 148.5, sprintf("<b>%d%%</b> in the form of", explicit_pct), 26.5, PURPLE) +
  rich(202, 175, "<b><i>explicit</i></b> subsidies", 26.5, PURPLE) +
  rich(820, 142.5, "<b>77% \u2014 $5.7 trillion</b> \u2014 were in the form of", 26.5, ORANGE) +
  rich(820, 168.5, "<b><i>implicit</i></b> subsidies i.e. \u201cexternalities\u201d", 26.5, ORANGE) +
  annotate("segment", x = c(570, 1076.5), xend = c(by[["Air pollution"]]$x0 + 2, X1 - 2), y = 148, yend = 148, colour = ARROW, linewidth = lw(1.5),
           arrow = arrow(length = unit(7, "pt"), angle = 20, type = "closed")) +
  # bars
  geom_rect(data = segs, aes(xmin = x0, xmax = x1, ymin = y0, ymax = y1, fill = I(fill)), colour = BAR_EDGE, linewidth = lw(1.2)) +
  inside +
  # labels below the top bar
  up_arrow(prod$cx - 3, 348.5, 362) + up_arrow(vat$cx, 348.5, 362) +
  lines_at(prod$label, 130, 381, 20.5, 20.5, TEXT, "bold") + lines_at(prod$description, 136, 423, 18.5, 18, TEXT) +
  lines_at(vat$label, 352.5, 380, 20, 20.5, TEXT, "bold") +
  # bottom panel
  txt(43.5, 492.5, "Reducing these subsidies would need different approaches...", 18.5, TEXT, fontface = "bold", hjust = 0) +
  policy +
  # footer
  rich(25, 672.5, "<b>Note:</b> Consumption subsidies approximately doubled in 2022 relative to previous years as a result of the Russian invasion of Ukraine (which caused a large increase in fossil fuel prices).", 13, NOTE, hjust = 0) +
  rich(25, 691.5, "<b>Source:</b> Black et al. (2023). IMF Fossil Fuel Subsidies Data: 2023 Update. The breakdown of explicit subsidies is based on data from the International Energy Agency and UN Environment Programme.", 13, NOTE, hjust = 0) +
  txt(25, 710, "OurWorldinData.org \u2014 Research and data to make progress against the world\u2019s largest problems.", 13, NOTE, hjust = 0) +
  txt(1266.5, 710, "Licensed under CC-BY by the author Hannah Ritchie.", 13, NOTE, hjust = 1) +
  scale_y_reverse() +
  coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE, clip = "on") +
  theme_void() +
  theme(plot.background = element_rect(fill = BG, colour = NA), plot.margin = margin(0, 0, 0, 0))

# title uses the serif face
p$layers[[2]]$aes_params$family <- SERIF

out <- "plots/fossil-fuel-subsidies-2022_ggplot.svg"
svglite(out, width = W / 72, height = H / 72, bg = BG); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)