# Project context

Notes for picking this project up again: what is here, the conventions the charts follow, and decisions made along the way.

## What this project is

Rebuilds of Our World in Data (OWID) charts (plus a few from other sources), each made twice:

- **R / ggplot2**: a static SVG written with `svglite` into `plots/`.
- **D3**: a self-contained interactive HTML page in `d3/`, with a "Download SVG" button that exports the chart without the hover layer.

Both versions copy the OWID export's geometry (page size, margins, font sizes in pixels), colours and wording as closely as possible.

## File map

`README.md` shows every chart as an image gallery grouped by topic: HTML `<table>`s, two `<td width="50%">` cells per row, each with the image from `plots/` (linked to the full file), a title, and links to the R script and D3 page. Add new charts there too.

| Chart | R script | R output | D3 page |
|---|---|---|---|
| Antarctic ozone hole area | `R/Ozone.R` | `plots/antarctic-ozone-hole-area_ggplot.svg` | `d3/ozone_d3.html` |
| Extreme poverty by region, 1990–2040 | `R/Poverty_by_Region.R` | `plots/extreme-poverty-by-region-1990-2040_ggplot.svg` | `d3/Poverty_by_Region_d3.html` |
| Who Americans spend time with | `R/Who_American_Spend_Time_With.R` | `plots/who-americans-spend-time-with_ggplot.svg` | `d3/Who_Americans_Spend_Time_With_d3.html` |
| Protein sources per capita, 2024 | `R/Protein_per_Capita.R` | `plots/per-capita-sources-of-protein-2024_ggplot.svg` | `d3/protein_d3.html` |
| Births by mother's age: UK | `R/UK_Births.R` | `plots/uk-births-by-mothers-age_ggplot.svg` | `d3/births_uk_d3.html` |
| Births by mother's age: US | `R/Births_by_Mothers_Age.R` | `plots/us-births-by-mothers-age_ggplot.svg` | `d3/births_us_d3.html` |
| Births by mother's age: India | `R/Births_by_Mothers_Age.R` | `plots/india-births-by-mothers-age_ggplot.svg` | `d3/births_india_d3.html` |
| Births by mother's age: US, ranked (household-types design) | `R/US_Births_Ranked_Area.R` | `plots/us-births-ranked-area_ggplot.svg` (+ `.png`) | — |
| World population pyramid, 1950–2100 | `R/World_Population_Pyramid.R` | `plots/world-population-pyramid-1950-2100_ggplot.svg` | — |
| Population pyramids: Europe + Russia, Germany, UK, France, Italy | `R/Europe_Population_Pyramid.R` (data: `R/Europe_Population_data.R`) | `plots/<location>-population-pyramid-1950-2100_ggplot.svg` | — |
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
| Negotiated charges, horizontal & ranked by median (no mean ± SD diamond; fixed 40 px boxes, canvas grows with rows; distribution curve of all rates on top with only the middle 85% shaded (`dens_share`), `distribution = FALSE` to drop) | `R/Negotiated_Charges_chart.R`: engine `plot_charge_boxes()` + `plot_negotiated_charges(df, file, …)` | `plots/negotiated-charges-ranked_ggplot.svg` (from data/negotiated_charges.csv) | — |
| Negotiated charges by city / by payer category (same engine; need a `city` or `payer_category` column, which data/negotiated_charges.csv lacks) | `R/Negotiated_Charges_by_City.R`, `R/Negotiated_Charges_by_Payer.R` (`Rscript <file> in.csv out.svg`) | — | — |
| Erasmus+ youth meetings abroad (polar area, 1901 census plate style) | `R/Erasmus_Mobility.R` (data: `R/Erasmus_data.R`) | `plots/erasmus-youth-meetings-abroad_ggplot.svg` | — |
| Dissatisfaction with standard of living vs GDP | `R/Dissatifaction_gdp.R` | `plots/dissatisfaction-vs-gdp-per-capita_ggplot.svg` | — |
| Population change in Europe, 2022–2023 (map) | `R/Population_change_Europe.R` | `plots/europe_population_change_r.png` | `d3/europe_population_change_d3.html` |
| People counted outside their province of birth, 1901 (polar area; Italian census plate, not OWID) | `R/Census_1901.R` | `plots/abitanti-censiti-fuori-provincia-1901_ggplot.svg` | `d3/census1901_d3.html` |
| U.S. household types, 1976–2021 (ranked stacked area; FlowingData rebuild, not OWID) | `R/Household_Types_Ranked_Area.R` (data: `R/Household_Types_data.R`) | `plots/household-types-ranked-area_ggplot.svg` | — |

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
| `data/household_types_digitized.csv` | Shares digitized from the published chart (±0.5 pp); what `Household_Types_Ranked_Area.R` currently reads. |
| `data/household_types_ipums.csv` | Built by `R/Household_Types_data.R` from an IPUMS-CPS ASEC extract (1976–2021, `ASECWTH`), submitted via `ipumsr` (needs `IPUMS_API_KEY`). Raw extract cached in git-ignored `data/ipums-cps/` (IPUMS terms forbid redistribution). Household types come from RELATE groups (head / spouse / child / other relative / non-relative), first match wins: one-person, composite, extended, married ± children, single parent by sex. Children of any age by default (`CHILD_MAX_AGE`). The script checks RELATE/SEX/GQ codes against the extract's labels and prints a comparison with the digitized values. Not yet run against real data. |
| `data/world_population_by_age_sex_1950_2100.csv` | UN WPP 2024 (wpp2024 package), world, single-year ages 0–100 by sex, 1950–2100 (estimates to 2023, medium variant after). |
| `data/europe_population_by_age_sex_1950_2100.csv` | Built by `R/Europe_Population_data.R`: same columns plus `location`, for Europe (UN region 908) and the 5 most populous European countries in 2023. The full wpp2024 package is ~1 GB unpacked, so the script downloads only `popAge1dt.rda`, `popprojAge1dt.rda` (year stored as text) and `UNlocations.txt` (~50 MB) into git-ignored `data/wpp2024/`. The same files reproduce the world CSV exactly. |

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

## Household types chart

- Rebuild of a FlowingData-style ranked stacked area ("bump area") chart of U.S. household types, 1976–2021. Source: Current Population Survey (ASEC) via IPUMS-CPS.
- `Household_Types_Ranked_Area.R` stacks the seven types by rank each year (most common on top, 5 px gaps). Band edges ease between years with a smoothstep, so rank swaps become S-shaped crossings. A small sine wobble imitates the original's hand-cut paper edges.
- Input columns are `year, household_type, share_pct` plus an optional `rank`, which is computed from `share_pct` when missing. The type keys (`married_children`, `married_no_children`, `one_person`, `extended`, `single_mother`, `composite`, `single_father`) must match `TYPES`, `NAMES` and `FILL`.
- The end labels use the published chart's rounded figures (`LABEL_START`, `LABEL_END`), not the data. The corner reads "VALUES DIGITIZED FROM THE PUBLISHED CHART".
- **IPUMS replacement data.** Getting the real numbers takes microdata, because the Census historical tables (HH-1, FM-1) have no "extended" category. `R/Household_Types_data.R`:
  - Sorts each person by relationship to the householder (`RELATE` code blocks): 0101 head, 02xx spouse, 03xx child, 04xx–10xx other relative, 11xx–12xx non-relative, 9xxx unknown.
  - Checks those blocks against the extract's own value labels and stops if any code doesn't fit. The IPUMS website loads its code tables with JavaScript, so the numeric codes couldn't be checked online.
  - Gives each household the first type that fits: one-person, composite, extended, married ± children, then single mother or father by the householder's sex. Households with a member of unknown relationship are dropped.
  - Counts own children of any age by default. Under-18s only would put married couples with children well below the published 37% for 1976. That reasoning comes from rough Census totals; the original's rules aren't published.
  - Was tested on synthetic households only (all 12 templates classified as expected), not on a real extract.
- The 2014 ASEC is one IPUMS sample (`cps2014_03s`) holding two subsamples (`HFLAG`), each weighted to the full population. Pooling them leaves shares unaffected. For 2020–21, IPUMS offers only its latest weights.

- **US births, ranked version.** `R/US_Births_Ranked_Area.R` is a copy of the household script fed with the US births data: the same six age groups as `Births_by_Mothers_Age.R`, with shares and ranks computed from the CSV and end labels from the data (`LABEL_START`/`LABEL_END` = `NULL`). The ranks change 7 times between 1950 and 2023, with no back-and-forth swaps. Annual data gives only 7.5 px per year, so a one-year crossing was a vertical cliff. The script smooths the band edges with two passes of a 3-year moving average, which makes each crossing about 4 years wide. A 5-year window was tried and rejected: it left large white holes where bands cross. The notes (baby boom, 1983 swap, teen peak, early thirties) were placed by eye; check them again if the data changes.

## Population pyramid charts

- `World_Population_Pyramid.R` overlays a silhouette for each milestone year (1950 … 2100), painted from 2100 down to 1950. It also draws a thin outline for every year and places the year labels on the curves by hand (`at`).
- `Europe_Population_Pyramid.R` turns the same drawing code into `pyramid_chart(location, out)`, leaving the world script untouched. It adapts to each population:
  - **x scale:** a round step (1, 2, 2.5 or 5 × 10^k), chosen so 5–8 steps cover the largest single-age group. Labels read "N Million" when the step is at least a million, otherwise they're comma-separated counts.
  - **Year labels on the curves:** placed automatically at the age with the most room to the neighbouring curves, kept 55 px from labels already placed.
  - **"Men" / "Women":** centred in the widest gap between the year labels along the base.
  - **Fills:** semi-transparent (`FILL_ALPHA` = 0.3). The world's pyramids are nested, so opaque fills painted by year show every year. Europe's cross (2100 is narrower than 1950 at young ages), so an opaque shape on top hides the rest. Two other approaches were tried and rejected: painting by size, and layering age by age (narrowest year in the centre at each age), which broke the centre into horizontal stripes.
- Names: `SHORT` maps "Russian Federation" to "Russia" (titles and file names), and `ARTICLE` adds "the" for the United Kingdom.
- Each pyramid SVG is about 3.8 MB (151 yearly outlines). The README embeds only the World and Europe charts and links the country charts.
- The disk was nearly full during this work. A failed `pak::pak("PPgp/wpp2024")` install left ~830 MB of partial downloads in the R temp folder and pak's cache, which were removed. Avoid installing the full package.

## Negotiated charges charts

- `R/Negotiated_Charges.R` is the original vertical chart: one box per hospital, in hospital-ID order, with a mean ± 1 SD diamond. It is self-contained and left as committed.
- `R/Negotiated_Charges_chart.R` holds the horizontal, ranked design as functions:
  - `plot_charge_boxes(df, file, group, axis_title, title, subtitle, …)` is the shared drawing code. Any column can be the rows; rows are ordered by median, lowest at the top.
  - `plot_negotiated_charges(df, file, …)` draws one row per hospital, with IDs on the axis and a legend of names in chart order. Output: `plots/negotiated-charges-ranked_ggplot.svg`.
- `R/Negotiated_Charges_by_City.R` (`plot_charges_by_city`, column `city_col = "city"`) and `R/Negotiated_Charges_by_Payer.R` (`plot_charges_by_payer`, column `payer_col = "payer_category"`) source the chart file. Each row is labelled with its name plus a grey note of hospital and rate counts, and there's no legend. Both also run from the shell: `Rscript <file> in.csv out.svg`. `data/negotiated_charges.csv` has neither column, so they have only been tested on a scratch copy with made-up values, and there are no charts in `plots/` or the README yet.
- Layout rules (all in `plot_charge_boxes`):
  - **Rows:** boxes are a fixed 40 px in 62 px rows, so the canvas grows taller with each row (1200 px wide, at least 900 px tall).
  - **Margins:** the left margin widens to fit the row labels. Without a legend, the plot runs to x = 1140.
  - **Colours:** colours follow the group, not its rank (OWID palette, interpolated past 12 groups).
  - **Value labels:** labels for the median, Q1 and Q3 sit under each box, and whisker-end labels sit beside the caps. Labels that would overlap or run off the plot are dropped.
- Distribution band (`distribution = TRUE`):
  - **The curve:** a kernel density of all rates (R's default bandwidth) sits above the box plots on the same x scale.
  - **Shading:** only the middle `dens_share` of rates (default 0.85, i.e. the 7.5th–92.5th percentile) is shaded. A label at the top right of the band gives that range, and the footer's "middle 85%" is rewritten to match.
  - **Median:** a dashed median line with a "Median $X" label.
  - **Height:** the band adds about 110 px. With `distribution = FALSE` the chart matches the earlier layout, except for the footer note.
- Fonts: svglite substitutes its own fallbacks for Lato and Playfair Display, which aren't installed. Bold text came out as "Noto Sans Syriac", which browsers lack, so it showed as a serif. The engine passes `system_fonts = list(Lato = "Helvetica", "Playfair Display" = "Georgia")` and rewrites those names to the OWID font stacks. `R/Negotiated_Charges.R` still has the old problem.
- In ggplot2 4, `annotate("label")` ignores `label.size = 0`; use `border.colour = NA`. The `geom_label` value labels still use `label.size` and print a deprecation warning.

## Checking changes

SVGs can be rasterised quickly with `qlmanage -t -s 1200 -o <dir> file.svg` (ImageMagick fails on the fonts). JS syntax: `node --check` on the extracted script.

Headless Chrome is enough to check rendering and hover states without a browser session:

1. Copy the page and inject a script that dispatches a `mousemove` on `svg > rect.hover` at a chosen year and band (using the page's own `x`, `y`, `series`).
2. Run `"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu --window-size=900,700 --virtual-time-budget=4000 --screenshot=out.png file://…/test.html`.

Headless Chrome can't load the web fonts inside the R SVGs, so they render with a fallback serif font. That's expected; the files are fine.

## Open questions / possible next steps

- **Organic chart is unresolved.** `R/Organic.R` currently reads the Hashemi CSV, filters to the axis range (−100 to 200 %, 8 values dropped with a message) and colours organic-better purple, conventional-better magenta. The ecotoxicity row overflows the layout. The committed SVG in `plots/` is the old (digitized-data) version. Ask the user whether to revert `Organic.R` to `data/organic_vs_conventional.csv` before changing anything.
- **Household types: switch to IPUMS data.** Run `R/Household_Types_data.R` once an `IPUMS_API_KEY` is set (see the script header), and review the printed comparison with the digitized shares. Then point `Household_Types_Ranked_Area.R` at `data/household_types_ipums.csv`, set `LABEL_START`/`LABEL_END` to `NULL`, and replace the "VALUES DIGITIZED…" corner text. Not done yet.
- **Sales_by_Customer replacement data.** If wanting a TidyTuesday source, the closest fit is Diwali Sales Data (2023-11-14, `data/2023/2023-11-14/diwali_sales_data.csv`): 11,251 purchases, `Amount` in INR (188–23,952, 12 NA). Group by `Occupation` (15) or `State` (16). Would need dot sampling/transparency and new `ys()` range, ticks, `ORDER`/`COLOURS`, legend. Offered to the user, not done.

## Known loose ends

- `renv` reports "The project is out-of-sync"; run `renv::status()` / `renv::snapshot()` when convenient. `ipumsr` 0.10.0 was installed with `pak` and added to `R/packages.R`, but isn't in `renv.lock` yet.
- Data folders are nested under the poverty dataset (see above).
- Uncommitted: the household, US births, Europe/world pyramid and negotiated-charges (`Negotiated_Charges_chart.R`, `_by_City.R`, `_by_Payer.R`, ranked SVG) work, plus edits to `R/packages.R`, `.gitignore`, `README.md` and this file. Check `git status` for the current list.
