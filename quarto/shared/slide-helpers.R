# Helpers for the slides: plots inlined as SVG, and plots that build up with the
# highlighted lines of code. Trimmed from code/slide-helpers.R in
# github.com/SateeshPatlolla/Geo-Spatial-Analytics-Quarto.

`%||%` <- function(x, y) if (is.null(x)) y else x

# ---- Inline SVG -------------------------------------------------------------------------
# Plots are inlined as SVG so that their text is in the slides' Inter web font.
# Ids are prefixed, as every plot on the page shares one id space.
svg_inline <- function(file, id, alt = "") {
  svg <- paste(readLines(file, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  svg <- sub("^\\s*<\\?xml[^>]*>\\s*", "", svg)
  svg <- gsub("id=(['\"])", paste0("id=\\1", id, "-"), svg)
  svg <- gsub("url\\(#", paste0("url(#", id, "-"), svg)
  svg <- gsub("href=(['\"])#", paste0("href=\\1#", id, "-"), svg)
  svg <- gsub("font-family: ?[^;'\"]+", "font-family: Inter, sans-serif", svg)
  sub("<svg ", sprintf('<svg role="img" aria-label="%s" ',
                       htmltools::htmlEscape(alt, attribute = TRUE)), svg, fixed = TRUE)
}

svg_count <- 0
next_id <- function() {
  svg_count <<- svg_count + 1
  paste0("plot", svg_count)
}

# Every plot from a chunk is inlined, with its fig-alt as the label.
knitr::opts_chunk$set(dev = "svglite", dev.args = list(bg = "transparent", fix_text_size = FALSE))
knitr::knit_hooks$set(plot = function(x, options) {
  paste0("\n::: {.cell-output-display}\n```{=html}\n<div class=\"plot-svg\">",
         svg_inline(x, next_id(), options$fig.alt %||% ""), "</div>\n```\n:::\n")
})

# A plot as inline SVG, or as a PNG for plots with too many shapes for SVG.
# NULL if the plot cannot be drawn.
render_plot <- function(p, alt, raster = FALSE,
                        width = knitr::opts_current$get("fig.width"),
                        height = knitr::opts_current$get("fig.height")) {
  file <- tempfile(fileext = if (raster) ".png" else ".svg")
  if (raster) {
    grDevices::png(file, width = width, height = height, units = "in", res = 200, bg = "transparent")
  } else {
    svglite::svglite(file, width = width, height = height, bg = "transparent", fix_text_size = FALSE)
  }
  ok <- tryCatch({
    suppressWarnings(suppressMessages(print(p)))
    TRUE
  }, error = function(e) FALSE, finally = grDevices::dev.off())
  if (!ok) return(NULL)
  if (raster) {
    sprintf('<img src="data:image/png;base64,%s" alt="%s">', xfun::base64_encode(file),
            htmltools::htmlEscape(alt, attribute = TRUE))
  } else {
    svg_inline(file, next_id(), alt)
  }
}

is_plot <- function(x) inherits(x, c("ggplot", "gg", "patchwork"))

as_html <- function(x) paste0("\n```{=html}\n", paste(x, collapse = "\n"), "\n```\n")

step_html <- function(step, html) {
  sprintf('<div class="plot-step" data-step="%d"><div class="plot-svg">%s</div></div>', step, html)
}

# ---- Plots that build with the code ---------------------------------------------------
# The steps of a code-line-numbers sequence such as "1-5|7|7-9|", as line numbers.
code_steps <- function(spec) {
  lapply(strsplit(spec, "|", fixed = TRUE)[[1]], function(step) {
    if (!nzchar(trimws(step))) return(integer(0))
    unlist(lapply(strsplit(step, ",", fixed = TRUE)[[1]], function(range) {
      ends <- as.integer(strsplit(trimws(range), "-", fixed = TRUE)[[1]])
      seq(ends[1], ends[length(ends)])
    }))
  })
}

# The plot from the code of chunk `label` up to the last highlighted line of each
# step, for the steps from line `from` on. A step that ends inside an expression
# drops its trailing `+`. `add` is added to every plot, at slide size, and `last`
# is applied to the plot of the last step.
plot_steps <- function(label, from = 1, add = NULL, raster = FALSE, last = NULL) {
  code <- knitr::knit_code$get(label)
  spec <- attr(code, "chunk_opts")[["code-line-numbers"]]
  code <- as.character(code)
  exprs <- parse(text = code, keep.source = TRUE)
  starts <- vapply(attr(exprs, "srcref"), function(s) s[[1]], 0L)
  ends <- vapply(attr(exprs, "srcref"), function(s) s[[3]], 0L)
  env <- knitr::knit_global()
  steps <- code_steps(spec)
  last_step <- max(which(lengths(steps) > 0))
  done <- 0
  value <- NULL
  out <- character()
  for (k in seq_along(steps)) {
    if (!length(steps[[k]])) next
    upto <- max(steps[[k]])
    while (done < length(exprs) && ends[done + 1] <= upto) {
      done <- done + 1
      value <- withVisible(eval(exprs[[done]], env))$value
    }
    p <- value
    if (done < length(exprs) && starts[done + 1] <= upto) {
      part <- code[starts[done + 1]:upto]
      part[length(part)] <- sub("\\s*(\\+|\\|>)\\s*(#.*)?$", "", part[length(part)])
      p <- tryCatch(eval(parse(text = part), env), error = function(e) NULL)
    }
    if (upto < from || !is_plot(p)) next
    if (!is.null(add)) p <- p + add
    final <- k == last_step
    if (final && !is.null(last)) p <- last(p)
    alt <- if (final) knitr::opts_current$get("fig.alt") %||% "" else
      "The plot so far, from the code up to the highlighted lines"
    html <- render_plot(p, alt, raster)
    if (!is.null(html)) out <- c(out, step_html(k, html))
  }
  knitr::asis_output(as_html(c('<div class="plot-stack">', out, "</div>")))
}
