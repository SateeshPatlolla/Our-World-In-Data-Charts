# Global death toll from influenza pandemics
# ggplot2 rebuild of the Our World in Data chart by Saloni Dattani and Max Roser, written to SVG with svglite.
#
# Each bar is one published estimate: solid up to the low estimate, hatched from the low to the high estimate,
# with a tick at each end.
# Data: data/influenza-pandemics-death-toll.csv, one row per estimate as published in each study (deaths, plus
#       the global mortality rate where the chart quotes one). Colours and positions stay in this script.
# The page is 1100 × 834 px: a blank canvas in pixel units with y pointing down.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(ggtext); library(svglite) })

W <- 1100; H <- 834
INK <- "#333333"; GREY <- "#5b5b5b"; MUTED <- "#6e6e6e"; GRID <- "#dddddd"
px <- function(s) s / ggplot2::.pt                     # text size in px -> geom_text size
lw <- function(w) w / 0.75 / ggplot2::.pt              # stroke width in px -> linewidth

# ---- data: one row per published estimate ----
flu <- read.csv("data/influenza-pandemics-death-toll.csv", fileEncoding = "UTF-8")

# ---- layout: colours and heading position per pandemic, bar position per estimate ----
groups <- tribble(
  ~group,                ~bar,      ~head,     ~y,
  "Russian flu",         "#c25f71", "#c94a68", 114,
  "Spanish flu",         "#74a8a6", "#2f857f", 188,
  "Asian flu",           "#c2805d", "#b35f30", 384,
  "Hong Kong flu",       "#8ca9c9", "#4f6b9c", 458,
  "Swine flu",           "#eba967", "#cc7a37", 532,
  "Typical flu season",  "#666666", "#555555", 700
) |> left_join(distinct(flu, group = pandemic, years = ifelse(years == "", "", paste0("(", years, ")"))), by = "group")
rows <- tribble(
  ~group,               ~study,                        ~y,
  "Russian flu",        "Spreeuwenberg et al. (2018)",  140,
  "Spanish flu",        "Johnson and Mueller (2002)",   213,
  "Spanish flu",        "Patterson and Pyle (1991)",    272,
  "Spanish flu",        "Spreeuwenberg et al. (2018)",  327,
  "Asian flu",          "Spreeuwenberg et al. (2018)",  409,
  "Hong Kong flu",      "Spreeuwenberg et al. (2018)",  484,
  "Swine flu",          "Spreeuwenberg et al. (2018)",  558,
  "Swine flu",          "Dawood et al. (2012)",         605,
  "Swine flu",          "Simonsen et al. (2013)",       651,
  "Typical flu season", "Paget et al. (2019)",          725,
  "Typical flu season", "Chaves et al. (2023)",         772
)
estimates <- flu |>
  transmute(group = pandemic, study, low = low_deaths / 1e6, high = high_deaths / 1e6,   # millions
            cause_of_death, mortality_low_pct, mortality_high_pct) |>
  left_join(rows, by = c("group", "study")) |>
  left_join(select(groups, group, bar), by = "group")
stopifnot(!anyNA(groups$years), !anyNA(estimates$y), !anyNA(estimates$bar))   # every CSV row has a place

# ---- scale: 0 at x = 246, 25 million every 210 px ----
X0 <- 246; PX_PER_M <- 210 / 25
xm <- function(m) X0 + m * PX_PER_M
BAR_H <- 16; TICK <- 13

# number formatting as in the original: "3.7 to 5.1 million", "130,000 to 1.87 million", "175,000 to 203,000"
fmt1 <- function(m, unit = TRUE) {
  if (m >= 1) paste0(format(m, trim = TRUE), if (unit) " million" else "")
  else formatC(round(m * 1e6), format = "d", big.mark = ",")      # 200000 -> "200,000", never 2e+05
}
range_label <- function(lo, hi, suffix = "") {
  lo_txt <- if (lo >= 1 && hi >= 1) format(lo, trim = TRUE) else fmt1(lo)
  paste0(if (lo == hi) fmt1(lo) else paste(lo_txt, "to", fmt1(hi)), suffix)
}
estimates <- estimates |>
  mutate(x_lo = xm(low), x_hi = xm(high),
         label = mapply(range_label, low, high,
                        ifelse(cause_of_death == "all", "", paste0(" ", cause_of_death, " deaths"))))

# ---- hatching: "/" lines clipped to the low→high rectangle ----
hatch <- function(x0, x1, y0, y1, gap = 5.5) {
  if (x1 - x0 < 0.5) return(NULL)
  cs <- seq(x0 + y0, x1 + y1, by = gap)
  do.call(rbind, lapply(cs, function(c) {
    xa <- max(x0, c - y1); xb <- min(x1, c - y0)
    if (xb <= xa) return(NULL)
    data.frame(x = xa, y = c - xa, xend = xb, yend = c - xb)
  }))
}
hatches <- bind_rows(lapply(seq_len(nrow(estimates)), function(i) {
  e <- estimates[i, ]
  h <- hatch(e$x_lo, e$x_hi, e$y - BAR_H / 2, e$y + BAR_H / 2)
  if (!is.null(h)) h$colour <- e$bar
  h
}))
ticks <- bind_rows(
  estimates |> transmute(x = x_lo, y = y),
  estimates |> filter(high != low) |> transmute(x = x_hi, y = y))

# value labels sit right of the bar, except where the original puts low/high labels above the bar
inline <- estimates |> filter(!study %in% c("Johnson and Mueller (2002)", "Patterson and Pyle (1991)"))
est_lab <- function(kind, v) sprintf("<span style='color:%s'>%s estimate:</span> %s", MUTED, kind, fmt1(v))
jm <- filter(estimates, study == "Johnson and Mueller (2002)")
pp <- filter(estimates, study == "Patterson and Pyle (1991)")
above <- tribble(
  ~x,                ~y,  ~hjust, ~label,
  xm(jm$low) + 25,   197, 0.5,    est_lab("low", jm$low),
  W - 12,            197, 1,      est_lab("high", jm$high),
  xm(pp$low) + 61,   255, 1,      est_lab("low", pp$low),
  xm(pp$low) + 71,   255, 0,      est_lab("high", pp$high))

# mortality-rate notes with curved arrows
rate_label <- function(lo, hi) {
  if (lo == hi) sprintf("<span style='color:#333'>%s%% of the world population</span>", lo)
  else sprintf("between <span style='color:#333'>%s%% and %s%%</span>", lo, hi)
}
note_pos <- tribble(
  ~group,        ~study,                        ~x,   ~y,
  "Spanish flu", "Johnson and Mueller (2002)",  890,  247,
  "Spanish flu", "Patterson and Pyle (1991)",   544,  306,
  "Spanish flu", "Spreeuwenberg et al. (2018)", 348,  364)
notes <- estimates |>
  filter(!is.na(mortality_low_pct)) |>
  transmute(group, study, label = paste0("global mortality rate:<br>",
                                         mapply(rate_label, mortality_low_pct, mortality_high_pct))) |>
  inner_join(note_pos, by = c("group", "study"))
arrows <- tribble(
  ~x,   ~y,   ~xend, ~yend,
  862,  227,  882,   247,
  517,  285,  537,   305,
  320,  340,  340,   362)

p <- ggplot() +
  # grid and axis
  annotate("segment", x = xm(c(25, 50, 75, 100)), xend = xm(c(25, 50, 75, 100)), y = 100, yend = 804,
           colour = GRID, linetype = "22", linewidth = lw(0.8)) +
  annotate("segment", x = X0, xend = X0, y = 100, yend = 804, colour = INK, linewidth = lw(0.9)) +
  # bars: solid part, hatched part, ticks
  geom_rect(data = estimates, aes(xmin = X0, xmax = x_lo, ymin = y - BAR_H / 2, ymax = y + BAR_H / 2, fill = I(bar))) +
  geom_segment(data = hatches, aes(x, y, xend = xend, yend = yend, colour = I(colour)), linewidth = lw(1.1)) +
  geom_segment(data = ticks, aes(x, y - TICK, xend = x, yend = y + TICK), colour = "#111111", linewidth = lw(0.9)) +
  # group headings and study names
  geom_richtext(data = groups, aes(x = 12, y = y, label = sprintf("<b>%s</b> %s", group, years), colour = I(head)),
                hjust = 0, vjust = 0.5, size = px(20.5), family = "Lato", fill = NA, label.colour = NA,
                label.padding = unit(0, "pt")) +
  geom_text(data = estimates, aes(x = 229, y = y, label = study), hjust = 1, vjust = 0.5, size = px(14.2),
            family = "Lato", fontface = "italic", colour = MUTED) +
  # value labels
  geom_text(data = inline, aes(x = pmax(x_hi, x_lo) + 6, y = y, label = label), hjust = 0, vjust = 0.5,
            size = px(16), family = "Lato", colour = INK) +
  geom_richtext(data = above, aes(x, y, label = label, hjust = hjust), vjust = 0.5, size = px(16), family = "Lato",
                colour = INK, fill = NA, label.colour = NA, label.padding = unit(0, "pt")) +
  # mortality-rate notes
  geom_curve(data = arrows, aes(x, y, xend = xend, yend = yend), curvature = 0.45, colour = "#666666",
             linewidth = lw(0.9), arrow = arrow(length = unit(4.5, "pt"), type = "open")) +
  geom_richtext(data = notes, aes(x, y, label = label), hjust = 0, vjust = 0.5, size = px(13.8), family = "Lato",
                colour = MUTED, fill = NA, label.colour = NA, label.padding = unit(0, "pt"), lineheight = 1.05) +
  # brace linking the two typical-season estimates to the explanation
  annotate("curve", x = 540, y = 725, xend = 570, yend = 748, curvature = -0.45, colour = "#555555", linewidth = lw(0.9)) +
  annotate("curve", x = 556, y = 772, xend = 570, yend = 748, curvature = 0.45, colour = "#555555", linewidth = lw(0.9)) +
  annotate("segment", x = 570, xend = 586, y = 748, yend = 748, colour = "#555555", linewidth = lw(0.9)) +
  annotate("richtext", x = 592, y = 748, hjust = 0, vjust = 0.5, size = px(13.8), family = "Lato", colour = MUTED,
           fill = NA, label.colour = NA, label.padding = unit(0, "pt"), lineheight = 1.05,
           label = paste("Flu can lead to severe complications with respiratory disease",
                         "and cardiovascular disease. Researchers have estimated how",
                         "many deaths they cause through each disease separately.", sep = "<br>")) +
  # header and footer
  annotate("text", x = 10, y = 42, label = "Global death toll from influenza pandemics", hjust = 0, vjust = 0,
           size = px(38.6), family = "Playfair Display SemiBold", colour = INK) +
  annotate("text", x = 13, y = 69, label = "Shown are global mortality estimates from different research publications",
           hjust = 0, vjust = 0, size = px(18.5), family = "Lato", colour = GREY) +
  annotate("text", x = 7, y = 828, hjust = 0, vjust = 0, size = px(14.5), family = "Lato", colour = MUTED,
           label = "OurWorldinData.org — Research and data to make progress against the world’s largest problems.") +
  annotate("text", x = W - 7, y = 828, hjust = 1, vjust = 0, size = px(14.5), family = "Lato", colour = MUTED,
           label = "Licensed under CC-BY by the authors Saloni Dattani and Max Roser.") +
  scale_x_continuous(limits = c(0, W), expand = c(0, 0)) +
  scale_y_reverse(limits = c(H, 0), expand = c(0, 0)) +
  coord_fixed(clip = "off") +
  theme_void() +
  theme(plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/influenza-pandemics-death-toll_ggplot.svg"
svglite(out, width = W / 72, height = H / 72); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)   # pt -> px page size