# Revenue by Salesperson — box plots with every sale as a dot, mean (dashed) and mean ± 1 SD diamond.
# ggplot2 rebuild of the Tableau view, written to SVG.
#
# Input: sales_revenue.csv — the dataframe, one row per sale: order_id, salesperson, revenue.
# All box-plot statistics are computed from it here:
#   quartiles with R's default quantile() (type 7, linear interpolation; identical to d3.quantile in the D3 version),
#   whiskers at the most extreme sales within 1.5 × IQR of the box, everything beyond drawn as an outlier dot.
#
# Drawn on a 1136 × 956 px canvas (y down) with the same coordinates as the D3 version, so both match.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(tidyr); library(ggplot2); library(svglite) })

# ---------------------------------------------------------------------------------------------------------------
# 1. The dataframe
# ---------------------------------------------------------------------------------------------------------------
df <- read.csv("data/sales_revenue.csv")
ORDER <- c("Andrews", "Jardine", "Jones", "Sorvino", "Parent", "Morgan", "Kivell", "Smith", "Gill", "Howard", "Thompson")
COLOURS <- setNames(c("#4680b9", "#d23a38", "#50ad41", "#de9148", "#9e73c1", "#cdcc4b", "#57ccd6", "#8b8b8b", "#b8d2eb", "#faafaa", "#afe5a0"), ORDER)
df <- df |> mutate(salesperson = factor(salesperson, levels = ORDER))

# ---------------------------------------------------------------------------------------------------------------
# 2. Box-plot statistics per salesperson
# ---------------------------------------------------------------------------------------------------------------
stats <- df |>
  group_by(salesperson) |>
  summarise(n = n(),
            q1 = quantile(revenue, 0.25), median = median(revenue), q3 = quantile(revenue, 0.75),
            iqr = q3 - q1,
            lo = min(revenue[revenue >= q1 - 1.5 * iqr]), hi = max(revenue[revenue <= q3 + 1.5 * iqr]),
            mean = mean(revenue), sd = sd(revenue),
            n_outliers = sum(revenue < q1 - 1.5 * iqr | revenue > q3 + 1.5 * iqr), .groups = "drop")
print(stats, width = Inf)

# ---------------------------------------------------------------------------------------------------------------
# 3. Chart on a pixel canvas (layout measured from the original)
# ---------------------------------------------------------------------------------------------------------------
W <- 1136; H <- 956; LEFT <- 74; RIGHT <- 857; TOP <- 27; BOTTOM <- 898
px <- function(s) s / ggplot2::.pt; lw <- function(w) w / 0.75 / ggplot2::.pt
step <- (RIGHT - LEFT) / (length(ORDER) + 0.04)                         # band layout = d3.scaleBand, paddingOuter 0.02
xc <- setNames(LEFT + 0.02 * step + step * (seq_along(ORDER) - 0.5), ORDER)
ys <- function(v) BOTTOM - (v + 148) / (3212 + 148) * (BOTTOM - TOP)
BW <- 46; half <- BW / 2
jitter <- function(id) ((id * 2654435761) %% 4294967296 / 4294967296 - 0.5) * BW * 0.8   # same formula as the D3 version
lab <- function(v) as.character(round(v, 2))

st <- stats |> mutate(cx = xc[as.character(salesperson)], col = COLOURS[as.character(salesperson)])
pts <- df |> mutate(x = xc[as.character(salesperson)] + jitter(order_id), y = ys(revenue), col = COLOURS[as.character(salesperson)])
diamonds <- st |> rowwise() |>
  reframe(salesperson, col, x = cx + c(0, half, 0, -half), y = ys(c(mean + sd, mean, mean - sd, mean)))
labels <- st |>
  transmute(salesperson, cx, hi, q3, median, q1, lo) |>
  pivot_longer(c(hi, q3, median, q1, lo), names_to = "stat", values_to = "v") |>
  mutate(y = ys(v) + c(hi = -5, q3 = 13, median = 14, q1 = -4, lo = 15)[stat],
         text = lab(v), size = ifelse(stat %in% c("q3", "median", "q1") & nchar(text) > 5, 9, 12))
legend <- data.frame(name = ORDER, y = 396 + (seq_along(ORDER) - 1) * 18.4, col = COLOURS)

p <- ggplot() +
  # frame
  annotate("segment", x = c(0, 0, LEFT + 0.5, RIGHT + 0.5), xend = c(W, RIGHT, LEFT + 0.5, RIGHT + 0.5),
           y = c(TOP + 0.5, BOTTOM + 0.5, TOP, TOP), yend = c(TOP + 0.5, BOTTOM + 0.5, H, BOTTOM), colour = "#e3e3e3", linewidth = lw(1)) +
  # whiskers + caps
  geom_segment(data = st, aes(x = cx, xend = cx, y = ys(hi), yend = ys(q3), colour = I(col)), linewidth = lw(2)) +
  geom_segment(data = st, aes(x = cx, xend = cx, y = ys(q1), yend = ys(lo), colour = I(col)), linewidth = lw(2)) +
  geom_segment(data = st, aes(x = cx - 7, xend = cx + 7, y = ys(hi), yend = ys(hi), colour = I(col)), linewidth = lw(2)) +
  geom_segment(data = st, aes(x = cx - 7, xend = cx + 7, y = ys(lo), yend = ys(lo), colour = I(col)), linewidth = lw(2)) +
  # IQR box + median
  geom_rect(data = st, aes(xmin = cx - half, xmax = cx + half, ymin = ys(q3), ymax = ys(q1), fill = I(col), colour = I(col)),
            alpha = 0.6, linewidth = lw(1.6)) +
  geom_segment(data = st, aes(x = cx - half, xend = cx + half, y = ys(median), yend = ys(median), colour = I(col)), linewidth = lw(1.6)) +
  # mean (dashed) + mean ± SD diamond
  geom_segment(data = st, aes(x = cx - half, xend = cx + half, y = ys(mean), yend = ys(mean), colour = I(col)), linewidth = lw(1.5), linetype = "32") +
  geom_polygon(data = diamonds, aes(x, y, group = salesperson, colour = I(col)), fill = NA, linewidth = lw(1.5), linetype = "32") +
  # value labels
  geom_text(data = labels, aes(cx, y, label = text, size = I(px(size))), vjust = 0, family = "Arial", colour = "#444444") +
  # one dot per sale (size 2.96 -> radius 3.2 px, as in the D3 version)
  geom_point(data = pts, aes(x, y, colour = I(col)), size = 2.96, shape = 16, alpha = 0.9, stroke = 0) +
  # axes text
  annotate("text", x = 556, y = 17, label = "Revenue by Salesperson", size = px(15), fontface = "bold", family = "Arial", colour = "#666666", vjust = 0) +
  annotate("text", x = 66, y = ys(seq(500, 3000, 500)), label = format(seq(500, 3000, 500), big.mark = ","), hjust = 1, vjust = 0.5,
           size = px(12), family = "Arial", colour = "#666666") +
  annotate("text", x = 17, y = (TOP + BOTTOM) / 2, label = "Revenue", angle = 90, size = px(14.5), fontface = "bold", family = "Arial", colour = "#666666") +
  annotate("text", x = xc, y = 916, label = ORDER, vjust = 0, size = px(12), family = "Arial", colour = "#555555") +
  annotate("text", x = (LEFT + RIGHT) / 2, y = 945, label = "Salesperson", vjust = 0, size = px(14.5), fontface = "bold", family = "Arial", colour = "#666666") +
  # legend
  geom_rect(data = legend, aes(xmin = 1025, xmax = 1037, ymin = y, ymax = y + 12, fill = I(col), colour = I(col)), alpha = 0.6, linewidth = lw(1.2)) +
  geom_text(data = legend, aes(1050, y + 6, label = name), hjust = 0, vjust = 0.5, size = px(10), family = "Arial", colour = "#555555") +
  scale_y_reverse() +
  coord_fixed(xlim = c(0, W), ylim = c(0, H), expand = FALSE, clip = "on") +
  theme_void() +
  theme(plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(0, 0, 0, 0))

out <- "plots/revenue-by-salesperson_ggplot.svg"
svglite(out, width = W / 72, height = H / 72); print(p); invisible(dev.off())
svg <- readLines(out, warn = FALSE)
writeLines(sub("width='[0-9.]+pt' height='[0-9.]+pt'", sprintf("width='%d' height='%d'", W, H), svg), out)