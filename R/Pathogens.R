# Which pathogens are responsible for diarrheal deaths in children?
# ggplot2 rebuild of the Our World in Data treemap, written to SVG with svglite.
#
# Data: estimated share of the 580,000 annual diarrheal deaths in children under five caused by each pathogen
#       (Adam Cohen et al. 2022). Annual deaths = share × 580,000, rounded to two significant figures.
# Layout: slice-and-dice following the original's hierarchy — "rows" stacks children top to bottom,
#         "cols" places them left to right, each in proportion to its share; boxes are inset by half the 7 px gap.
# Page: 622 × 880 px pixel canvas, y pointing down; positions are the original's shifted by (−15, −13).

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(ggtext); library(svglite) })

TOTAL_DEATHS <- 580000
groups <- c(Viruses = "#88303a", Bacteria = "#4b6a9d", Protists = "#bd8e5a", Other = "#6e7581")
INK <- "#2d2e2d"; GREY <- "#5b5b5b"; MUTED <- "#767676"; LIGHT <- "#ffffffd1"
W <- 622; H <- 880; OX <- -15; OY <- -13; GAP <- 7
px <- function(s) s / ggplot2::.pt

leaf <- function(name, group, share, ...) c(list(name = name, group = group, share = share), list(...))
node <- function(split, ...) list(split = split, children = list(...))
tree <- node("rows",
  node("cols",
    node("rows", leaf("Adenovirus", "Viruses", 6.3), leaf("Norovirus", "Viruses", 6.2),
                 leaf("Sapovirus", "Viruses", 3.9), leaf("Astrovirus", "Viruses", 3.0)),
    leaf("Rotavirus", "Viruses", 35.7, deaths = TRUE)),
  node("cols",
    leaf("Others & unidentified", "Other", 24.1,
         note = c("includes cholera, E. coli (enteropathogenic),", "aeromonas, other pathogens, and other", "non-infectious causes")),
    node("rows",
      node("rows",
        leaf("Shigella", "Bacteria", 10.8, deaths = TRUE),
        node("cols", leaf("Salmonella", "Bacteria", 1.0, short = c("Salm-", "onella")),
                     leaf("Campylobacter", "Bacteria", 1.7, short = c("Campylo-", "bacter")),
                     leaf("E. coli", "Bacteria", 3.9, sub = "(enterotoxigenic)"))),
      leaf("Cryptosporidium", "Protists", 3.4))))

total <- function(n) if (is.null(n$children)) n$share else sum(vapply(n$children, total, numeric(1)))
layout <- function(n, x0, y0, x1, y1) {
  if (is.null(n$children)) return(list(c(n, list(x0 = x0 + GAP / 2, y0 = y0 + GAP / 2, x1 = x1 - GAP / 2, y1 = y1 - GAP / 2))))
  T <- total(n); pos <- if (n$split == "rows") y0 else x0; out <- list()
  for (c in n$children) {
    len <- total(c) / T * (if (n$split == "rows") y1 - y0 else x1 - x0)
    out <- c(out, if (n$split == "rows") layout(c, x0, pos, x1, pos + len) else layout(c, pos, y0, pos + len, y1))
    pos <- pos + len
  }
  out
}
leaves <- layout(tree, 47 - GAP / 2 + OX, 200 - GAP / 2 + OY, 608 + GAP / 2 + OX, 852 + GAP / 2 + OY)
stopifnot(abs(sum(vapply(leaves, `[[`, numeric(1), "share")) - 100) < 1e-9)   # shares add up to 100%

boxes <- bind_rows(lapply(leaves, function(l) data.frame(name = l$name, group = l$group, x0 = l$x0, y0 = l$y0, x1 = l$x1, y1 = l$y1)))
deaths <- function(s) { v <- s / 100 * TOTAL_DEATHS; signif(v, 2) }

# labels inside each box (same rules as the D3 version)
labels <- bind_rows(lapply(leaves, function(l) {
  rows <- list(); add <- function(x, y, t, size, col) rows[[length(rows) + 1]] <<- data.frame(x = x, y = y, label = t, size = size, colour = col)
  if (!is.null(l$short)) {
    for (i in seq_along(l$short)) add(l$x0 + 3, l$y0 + 15 + (i - 1) * 12, l$short[i], 10.5, "#ffffff")
    add(l$x0 + 3, l$y0 + 39, sprintf("%.1f%%", l$share), 11, LIGHT)
  } else {
    big <- l$name != "Cryptosporidium"; x <- l$x0 + 9; y <- l$y0 + if (big) 24 else 19
    add(x, y, l$name, if (big) 18.5 else 16, "#ffffff")
    if (!is.null(l$sub))    { y <- y + 21; add(x, y, l$sub, 13, "#ffffff") }
    if (isTRUE(l$deaths))   { y <- y + 21; add(x, y, paste(format(deaths(l$share), big.mark = ","), "annual deaths"), 15, LIGHT) }
    if (!is.null(l$note))   for (i in seq_along(l$note)) { y <- y + if (i == 1) 20 else 15.5; add(x, y, l$note[i], 12.3, "#ffffff") }
    y <- y + if (!is.null(l$note)) 22 else if (big) (if (isTRUE(l$deaths) || !is.null(l$sub)) 21 else 20) else 15
    add(x, y, sprintf("%.1f%%", l$share), if (big) 15 else 12.5, LIGHT)
  }
  bind_rows(rows)
}))

# legend words placed one after another, 8 px apart (widths measured with the font itself)
leg <- c("Viruses", "Bacteria", "Protists")
leg_w <- systemfonts::string_width(leg, family = "Lato", size = 15, weight = "bold")
legend_x <- setNames(47 + OX + c(0, cumsum(leg_w + 8)[-3]), leg)

p <- ggplot() +
  geom_rect(data = boxes, aes(xmin = x0, xmax = x1, ymin = y0, ymax = y1, fill = I(groups[group]))) +
  geom_text(data = labels, aes(x, y, label = label, size = I(px(size)), colour = I(colour)),
            hjust = 0, vjust = 0, family = "Lato") +
  # header
  annotate("text", x = 47 + OX, y = c(57, 88) + OY, label = c("Which pathogens are responsible for", "diarrheal deaths in children?"),
           hjust = 0, vjust = 0, size = px(26.5), family = "Playfair Display SemiBold", colour = INK) +
  annotate("text", x = 47 + OX, y = c(119, 140.5, 162) + OY, hjust = 0, vjust = 0, size = px(16.3), family = "Lato", colour = GREY,
           label = c("Globally, it’s estimated that 580,000 children under five die from",
                     "diarrheal diseases each year. The size of each box is proportional to the",
                     "estimated share of these deaths caused by each pathogen.")) +
  annotate("text", x = legend_x, y = 190 + OY, label = names(legend_x), colour = groups[names(legend_x)],
           hjust = 0, vjust = 0, size = px(15), family = "Lato", fontface = "bold") +
  # footer
  annotate("richtext", x = 47 + OX, y = 877 + OY, hjust = 0, vjust = 0, size = px(14), family = "Lato", colour = MUTED,
           fill = NA, label.colour = NA, label.padding = unit(0, "pt"), label = "<b>Data source:</b> Adam Cohen et al. (2022)") +
  annotate("text", x = 608 + OX, y = 877 + OY, label = "CC BY", hjust = 1, vjust = 0, size = px(14), family = "Lato", colour = MUTED) +
  scale_y_reverse() +
  coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE) +
  theme_void() +
  theme(plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/diarrheal-deaths-by-pathogen_ggplot.svg"
svglite(out, width = W / 72, height = H / 72); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)   # pt -> px page size