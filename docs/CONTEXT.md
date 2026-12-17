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
| Births by mother's age: UK | `R/UK_Births.R` | `plots/uk-births-by-mothers-age_ggplot.svg` | `d3/births_uk_d3.html` |
| Births by mother's age: US | `R/Births_by_Mothers_Age.R` | `plots/us-births-by-mothers-age_ggplot.svg` | `d3/births_us_d3.html` |
| Births by mother's age: India | `R/Births_by_Mothers_Age.R` | `plots/india-births-by-mothers-age_ggplot.svg` | `d3/births_india_d3.html` |
| Age of onset of mental disorders | `R/Age_onset.R` | `plots/age-of-onset-mental-health_ggplot.svg` | — |
| Death rate from road injuries | `R/Deaths_by_Road.R` | `plots/death-rate-from-road-injuries_ggplot.svg` | `d3/road_d3.html` |
| Factory farms, US (icons) | `R/Factory_Farms.R` | `plots/factory-farms-us_ggplot.svg` | — |
| Highest female life expectancy | `R/female_life_expectancy.R` | `plots/highest-female-life-expectancy_ggplot.svg` | `d3/lifeexp_d3.html` |
| Influenza pandemics death toll | `R/Flu_Pandemics.R` | `plots/influenza-pandemics-death-toll_ggplot.svg` | — |
| Income gap US vs other countries | `R/gdp_per_capita_2023.R` | `plots/income-gap-us-vs-other-countries_ggplot.svg` | `d3/income_gap_d3.html` |
| Land animals killed for food (icons) | `R/Land_Animals.R` | `plots/land-animals-killed-for-food_ggplot.svg` | — |
| Life satisfaction vs GDP | `R/LIfe_Satisfaction.R` | `plots/life-satisfaction-vs-gdp_ggplot.svg` | `d3/life_satisfaction_vs_gdp_d3.html` |
| Meat and fish per capita, 2024 | `R/Meat_Per_Capita.R` | `plots/per-capita-meat-and-fish-2024_ggplot.svg` | `d3/meat_d3.html` |
| Organic vs conventional impacts | `R/Organic.R` (data: `R/Organic_data.R`) | `plots/organic-vs-conventional-impacts_ggplot.svg` | — |
| Diarrheal deaths by pathogen | `R/Pathogens.R` (data inline) | `plots/diarrheal-deaths-by-pathogen_ggplot.svg` | `d3/pathogens_d3.html` |
| Smallpox elimination by country (map) | `R/SmallPox.R` | `plots/smallpox-elimination-by-country_ggplot.svg` | `d3/smallpox_d3.html` |
| Suicide rates, men vs women | `R/Suicide.R` | `plots/suicide-rates-men-vs-women_ggplot.svg` | `d3/suicide_d3.html` |
| Revenue by salesperson (box plots; Tableau rebuild, not OWID) | `R/Sales_by_Customer.R` | `plots/revenue-by-salesperson_ggplot.svg` | `d3/revenue_by_salesperson_d3.html` |
| Negotiated charges by hospital (box plots, OWID-styled) | `R/Negotiated_Charges.R` | `plots/negotiated-charges-by-hospital_ggplot.svg` | — |
| Erasmus+ youth meetings abroad (polar area, 1901 census plate style) | `R/Erasmus_Mobility.R` (data: `R/Erasmus_data.R`) | `plots/erasmus-youth-meetings-abroad_ggplot.svg` | — |

R scripts draw on a pixel canvas (`scale_y_reverse()` + `coord_fixed()` over `0..W × 0..H`), write with `svglite(width = W/72, height = H/72)`, then rewrite the `pt` page size to px. When refactoring a script (e.g. moving inline data to a CSV), verify the SVG is byte-identical with `cmp` against the previous output.

- `R/packages.R` installs missing packages with `pak`; `.Rprofile` activates `renv` and sources it.
- Run scripts from the project root, e.g. `Rscript R/Births_by_Mothers_Age.R`. Paths in the scripts are relative to the root.

## Data

OWID CSV downloads, each with a `.metadata.json` and `readme.md`. Older ones sit (oddly) under `data/projections-extreme-poverty-wb/`:

- `projections-extreme-poverty-wb.csv`: the poverty data itself
- `time-spent-alone-by-age-and-gender/`, `antarctic-ozone-hole-area/`, `per-capita-sources-of-protein/`, `births-by-age-of-mother/`, `global-health/`

Newer downloads sit directly in `data/` (`land-animals-killed-for-meat-production/`, `per-capita-meat-type/`). Moving the old ones up would be tidier, but every R script path would need updating.

Per-chart data files and their provenance:

| File | Source / notes |
|---|---|
| `data/land-animals-killed-for-meat-production/` | OWID grapher download (FAOSTAT). `Land_Animals.R` filters `World`, `YEAR <- 2024`, sums `land_animals_killed__animal_*` / 1e9. Icon groups: duck = ducks + geese, sheep = sheep + goats, cow = cattle + turkeys + other. `EGG_CHICKENS <- 14` (billions) is still hard-coded. |
| `data/influenza-pandemics-death-toll.csv` | Built by hand from the published estimates (pandemic, years, study, low/high deaths, cause_of_death, mortality %). Layout (group colours, row y) stays in `Flu_Pandemics.R`; a `stopifnot` checks every CSV row has a layout slot. |
| `data/organic-vs-conventional-hashemi-2024.csv` | Built by `R/Organic_data.R` from `data/hashemi-2024/Supplementary Data 1.xlsx` (Hashemi et al. 2024, Zenodo). Paired, per-mass functional units; `pct_difference = (organic − conventional) / conventional × 100`. Gives 353 rows (GHG 144, eutrophication 65, acidification 59, land use 50, ecotoxicity 35) vs OWID's 113/52/49/44/13, so it does **not** reproduce OWID's selection. |
| `data/organic_vs_conventional.csv` | The original values digitized from the OWID chart (still present). |
| `data/suicide_rates_by_sex.csv` | Digitized from the OWID chart (±0.1 per 100k). An attempt to recompute from the raw WHO Mortality Database was rejected by the user as wrong and fully reverted — don't redo it without a clear spec. |
| `data/sales_revenue.csv` | order_id, salesperson, revenue (326 rows, 11 reps). Names match the Contextures office-supplies Excel sample, not any TidyTuesday dataset. |
| `data/negotiated_charges.csv` | row, hospital_name, hospital_id, payer_plan_id, standard_charge_negotiated_dollar. |
| `data/erasmus_flows.csv`, `data/erasmus_countries.csv` | Built by `R/Erasmus_data.R`, which downloads TidyTuesday 2022-03-08 `erasmus.csv` (39 MB, not stored; youth meetings only, 2014-15 to 2019-20). Cross-border only (domestic = 94% of participants). Sectors = top 16 senders (65% of cross-border), hard-coded clockwise order `CLOCKWISE` (a `stopifnot` checks it matches the top 16); destinations = top 15 hosts + Other. Same shape as the census1901 CSVs, so `Erasmus_Mobility.R` is `Census_1901.R` with new inputs and text; "Other" gets the light tan instead of the dark brown. |

The D3 pages **embed their data** as a `const DATA = …` literal. They don't read the CSVs, so after changing data, regenerate the embedded JSON.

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

`lifeexp_d3.html` (line + dots) uses dot-only hover: invisible `r = 4` hit circles in a `g.hover` (no full-area overlay rect, no vertical rule). The tooltip sits 10 px beside the hovered dot (flips left near the right edge, vertically centred on the dot and clamped to the page).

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

SVGs can be rasterised quickly with `qlmanage -t -s 1200 -o <dir> file.svg` (ImageMagick fails on the fonts). JS syntax: `node --check` on the extracted script.

Headless Chrome is enough to check rendering and hover states without a browser session:

1. Copy the page and inject a script that dispatches a `mousemove` on `svg > rect.hover` at a chosen year and band (using the page's own `x`, `y`, `series`).
2. Run `"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu --window-size=900,700 --virtual-time-budget=4000 --screenshot=out.png file://…/test.html`.

Headless Chrome can't load the web fonts inside the R SVGs, so they render with a fallback serif font. That's expected; the files are fine.

## Open questions / possible next steps

- **Organic chart is unresolved.** `R/Organic.R` currently reads the Hashemi CSV, filters to the axis range (−100 to 200 %, 8 values dropped with a message) and colours organic-better purple, conventional-better magenta. The ecotoxicity row overflows the layout. The committed SVG in `plots/` is the old (digitized-data) version. Ask the user whether to revert `Organic.R` to `data/organic_vs_conventional.csv` before changing anything.
- **Sales_by_Customer replacement data.** If wanting a TidyTuesday source, the closest fit is Diwali Sales Data (2023-11-14, `data/2023/2023-11-14/diwali_sales_data.csv`): 11,251 purchases, `Amount` in INR (188–23,952, 12 NA). Group by `Occupation` (15) or `State` (16). Would need dot sampling/transparency and new `ys()` range, ticks, `ORDER`/`COLOURS`, legend. Offered to the user, not done.

## Known loose ends

- `renv` reports "The project is out-of-sync"; run `renv::status()` / `renv::snapshot()` when convenient.
- Data folders are nested under the poverty dataset (see above).
- The README is only a title.
- Recent work (Sales_by_Customer edits, Negotiated_Charges, revenue D3 page, several new SVGs) is uncommitted.
- `.DS_Store` is untracked; consider adding it to `.gitignore`.
