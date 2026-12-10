# Births by mother's age: the UK_Births.R chart rebuilt for other countries (United States, India)
# ggplot2 rebuild in the style of the Our World in Data chart, written to SVG with svglite.
# Input: births-by-age-of-mother.csv (OWID download; UN World Population Prospects 2024, estimates 1950–2023)
# Page is 616 × 612 (svglite: 72 user units per inch), so sizes below are in the original's pixels.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(tidyr); library(ggplot2); library(svglite) })

groups <- c("Under 20" = "#79bda3", "20–24" = "#5389c9", "25–29" = "#33547c",
            "30–34" = "#df6372", "35–39" = "#a05961", "40 and older" = "#c9a67b")
ink    <- c("Under 20" = "#2d2e2d", "20–24" = "white", "25–29" = "white",
            "30–34" = "white", "35–39" = "white", "40 and older" = "#9a6b2f")
edge   <- sapply(groups, \(h) { v <- col2rgb(h) * 0.53; rgb(v[1], v[2], v[3], maxColorValue = 255) })   # thin darker band borders
age_to_group <- c("10–14 years" = "Under 20", "15–19 years" = "Under 20", "20–24 years" = "20–24",
                  "25–29 years" = "25–29", "30–34 years" = "30–34", "35–39 years" = "35–39",
                  "40–44 years" = "40 and older", "45–49 years" = "40 and older", "50–54 years" = "40 and older")

births <- read.csv("data/projections-extreme-poverty-wb/births-by-age-of-mother/births-by-age-of-mother.csv", check.names = FALSE)

# country: Entity name in the data; title: two lines; label_years: year at which each inline band label sits
births_chart <- function(country, title, label_years, out) {
  d <- births |>
    filter(Entity == country) |>
    pivot_longer(-c(Entity, Code, Year), names_to = "age", values_to = "births") |>
    mutate(group = factor(age_to_group[age], levels = names(groups))) |>
    group_by(year = Year, group) |>
    summarise(births = sum(births, na.rm = TRUE), .groups = "drop_last") |>
    mutate(share = births / sum(births)) |>
    arrange(year, group) |>
    mutate(ymin = cumsum(share) - share, ymax = cumsum(share)) |>          # stacked bottom (Under 20) to top
    ungroup()

  y0 <- min(d$year); y1 <- max(d$year)
  GREY <- "#5b5b5b"; MUTED <- "#767676"; BRACE <- "#a8a8a8"
  px <- 1 / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt
  xu <- (y1 - y0) / (514 - 77)                     # one pixel in x data units (plot is 437 px wide)

  # band middle at a given year, for inline labels
  band_mid <- function(g, yr) with(filter(d, group == g, year == yr), (ymin + ymax) / 2)
  labs_in <- tibble(group = c("Under 20", "20–24", "25–29", "30–34", "35–39"),
                    year  = label_years,
                    text  = c("Under 20", "20–24", "25–29", "30–34", "35–39 years")) |>
    rowwise() |> mutate(y = band_mid(group, year), size = ifelse(group == "Under 20", 15, 16)) |> ungroup()

  # span of a set of bands at one year, and the combined share
  span <- function(yr, gs) { s <- filter(d, year == yr, group %in% gs); c(lo = min(s$ymin), hi = max(s$ymax), share = sum(s$share)) }

  # curly brace as a path: x0 = where it touches the plot, side = -1 (left of plot) or +1 (right of plot)
  brace <- function(x0, lo, hi, side, id) {
    w <- 7 * xu * side; r <- 0.016; m <- (lo + hi) / 2
    q <- function(p0, c, p1, n = 8) { t <- seq(0, 1, length.out = n)
      data.frame(x = (1 - t)^2 * p0[1] + 2 * (1 - t) * t * c[1] + t^2 * p1[1],
                 y = (1 - t)^2 * p0[2] + 2 * (1 - t) * t * c[2] + t^2 * p1[2]) }
    rbind(q(c(x0, hi), c(x0 + w, hi), c(x0 + w, hi - r)),
          q(c(x0 + w, m + r), c(x0 + w, m), c(x0 + 2 * w, m)),
          q(c(x0 + 2 * w, m), c(x0 + w, m), c(x0 + w, m - r)),
          q(c(x0 + w, lo + r), c(x0 + w, lo), c(x0, lo))) |> mutate(id = id)
  }
  twen <- c("20–24", "25–29"); thir <- c("30–34", "35–39")
  L30 <- span(y0, thir); L20 <- span(y0, twen); R30 <- span(y1, thir); R20 <- span(y1, twen)
  braces <- rbind(brace(y0 - 4 * xu, L30["lo"], L30["hi"], -1, "l30"), brace(y0 - 4 * xu, L20["lo"], L20["hi"], -1, "l20"),
                  brace(y1 + 4 * xu, R30["lo"], R30["hi"],  1, "r30"), brace(y1 + 4 * xu, R20["lo"], R20["hi"],  1, "r20"))
  pct <- function(v) paste0(round(v * 100), "%")
  right_lab <- tibble(y = c(mean(R30[c("lo", "hi")]), mean(R20[c("lo", "hi")])),
                      label = sprintf("<b>%s</b><br><span style='font-size:14.5pt'>in their<br><b>%s</b></span>",
                                      pct(c(R30["share"], R20["share"])), c("thirties", "twenties")))

  p <- ggplot(d) +
    geom_ribbon(aes(year, ymin = ymin, ymax = ymax, fill = group), colour = NA) +
    geom_line(data = filter(d, group != "40 and older"), aes(year, ymax, group = group, colour = I(edge[group])),
              linewidth = lw(0.6), alpha = 0.8, show.legend = FALSE) +
    geom_text(data = labs_in, aes(year, y, label = text, colour = group, size = I(size * px)),
              fontface = "bold", family = "Lato", show.legend = FALSE) +
    annotate("text", x = y1 - 8 * xu, y = 1 + 14 / 376, label = "40 and older", hjust = 1, fontface = "bold",
             size = 16 * px, colour = ink[["40 and older"]], family = "Lato") +
    geom_path(data = braces, aes(x, y, group = id), colour = BRACE, linewidth = lw(1.2)) +
    annotate("text", x = y0 - 20 * xu, y = c(mean(L30[c("lo", "hi")]), mean(L20[c("lo", "hi")])),
             label = pct(c(L30["share"], L20["share"])), hjust = 1, size = 16 * px, colour = GREY, family = "Lato") +
    ggtext::geom_richtext(data = right_lab, aes(x = y1 + 18 * xu, y = y, label = label), hjust = 0, vjust = 0.5,
                          size = 16 * px, colour = GREY, family = "Lato", fill = NA, label.colour = NA, lineheight = 1.05) +
    scale_fill_manual(values = groups, guide = "none") +
    scale_colour_manual(values = ink, guide = "none") +
    scale_x_continuous(breaks = c(1950, 1975, 2000, y1), expand = c(0, 0)) +
    scale_y_continuous(breaks = NULL, expand = c(0, 0)) +
    coord_cartesian(xlim = c(y0, y1), ylim = c(0, 1), clip = "off") +
    labs(title = paste(title, collapse = "\n"),
         subtitle = sprintf("Share of all births each year in %s, by the mother's age.\nUN estimates, %d–%d.",
                            ifelse(country == "United States", "the United States", country), y0, y1),
         x = NULL, y = NULL,
         caption = "**Data source:** UN, World Population Prospects (2024)",
         tag = "OurWorldinData.org | CC BY") +
    theme_void(base_family = "Lato") +
    theme(
      plot.title = element_text(family = "Playfair Display", face = "bold", size = 26.5, colour = "#2d2e2d",
                                lineheight = 1.05, margin = margin(b = 9, l = -49)),   # -49: back out to x = 28 like the original
      plot.subtitle = element_text(size = 16.5, colour = GREY, lineheight = 1.15, margin = margin(b = 31, l = -49)),
      plot.title.position = "plot", plot.caption.position = "plot",
      axis.text.x = element_text(size = 16, colour = GREY, margin = margin(t = 9)),
      axis.ticks.x = element_line(colour = "#999999", linewidth = lw(1)), axis.ticks.length.x = unit(5, "pt"),
      plot.caption = ggtext::element_markdown(hjust = 0, size = 15, colour = MUTED, margin = margin(t = 26, l = -49)),
      plot.tag = element_text(size = 13, colour = MUTED, hjust = 1), plot.tag.position = c(1.169, 0.017),
      plot.background = element_rect(fill = "white", colour = NA),
      plot.margin = margin(20, 102, 16, 77)
    )

  svglite(out, width = 616 / 72, height = 612 / 72); print(p); invisible(dev.off())
  svg <- readLines(out, warn = FALSE)
  writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", "width='616' height='612'", svg), out)   # pt -> px page size
}

# inline label years (Under 20, 20–24, 25–29, 30–34, 35–39): chosen where each band is thick enough for its label
births_chart("United States",
             c("American women are having fewer children", "in their twenties, more in their thirties"),
             c(1974, 2014, 2014, 2014, 2014),
             "plots/us-births-by-mothers-age_ggplot.svg")

births_chart("India",
             c("Indian women are having fewer children", "as teenagers, more in their twenties"),
             c(1988, 2010, 2010, 2010, 1958),
             "plots/india-births-by-mothers-age_ggplot.svg")
