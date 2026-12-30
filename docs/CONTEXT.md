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
| How climate change could affect global crop yields (dot plots, 4 crops × 2 scenarios) | `R/Crop_Yields.R` | `plots/climate-change-crop-yields_ggplot.svg` | `d3/crop_yields_d3.html` |
| Global deaths from disasters, 1900–2020 (bubble timeline) | `R/Disaster_Deaths.R` | `plots/global-deaths-from-disasters_r.svg` | `d3/disaster_deaths_d3.html` |
| Fossil fuel subsidies, 2022: where the IMF's $7 trillion comes from (stacked bars) | `R/Fossil_Fuel_Subsidies.R` | `plots/fossil-fuel-subsidies-2022_ggplot.svg` | `d3/fossil_fuel_subsidies_d3.html` |
| Carbon footprint of protein-rich foods (ridgeline) | `R/Protien_Footprint.R` (sic) | `plots/carbon-footprint-protein-foods_r.svg` | `d3/protein_footprint_d3.html` |
| Who emits the most CO₂? 2017 (treemap by continent) | `R/co2_treemap.R` (continent blocks placed by hand, countries via a port of `d3.treemapSquarify`, same layout as D3) | `plots/who-emits-the-most-co2_r.svg` | `d3/co2_treemap_d3.html` |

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
| `data/crop_models.csv`, `data/crop_means.csv` | Jägermeyr et al. (2021), via the OWID chart. One row per crop model (12 per crop × scenario), values read off the published dots. `visible_in_source = False` marks dots hidden under a mean bar or another dot; those values were inferred so the group mean holds. `crop_means.csv` holds the published means plus the label text and its offset (`label_dx`, `label_dy`). |
| `data/disaster_deaths.csv` | EM-DAT (CRED / UCLouvain) via OWID, World totals 1900–2020: disaster, row, year, deaths, reported. 1,089 rows (9 types × 121 years). 278 have `reported = False`, meaning no recorded deaths; they're drawn at `R_MIN` and shown as "–" in the tooltip. |
| `data/disaster_annotations.csv` | Every label on the disasters chart, **shared by the R and D3 versions**: kind (`band` = text in the grey band, `inside` = figure inside a bubble, `note` = label beside a bubble, `tiny` = stacked labels for recent years with a drop arrow), disaster, year, text, x, y, anchor, size, colour, `arrow_from` ("x y", optional curved arrow to the bubble edge), `bend` (curvature of that arrow). |
| `data/fossil_fuel_subsidies_2022.csv` | Black et al. (2023), IMF Fossil Fuel Subsidies Data: 2023 Update, as broken down in the OWID chart. One row per component (3 explicit, 3 implicit): share_pct, label, description, policy, text_colour (`light`/`dark` for text inside the bar). Bar widths are computed from `share_pct`. The D3 tooltip turns shares into dollars with `TOTAL_TN = 7` (trillion). |
| `data/protein_footprint_curves.csv`, `data/protein_footprint_foods.csv` | Poore & Nemecek (2018), via the OWID chart. The curves were **traced from the published chart** (food, order, emissions_kgco2eq, relative_production; about 2,250 points), not recomputed from the study's farm data. `foods` holds colour, median (blank for the "Sum of all" row) and the curve's start/end. |
| `data/co2_2017.csv` | Global Carbon Project via OWID, 2017: continent, country, label (`|` = line break), co2_mt (million tonnes), share_global_pct. 186 rows; EU members grouped as `EU-28`, Turkey in Europe, international aviation & shipping as its own "continent". Shares are of the 36,153 Mt world total (`WORLD` in the script); the rows sum to 35,808 Mt (99%). |
| `data/europe_population_by_age_sex_1950_2100.csv` | Built by `R/Europe_Population_data.R`: same columns plus `location`, for Europe (UN region 908) and the 5 most populous European countries in 2023. The full wpp2024 package is ~1 GB unpacked, so the script downloads only `popAge1dt.rda`, `popprojAge1dt.rda` (year stored as text) and `UNlocations.txt` (~50 MB) into git-ignored `data/wpp2024/`. The same files reproduce the world CSV exactly. |

The D3 pages **embed their data** and don't read the CSVs. The older pages use a `const DATA = …` JSON literal, so after changing data, regenerate the embedded JSON. The four pages added on 2026-12-24 (crop yields, disasters, fossil fuel subsidies, protein footprint) instead paste the CSV text verbatim into `d3.csvParse(`…`, d3.autoType)`. Their embedded tables matched `data/*.csv` exactly when checked, so after changing one of those CSVs, paste the new text in.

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

### Pages added on 2026-12-24 (crop yields, disasters, fossil fuel subsidies, protein footprint)

These four share a newer page template:

- **Tooltip:** an HTML `div.tip` (not drawn in the SVG) with an `h4` header plus a grey `small` subtitle, then a `table`. It uses round `.sw` swatches, `.v` for right-aligned bold values, `tr.dim` for secondary rows, `tr.sep` for a rule above a row, and `.note` for a small grey footnote. It sits 16 px right of the pointer and flips left near the edge.
- **Highlight:** hovered marks stay at full opacity and everything else fades to 0.25–0.35.
- **Hover layers and export:** they don't use `class="hover"`. Disasters and protein put the hit rects and the dashed guide line in `class="ui"`, and `exportSVG()` removes `.ui`. Crop yields and fossil fuel subsidies have no extra layers: their export just strips the `opacity` (crop) or `fill-opacity` (fossil) attributes that hover leaves behind. Disasters and protein strip `opacity` too. In crop yields, a scenario unticked with the checkboxes stays hidden (`display:none`) in the download.
- **Sizing:** crop yields (1201 × 770) and fossil fuel subsidies (1283 × 728) are fixed-size SVGs. Disasters (1650 × 1595) and protein (1946 × 1900) are drawn in the original's pixel space and scaled down by `viewBox` with `width:100%` inside a 1240 / 1300 px `.wrap`. Their export sets `width`/`height` back to full size.
- **Text:** multi-line text comes from `|`-separated strings in the CSVs. Mixed-style lines (bold "Source:", italic *Science*, link-coloured "CC-BY") are built from `tspan`s.
- **Arrows:** SVG `<marker>`s in `defs`.

Per-page interaction:

- **Crop yields:** hover a dot for that crop model's value. "Hidden in the source" dots get a note saying their value was inferred. Hover a mean bar for the mean, the range and how many models show a gain. Checkboxes under the chart show or hide each scenario.
- **Disasters:** hover anywhere along a row to pick a year. A dashed guide marks it, every type's bubble for that year stays lit, and the tooltip lists all types by deaths with an "All disasters" total.
- **Fossil fuel subsidies:** hovering a component highlights it in both bars. The tooltip shows its share, ≈ dollars (share × $7 trillion), description and policy lever.
- **Protein footprint:** hover a ridge for the production at the cursor's footprint as % of that food's peak, plus its median. A guide line runs from the baseline to the curve.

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

- **US births, ranked version.** `R/US_Births_Ranked_Area.R` is a copy of the household script fed with the US births data: the same six age groups as `Births_by_Mothers_Age.R`, with shares and ranks computed from the CSV and end labels from the data (`LABEL_START`/`LABEL_END` = `NULL`). The ranks change 7 times between 1950 and 2023, with no back-and-forth swaps. Annual data gives only 7.5 px per year, so a one-year crossing was a vertical cliff. The script smooths the band edges with two passes of a 3-year moving average, which makes each crossing about 4 years wide. A 5-year window was tried and rejected: it left large white holes where bands cross. The notes (baby boom, 1983 swap, teen peak, early thirties) were placed by eye; check them again if the data changes. Since 2026-12-28 it has an OWID-style header instead of the top year axis: Playfair title and grey Lato subtitle (an OWID logo box was tried and removed at the user's request). The canvas grew by `HEADER` (54 px) to 880 × 934, and every y position below the header adds `HEADER`. Neither font is installed, so the script draws with Georgia/Helvetica and rewrites the SVG: the bold Georgia text (the title) becomes the Playfair stack, the remaining Georgia becomes Lora.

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

## Crop yields, disasters, fossil fuel subsidies and protein footprint charts

All four follow the pixel-canvas convention, and each R script uses **the same coordinates as its D3 page**, so a layout change has to be made in both. They read the CSVs in `data/` (no inline data) and differ in how they build text:

- **ggtext style** (`Crop_Yields.R`, `Fossil_Fuel_Subsidies.R`): `annotate("text")` helpers plus `annotate("richtext")` for mixed colour and weight. They call `Sys.setlocale("LC_CTYPE", "C.UTF-8")` first so the Unicode text (CO₂, Jägermeyr, curly quotes) survives. Output names end in `_ggplot.svg`.
- **Collected text table** (`Disaster_Deaths.R`, `Protien_Footprint.R`): `txt()` / `seg()` append rows to global `TX` / `SEG` lists, which are drawn at the end with one `geom_text` / `geom_path`. Mixed-style lines use `pieces()`, which measures each piece with `systemfonts::string_width()` and places them side by side. They write with `svglite(web_fonts = NULL)`. Output names end in `_r.svg`, unlike the `_ggplot.svg` used everywhere else.

Per chart:

- **Crop yields:** y is 0% at 430.25 px with 120 percentage points over 445.3 px. Dots that would overlap (closer than 3.6 px) are nudged sideways in alternating 2.4 px steps, using the same rule in R and JS. Mean bars are 77.5 × 7.4 px. Dots are drawn as 20-point polygons so their radius is exact.
- **Disasters:** bubble **area** is proportional to deaths (`R_PER_SQRT = 76 / sqrt(3.7e6)`, minimum radius 1.5 px). All fills are drawn first, then all outlines, so small years nested inside big ones stay visible. Outlines are the fill darkened by `0.7^0.9` (white for All disasters and Floods). Row positions and colours are hard-coded (`rows` in R, `ROWS` in JS). The R SVG is about 2.6 MB.
- **Fossil fuel subsidies:** segment widths are `share_pct` scaled across x = 102.1–1227.35. The top bar holds labels for the wide segments. Production subsidies and Foregone VAT are labelled below it with arrows. The bottom bar repeats the segments with policy levers. The "18%" heading is computed from the explicit shares, but "77% — $5.7 trillion" is hard-coded text. The R script makes the title serif with `p$layers[[2]]$aes_params$family <- SERIF`, which breaks if layers are reordered.
- **Protein footprint:** x is 0–30 kgCO₂eq over 390.5–1767.5 px. Each ridge is `relative_production × 100 px` above its baseline (`BASE`, 13 rows). Median dots sit at half the curve height at the median, interpolated with `approx()` in R. Median labels, row labels and annotation positions are hard-coded (`LAB`/`ML` in R, `LABEL`/`MEDIAN_LABEL` in JS). Body text uses **Lato Light** (weight 300), unlike the other charts.

## Age-of-onset chart and the reusable distribution panel

- **`R/Age_onset.R` is fully commented** (2026-12-25). Comments only: the SVG it writes is byte-identical to before. The header comment explains the 3 × 3 grid and the six steps each panel follows, and every block is labelled with its step.
- **How one panel is drawn:**
  1. **Scales:** `ax()` / `ay()` turn age and density into px. Each panel has its own column offset (`COLX`) and baseline (`ROWS$base`), but every panel shares `PX_PER_YEAR` and `PX_PER_DENSITY`, so heights can be compared.
  2. **Area:** the curve, then back along the baseline, filled at 16% opacity.
  3. **Line:** the same points drawn as a thick path on top.
  4. **Axis:** a baseline with ticks 10–50; ticks within 4 years of the median are dropped.
  5. **Median:** a triangle on the baseline, with a bold, coloured label in the tick row.
  6. **Peak:** a white-ringed dot on the curve, its height from `approx()` at `peak_age_plotted`, with a dashed drop line and "N years" above. The printed label uses the rounded `peak_age`.

  The first panel swaps its labels for two notes with Bézier arrows, which act as the legend.
- **Draw order** (later layers paint over earlier ones): boxes → areas → `L` (text, axes, triangles, drop lines, arrows) → lines → dots.
- **`notebooks/distribution_panel.R`** is the same panel as a reusable function in ordinary ggplot data units (no pixel canvas):
  - **Signature:** `distribution_panel(curve, title, colour, peak, peak_label, median, ymax, breaks, x_label, unit)`.
  - **`curve`** is a data frame with columns `x` and `y`, e.g. from `density(values)`.
  - **Defaults:** `peak` is the curve's highest point. `median` is where half the area under the curve is reached; pass `median(values)` when you have the raw data.
  - **`ymax`:** pass the same value to every panel so heights can be compared.
  - **Median label:** coloured with `ggtext::element_markdown()`, because a vectorised `element_text()` triggers a ggplot2 warning.
  - **Example:** running the file directly (`Rscript notebooks/distribution_panel.R` from the root) draws two example panels into `tempdir()` (or `$OUT`): Depression and a made-up two-hump wait-time dataset. `source()` skips the example (`sys.nframe() == 0` guard).
  - **Tests:** checked against Depression and R's built-in `faithful$waiting`, with no warnings.
- **renv and `notebooks/`:** packages come from the renv library, which the root `.Rprofile` activates. A session that starts inside `notebooks/` (e.g. knitting an Rmd) can't find `ggplot2` until `renv::load("..")` runs. Put that in the first chunk, before `source("distribution_panel.R")`.
- `notebooks/Age_Onset.Rmd` was created by the user and is still empty. I offered to set it up with the renv chunk and an example panel; the user hasn't answered yet.
- **Footer typo:** the chart reads "how concentrated the age of onset **it**". It was left unfixed because fixing it changes the SVG.

## Quarto decks (`quarto/`)

Revealjs decks (1920 × 1080) that rebuild a chart one layer at a time: the plot builds step by step beside its highlighted code. They sample the techniques in the user's [Geo-Spatial-Analytics-Quarto](https://github.com/SateeshPatlolla/Geo-Spatial-Analytics-Quarto) repo (see its `docs/how-this-deck-was-built.md`). Started 2026-12-26.

- **`quarto/shared/`**, used by every deck:
  - `slide-helpers.R`: the reference repo's `plot_steps()` and inline-SVG hook, trimmed.
  - `after-body.html`: only the plot-stack step sync. No explanation boxes, plot links or language toggle.
  - `styles.css`: the reference palette (ink `#203c34`, cream, gold) with Inter/Fira Code from Google Fonts. It uses plain `revealjs`, not the ANU theme extension.
- **Each deck folder** (`quarto/<chart>/`) has `index.qmd` and an `.Rprofile`. The `.Rprofile` points `RENV_PROJECT` at the root and sources `renv/activate.R`. The setup chunk sources `../shared/slide-helpers.R`, then sets `root.dir` to the project root, so data paths read `data/...` as in `R/`.
- **Render:** `cd quarto/<chart> && quarto render index.qmd`.
- **Slide pattern:**
  1. Title.
  2. The OWID target: the SVG from `plots/`.
  3. Data, using `output-location: column-fragment`.
  4. A build slide.
  5. Annotations.
  6. A comparison with the `R/` script.
- **Build slides:** a labelled `eval: false` chunk with `code-line-numbers` steps, plus `plot_steps("<label>")`. A hidden chunk then re-evaluates `knitr::knit_code$get("<label>")` to get the plot object for the next slide.
- **Screenshots of a single step:** `fragment-in-url: true` is on, so `#/build-map/0/3` opens a given step in headless Chrome. Long code lines scroll the panel sideways. Keep them under about 60 characters.
- **Last step must reach the last line:** if a `code-line-numbers` step ends inside an unfinished expression that doesn't parse (e.g. stops before the closing `))` line), `render_plot()` drops that step **silently** and the slide keeps showing the previous plot. Count the chunk's lines.

| Deck | Chart | Notes |
|---|---|---|
| `quarto/smallpox/` | Smallpox elimination map | `geom_sf()` + `coord_sf(crs = "ESRI:54030")` |
| `quarto/ozone/` | Antarctic ozone hole area | Points + centred 5-year average (`rowwise()`, 1995 missing) + `annotate()` callouts |
| `quarto/protein-footprint/` | Carbon footprint of protein-rich foods | Ridgeline from `geom_ribbon()`: each food gets a `row` (beef top, 0.6 gap above "Sum of all foods"), curves stretched 1.5×, medians via `approx()`, `geom_label()` median labels on cream boxes. No ggridges. |
| `quarto/disaster-deaths/` | Global deaths from disasters | Bubble timeline: `geom_point(shape = 21)` with type as discrete `y` (`reorder(disaster, -row)`), `scale_size_area(max_size = 26)` so area ∝ deaths and 0 deaths = no bubble. Labels only 1931 and 1959: 1928's bubble is too close to 1931's. |
| `quarto/female-life-expectancy/` | Highest female life expectancy | Scatter coloured by record holder (named OWID colour vector). Extra data slide: runs of record holders with `consecutive_id()` (Japan 1984–2012, 29 years). |
| `quarto/suicide-rates/` | Suicide rates, men vs women | Scatter with `geom_abline()` as the line of equal rates; tan dots plus a red `named` layer for the 6 labelled countries, labels carry the male/female ratio. Median ratio is 3.7 (two countries with 0 female rate excluded, ratio Inf). Serve from the project root when screenshotting: the target image path is `../../plots/`. |
| `quarto/time-with/` | Who Americans spend time with | Small multiples: `pivot_longer()` the six company columns into `panel`/`hours`, then `geom_line()` + `facet_wrap(~panel, ncol = 3)`. Peaks slide via `group_by(panel, gender) |> slice_max()`. Story labels only the higher peak per panel (women's and men's peaks collide in family, friends, partner). |
| `quarto/europe-population-change/` | Population change in Europe, 2022–2023 (map) | `ne_countries(scale = 50)` joined on `name` (only Macedonia → North Macedonia needs recoding at 1:50m), `st_crop()` to lon −65…100, lat 20…90 (the LCC window's extent; cut the HTML from 17 MB to 7 MB). The projection lives in one `zoom <- coord_sf(...)` object, re-added after `geom_sf_text()`. |
| `quarto/india-births/` | Births in India by mother's age | 100% stacked area: `case_when()` groups the 9 age columns into OWID's 6 groups, shares per year, `geom_area(position = position_stack(reverse = TRUE))` so Under 20 sits at the bottom (legend reversed to match). Story replaces the legend with in-band labels (the R script's India label years) and twenties/thirties totals in the margins (`clip = "off"`, y labels dropped so 1950's totals don't collide). No braces. |
| `quarto/earthquakes/` | Deadliest earthquakes (map) | rnaturalearth 1:110m countries (`hit` = country in the CSV; all 8 names match), `data/plate_boundaries.geojson` lines, epicentres via `st_as_sf()`, bubbles with `scale_size_area()`, Robinson centred on 0° (not the script's 10.28°E; no seam cutting needed, plate lines don't streak). Size legend at the bottom (on the right it was cut off). Story: three `geom_sf_label()` callouts nudged in metres. Measured: the three Chinese quakes are 1,200–1,650 km from the nearest PB2002 boundary, Antakya 21 km, Tokyo 34 km. |
| `quarto/us-births-ranked/` | U.S. births by mother's age, ranked area (FlowingData style) | Same 6 groups; `rank()` per year, stacked from the top by rank with `cumsum(lag(share + gap))`, edges smoothed with two passes of a 3-year mean (as in the script; no smoothstep easing or wobble), one `geom_ribbon()` per group on a white panel (25–29's `#F6F0D7` vanishes on the cream slide). Leaders: 20–24 to 1982, 25–29 1983–2017, 30–34 from 2018; ranks change in 6 years. `breaks = names(fills)` for age-ordered legend. |
| `quarto/co2-treemap/` | Who emits the most CO₂? (treemap, 2017) | Uses **treemapify** (added to `R/packages.R` 2026-12-29): `geom_treemap()` with `subgroup = continent`, `geom_treemap_subgroup_border()`, `geom_treemap_text()`. treemapify places the continents itself, so the layout differs from the script's hand-placed blocks + ported squarify. Each layer squarifies its own data, so the share labels blank `pct` below 1.5% rather than filtering rows (filtering would move tiles). Continent names: centred, `grow = TRUE`, black at alpha 0.25 (corner placement collided with country labels in the small blocks). Long labels clip slightly (e.g. "International aviation") because treemapify measures text in the default font and the slides swap in Inter. treemapify is not yet in `renv.lock` (needs `renv::snapshot()`). |

Ozone deck: early steps use the default `theme_grey()`, set with `theme_set()`, until the `theme_minimal()` step. `plot_steps(add = no_bg)` makes the plot background transparent without showing that on the slide.

**Smallpox borders:** come from `rnaturalearth::ne_countries(scale = 110)`, not `data/world_countries_110m.geojson`. In that GeoJSON, Fiji and Russia have rings spanning −180…180, which become horizontal streaks once projected with `coord_sf`. `st_break_antimeridian()` failed or left streaks. NE names match the CSV except North Macedonia (recoded to "Macedonia").

**ggplot2 4.0.5 gotcha:** a `geom_sf()` added after `coord_sf()` brings back a default coord, which drops the projection. `geom_sf_label()` does not. The smallpox labels slide sets `coord_sf()` again after its `geom_sf()`.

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

- **Charts not yet documented here or in the README:**
  - **Water availability and crop yields:** dot-and-whisker chart from Rezaei et al. 2023. Files: `R/Water_Yield.R`, `d3/water_yield_d3.html`, `data/water_yield.csv`, `plots/water-availability-crop-yields_r.svg`. Committed in `ff12fb2`.
  - **Deadliest earthquakes:** world map with ggplot2 + sf. Files: `R/Earthquakes.R`, `d3/earthquakes_d3.html`, `data/earthquakes.csv`, `earthquake_callouts.csv`, `plate_labels.csv`, three `.geojson` files, `plots/deadliest-earthquakes_r.svg`. Untracked as of 2026-12-26.
  - Neither has been reviewed in a session yet. Add them to the file map, the data table and the README.
- **`plots/Pandemics-Timeline-Death-Tolls-OWID.png`** (5861 × 8000, 4.3 MB, committed in `ff12fb2`) is OWID's "A timeline of pandemics" chart. No R script or D3 page uses it, so it looks like a reference image for a future rebuild. It's not in the README. Ask the user what it's for.
- **Small things to check in the 2026-12-24 charts:**
  - `R/Protien_Footprint.R` is misspelled. Renaming it means updating the README link.
  - Disasters and protein write `_r.svg` instead of `_ggplot.svg`.
  - The fossil fuel CSV's Foregone VAT lever reads "Redact VAT exemptions". It may be copied from the original, or it may be a typo for "Remove".

## Known loose ends

- `renv` reports "The project is out-of-sync"; run `renv::status()` / `renv::snapshot()` when convenient. `ipumsr` 0.10.0 was installed with `pak` and added to `R/packages.R`, but isn't in `renv.lock` yet.
- Data folders are nested under the poverty dataset (see above).
- `README.html` and `README_files/` were at one point untracked files of unknown origin (likely an RStudio README preview). They're not in the current tree; if they reappear, consider adding them to `.gitignore`.

## History

Dated record of the work in this repo, newest first. Commits are the user's own.

- **Uncommitted as of 2026-12-26 · Age-of-onset comments, reusable distribution panel**
  - **Comments:** commented `R/Age_onset.R` throughout. No code changed, and the SVG is byte-identical.
  - **Reusable function:** added `notebooks/distribution_panel.R`, one age-of-onset-style panel for any x / density data.
  - **Not started:** the earthquake chart files are untracked too, but were made outside this session.
- **Committed 2026-12-24 · Four new OWID charts** (`ff12fb2`)
  - **Charts:** crop yields under climate change, global deaths from disasters, fossil fuel subsidies 2022, and the carbon footprint of protein-rich foods. Each has an R script, an SVG, a D3 page and CSVs in `data/`.
  - **README:** added all four. Protein footprint and crop yields are under Food and farming; fossil fuel subsidies and disasters are under Environment.
  - **This file:** documented all four.
  - **Also in the commit:** the water-yield chart (undocumented, see open questions) and the Pandemics reference PNG.

- **Committed 2026-12-22 and 12-23 · Negotiated charges, reusable charts** (`bfc9b98`, `8905789`)
  - **Ranked chart:** turned the hospital box-plot chart into functions in `R/Negotiated_Charges_chart.R`. It's horizontal and ranked by median, has no mean ± SD diamond, and keeps fixed 40 px boxes, so the canvas grows with each hospital.
  - **City and payer charts:** added `R/Negotiated_Charges_by_City.R` and `R/Negotiated_Charges_by_Payer.R` on the shared drawing code (`plot_charge_boxes`). They're still waiting on data with `city` / `payer_category` columns.
  - **Distribution band:** added a curve of all rates on top, with only the middle 85% shaded (`dens_share`).
  - **Fonts:** fixed the svglite font fallback, which had turned bold labels into a serif.
  - `R/Negotiated_Charges.R` (the vertical original) is unchanged.
- **Committed 2026-12-22 · Population pyramids, US births, household data** (`c0eca35`)
  - **Pyramids:** `R/Europe_Population_data.R` and `R/Europe_Population_Pyramid.R` draw pyramids for Europe and its five most populous countries from UN WPP 2024 files (not the full `wpp2024` package; see the disk-space note above).
  - **US births:** `R/US_Births_Ranked_Area.R` applies the household chart's ranked-area design to US births by mother's age.
  - **Household data:** `R/Household_Types_data.R` builds the IPUMS-CPS extract and household classification. It hasn't been run yet; it needs `IPUMS_API_KEY`.
  - **Unresolved:** "include the data for 2021, 2022 and 2023" (it's unclear which chart that meant).
- **Committed 2026-12-19 · README** (`bb69eeb`, `73ece4c`). This file was started on 2026-12-05.
  - Wrote the README gallery, grouped by category, with charts embedded.

