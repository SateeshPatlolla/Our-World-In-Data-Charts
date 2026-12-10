# Project context

Notes for picking this project up again: what is here, the conventions the charts follow, and decisions made along the way.

## What this project is

Rebuilds of Our World in Data (OWID) charts, each made twice:

- **R / ggplot2**: a static SVG written with `svglite` into `plots/`.
- **D3**: a self-contained interactive HTML page in `d3/`, with a "Download SVG" button that exports the chart without the hover layer.

Both versions copy the OWID export's geometry (page size, margins, font sizes in pixels), colours and wording as closely as possible.

## File map

| Chart | R script | R output | D3 page |
|---|---|---|---|
| Antarctic ozone hole area | `R/Ozone.R` | `plots/antarctic-ozone-hole-area_ggplot.svg` | `d3/ozone_d3.html` |
| Extreme poverty by region, 1990–2040 | `R/Poverty_by_Region.R` | `plots/extreme-poverty-by-region-1990-2040_ggplot.svg` | `d3/Poverty_by_Region_d3.html` |
| Who Americans spend time with | `R/Who_American_Spend_Time_With.R` | `plots/who-americans-spend-time-with_ggplot.svg` | `d3/Who_Americans_Spend_Time_With_d3.html` |
| Protein sources per capita, 2024 | `R/Protein_per_Capita.R` | `plots/per-capita-sources-of-protein-2024_ggplot.svg` | `d3/protein_d3.html` |
| Births by mother's age: UK | `R/UK_Births.R` | `plots/uk-births-by-mothers-age_ggplot.svg` | `d3/births_d3.html` |
| Births by mother's age: US | `R/Births_by_Mothers_Age.R` | `plots/us-births-by-mothers-age_ggplot.svg` | `d3/births_us_d3.html` |
| Births by mother's age: India | `R/Births_by_Mothers_Age.R` | `plots/india-births-by-mothers-age_ggplot.svg` | `d3/births_india_d3.html` |

- `R/packages.R` installs missing packages with `pak`; `.Rprofile` activates `renv` and sources it.
- Run scripts from the project root, e.g. `Rscript R/Births_by_Mothers_Age.R`. Paths in the scripts are relative to the root.

## Data

OWID CSV downloads, each with a `.metadata.json` and `readme.md`. They all sit (oddly) under `data/projections-extreme-poverty-wb/`:

- `projections-extreme-poverty-wb.csv`: the poverty data itself
- `time-spent-alone-by-age-and-gender/`, `antarctic-ozone-hole-area/`, `per-capita-sources-of-protein/`, `births-by-age-of-mother/`

Moving them up to `data/` would be tidier, but every R script path would need updating.

The D3 pages **embed their data** as a `const DATA = {...}` literal. They don't read the CSVs, so after changing data, regenerate the embedded JSON.

## D3 conventions

- Fixed-size SVG matching the OWID export (e.g. 850 × 600, 616 × 612), white background, Lato for text and Playfair Display for titles (Google Fonts).
- Layers that exist only for interaction get `class="hover"`; `window.exportSVG()` removes them before download.
- Margins live in a `M = { left, right, top, bottom }` object; scales `x` and `y`.

### Tooltip and highlight pattern (OWID style)

Used in `Poverty_by_Region_d3.html` and all three `births_*_d3.html` pages:

- **Header:** grey band (`#f2f2f2`) with the year in bold and the measure underneath ("in people", "share of all births, by mother's age").
- **Rows:** one per series in stack order, top band first; swatch, name, right-aligned value.
- **Total row:** indented, no swatch (poverty: World total; births: all births).
- **Footer:** italic rounding note ("Values are rounded to 3 significant figures").
- **Highlight:** the band under the pointer is found with `y.invert(my)` against `series[k][i][0..1]`. Its tooltip row goes bold, its area is drawn at full opacity, and other areas, labels, dots and swatches fade. `highlight(-1)` resets on mouse leave.
- **Placement:** follows the pointer, flips left near the right edge, is clamped to x ≥ 0, and stays vertically within the plot area.
- **Number format:** `+v.toPrecision(3)` then `d3.format(".3r")` with a "million"/"billion" suffix, matching OWID's 3 significant figures.

`Who_Americans_Spend_Time_With_d3.html` (small multiples) uses a lighter variant: header "37 (Age)" / "in hours per day", rows sorted by value with the highest first, values like `3.61 h`. The cursor and dots appear only in the hovered panel.

## Births-by-mother's-age charts

- Age columns are grouped into Under 20 (10–19), 20–24, 25–29, 30–34, 35–39, and 40 and older (40–54). Each year is shown as shares of all births.
- Braces at the first and last year mark the share of births to women in their twenties and in their thirties.
- `R/Births_by_Mothers_Age.R` turns the UK script into a function, `births_chart(country, title, label_years, out)`. `UK_Births.R` itself is unchanged.
- `label_years` sets where each inline band label sits (Under 20, 20–24, 25–29, 30–34, 35–39). Choose years where the band is at least about 20 px tall (share × 376 px).
- The US and India D3 pages were generated from `births_d3.html` by swapping the data, titles, subtitle, aria-label, label years and download filename. Rebuilding the UK data from the CSV reproduced the UK page's embedded data exactly, which checks the grouping.

Headlines come from the data (share of births, 1950 → 2023):

| | Under 20 | Twenties | Thirties | Headline |
|---|---|---|---|---|
| UK | 4% → 2% | 59% → 38% | 32% → 55% | fewer in their twenties, more in their thirties |
| US | 12% → 4% | 61% → 45% | 25% → 47% | fewer in their twenties, more in their thirties |
| India | 18% → 4% | 51% → 70% | 26% → 25% | fewer as teenagers, more in their twenties |

## Checking changes

Headless Chrome is enough to check rendering and hover states without a browser session:

1. Copy the page and inject a script that dispatches a `mousemove` on `svg > rect.hover` at a chosen year and band (using the page's own `x`, `y`, `series`).
2. Run `"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu --window-size=900,700 --virtual-time-budget=4000 --screenshot=out.png file://…/test.html`.

Headless Chrome can't load the web fonts inside the R SVGs, so they render with a fallback serif font. That's expected; the files are fine.

## Known loose ends

- `renv` reports "The project is out-of-sync"; run `renv::status()` / `renv::snapshot()` when convenient.
- Data folders are nested under the poverty dataset (see above).
- The README is only a title.
- Nothing has been committed to git yet.
