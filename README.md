# Our World in Data Charts

A study of how charts from [Our World in Data](https://ourworldindata.org) are made. Each chart is rebuilt from its data as closely as possible to the original: layout, colours, fonts and wording. Most are rebuilt twice:

- **R / ggplot2**: a static SVG, written to [`plots/`](plots)
- **D3**: an interactive HTML page with hover tooltips and an SVG download, in [`d3/`](d3)

A few charts from other sources are included as extra practice (see [Beyond Our World in Data](#beyond-our-world-in-data)).

## Charts

### Health

| Chart | R / ggplot2 | D3 |
|---|---|---|
| Age of onset of mental disorders | [script](R/Age_onset.R) · [SVG](plots/age-of-onset-mental-health_ggplot.svg) | — |
| Diarrheal deaths by pathogen | [script](R/Pathogens.R) · [SVG](plots/diarrheal-deaths-by-pathogen_ggplot.svg) | [page](d3/pathogens_d3.html) |
| Influenza pandemics death toll | [script](R/Flu_Pandemics.R) · [SVG](plots/influenza-pandemics-death-toll_ggplot.svg) | — |
| Smallpox elimination by country (map) | [script](R/SmallPox.R) · [SVG](plots/smallpox-elimination-by-country_ggplot.svg) | [page](d3/smallpox_d3.html) |
| Death rate from road injuries | [script](R/Deaths_by_Road.R) · [SVG](plots/death-rate-from-road-injuries_ggplot.svg) | [page](d3/road_d3.html) |
| Suicide rates, men vs women | [script](R/Suicide.R) · [SVG](plots/suicide-rates-men-vs-women_ggplot.svg) | [page](d3/suicide_d3.html) |
| Highest female life expectancy | [script](R/female_life_expectancy.R) · [SVG](plots/highest-female-life-expectancy_ggplot.svg) | [page](d3/lifeexp_d3.html) |

### Population and society

| Chart | R / ggplot2 | D3 |
|---|---|---|
| Births by mother's age: UK | [script](R/UK_Births.R) · [SVG](plots/uk-births-by-mothers-age_ggplot.svg) | [page](d3/births_uk_d3.html) |
| Births by mother's age: US | [script](R/Births_by_Mothers_Age.R) · [SVG](plots/us-births-by-mothers-age_ggplot.svg) | [page](d3/births_us_d3.html) |
| Births by mother's age: India | [script](R/Births_by_Mothers_Age.R) · [SVG](plots/india-births-by-mothers-age_ggplot.svg) | [page](d3/births_india_d3.html) |
| Population change in Europe, 2022–2023 (map) | [script](R/Population_change_Europe.R) · [PNG](plots/europe_population_change_r.png) | [page](d3/europe_population_change_d3.html) |
| Who Americans spend time with | [script](R/Who_American_Spend_Time_With.R) · [SVG](plots/who-americans-spend-time-with_ggplot.svg) | [page](d3/Who_Americans_Spend_Time_With_d3.html) |

### Poverty, income and wellbeing

| Chart | R / ggplot2 | D3 |
|---|---|---|
| Extreme poverty by region, 1990–2040 | [script](R/Poverty_by_Region.R) · [SVG](plots/extreme-poverty-by-region-1990-2040_ggplot.svg) | [page](d3/Poverty_by_Region_d3.html) |
| Income gap: US vs other countries | [script](R/gdp_per_capita_2023.R) · [SVG](plots/income-gap-us-vs-other-countries_ggplot.svg) | [page](d3/income_gap_d3.html) |
| Life satisfaction vs GDP per capita | [script](R/LIfe_Satisfaction.R) · [SVG](plots/life-satisfaction-vs-gdp_ggplot.svg) | [page](d3/life_satisfaction_vs_gdp_d3.html) |
| Dissatisfaction with standard of living vs GDP per capita | [script](R/Dissatifaction_gdp.R) · [SVG](plots/dissatisfaction-vs-gdp-per-capita_ggplot.svg) | — |

### Food and farming

| Chart | R / ggplot2 | D3 |
|---|---|---|
| Sources of protein per capita, 2024 | [script](R/Protein_per_Capita.R) · [SVG](plots/per-capita-sources-of-protein-2024_ggplot.svg) | [page](d3/protein_d3.html) |
| Meat and fish per capita, 2024 | [script](R/Meat_Per_Capita.R) · [SVG](plots/per-capita-meat-and-fish-2024_ggplot.svg) | [page](d3/meat_d3.html) |
| Land animals killed for food (icons) | [script](R/Land_Animals.R) · [SVG](plots/land-animals-killed-for-food_ggplot.svg) | — |
| Factory farms in the US (icons) | [script](R/Factory_Farms.R) · [SVG](plots/factory-farms-us_ggplot.svg) | — |
| Environmental impacts: organic vs conventional | [script](R/Organic.R) · [SVG](plots/organic-vs-conventional-impacts_ggplot.svg) | — |

### Environment

| Chart | R / ggplot2 | D3 |
|---|---|---|
| Antarctic ozone hole area | [script](R/Ozone.R) · [SVG](plots/antarctic-ozone-hole-area_ggplot.svg) | [page](d3/ozone_d3.html) |

### Beyond Our World in Data

Charts from other sources, rebuilt in the same way.

| Chart | Original | R / ggplot2 | D3 |
|---|---|---|---|
| U.S. household types, 1976–2021 (ranked stacked area) | FlowingData-style chart, CPS / IPUMS data | [script](R/Household_Types_Ranked_Area.R) · [SVG](plots/household-types-ranked-area_ggplot.svg) | — |
| People counted outside their province of birth, 1901 (polar area) | Italian census plate, 1901 | [script](R/Census_1901.R) · [SVG](plots/abitanti-censiti-fuori-provincia-1901_ggplot.svg) | [page](d3/census1901_d3.html) |
| Erasmus+ youth meetings abroad (polar area) | Same style as the 1901 census plate, TidyTuesday data | [script](R/Erasmus_Mobility.R) · [SVG](plots/erasmus-youth-meetings-abroad_ggplot.svg) | — |
| Revenue by salesperson (box plots) | Tableau chart | [script](R/Sales_by_Customer.R) · [SVG](plots/revenue-by-salesperson_ggplot.svg) | [page](d3/revenue_by_salesperson_d3.html) |
| Negotiated charges by hospital (box plots) | Styled like Our World in Data | [script](R/Negotiated_Charges.R) · [SVG](plots/negotiated-charges-by-hospital_ggplot.svg) | — |

## Running the scripts

Run R scripts from the project root, for example `Rscript R/Ozone.R`. `renv` and [`R/packages.R`](R/packages.R) install the packages they need. The D3 pages are self-contained: open them in a browser.
