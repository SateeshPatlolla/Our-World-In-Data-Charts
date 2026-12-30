# Our World in Data Charts

A study of how charts from [Our World in Data](https://ourworldindata.org) are made. Each chart is rebuilt from its data as closely as possible to the original: layout, colours, fonts and wording. Most are rebuilt twice:

- **R / ggplot2**: a static SVG, written to [`plots/`](plots)
- **D3**: an interactive HTML page with hover tooltips and an SVG download, in [`d3/`](d3)

Some charts also have a **Quarto slide deck** that rebuilds them step by step in ggplot2 (see [Quarto slide decks](#quarto-slide-decks)).

A few charts from other sources are included as extra practice (see [Beyond Our World in Data](#beyond-our-world-in-data)).

## Charts

### Health

<table>
<tr>
<td width="50%" valign="top">
<a href="plots/age-of-onset-mental-health_ggplot.svg"><img src="plots/age-of-onset-mental-health_ggplot.svg" alt="Age of onset of mental disorders" width="100%"></a>
<br><b>Age of onset of mental disorders</b><br><a href="R/Age_onset.R">R script</a>
</td>
<td width="50%" valign="top">
<a href="plots/diarrheal-deaths-by-pathogen_ggplot.svg"><img src="plots/diarrheal-deaths-by-pathogen_ggplot.svg" alt="Diarrheal deaths by pathogen" width="100%"></a>
<br><b>Diarrheal deaths by pathogen</b><br><a href="R/Pathogens.R">R script</a> · <a href="d3/pathogens_d3.html">D3 page</a>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="plots/influenza-pandemics-death-toll_ggplot.svg"><img src="plots/influenza-pandemics-death-toll_ggplot.svg" alt="Influenza pandemics death toll" width="100%"></a>
<br><b>Influenza pandemics death toll</b><br><a href="R/Flu_Pandemics.R">R script</a>
</td>
<td width="50%" valign="top">
<a href="plots/smallpox-elimination-by-country_ggplot.svg"><img src="plots/smallpox-elimination-by-country_ggplot.svg" alt="Smallpox elimination by country" width="100%"></a>
<br><b>Smallpox elimination by country</b><br><a href="R/SmallPox.R">R script</a> · <a href="d3/smallpox_d3.html">D3 page</a> · <a href="quarto/smallpox/index.qmd">Quarto deck</a>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="plots/death-rate-from-road-injuries_ggplot.svg"><img src="plots/death-rate-from-road-injuries_ggplot.svg" alt="Death rate from road injuries" width="100%"></a>
<br><b>Death rate from road injuries</b><br><a href="R/Deaths_by_Road.R">R script</a> · <a href="d3/road_d3.html">D3 page</a>
</td>
<td width="50%" valign="top">
<a href="plots/suicide-rates-men-vs-women_ggplot.svg"><img src="plots/suicide-rates-men-vs-women_ggplot.svg" alt="Suicide rates, men vs women" width="100%"></a>
<br><b>Suicide rates, men vs women</b><br><a href="R/Suicide.R">R script</a> · <a href="d3/suicide_d3.html">D3 page</a> · <a href="quarto/suicide-rates/index.qmd">Quarto deck</a>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="plots/highest-female-life-expectancy_ggplot.svg"><img src="plots/highest-female-life-expectancy_ggplot.svg" alt="Highest female life expectancy" width="100%"></a>
<br><b>Highest female life expectancy</b><br><a href="R/female_life_expectancy.R">R script</a> · <a href="d3/lifeexp_d3.html">D3 page</a> · <a href="quarto/female-life-expectancy/index.qmd">Quarto deck</a>
</td>
<td width="50%"></td>
</tr>
</table>

### Population and society

<table>
<tr>
<td width="50%" valign="top">
<a href="plots/uk-births-by-mothers-age_ggplot.svg"><img src="plots/uk-births-by-mothers-age_ggplot.svg" alt="Births by mother's age: UK" width="100%"></a>
<br><b>Births by mother's age: UK</b><br><a href="R/UK_Births.R">R script</a> · <a href="d3/births_uk_d3.html">D3 page</a>
</td>
<td width="50%" valign="top">
<a href="plots/us-births-by-mothers-age_ggplot.svg"><img src="plots/us-births-by-mothers-age_ggplot.svg" alt="Births by mother's age: US" width="100%"></a>
<br><b>Births by mother's age: US</b><br><a href="R/Births_by_Mothers_Age.R">R script</a> · <a href="d3/births_us_d3.html">D3 page</a>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="plots/india-births-by-mothers-age_ggplot.svg"><img src="plots/india-births-by-mothers-age_ggplot.svg" alt="Births by mother's age: India" width="100%"></a>
<br><b>Births by mother's age: India</b><br><a href="R/Births_by_Mothers_Age.R">R script</a> · <a href="d3/births_india_d3.html">D3 page</a> · <a href="quarto/india-births/index.qmd">Quarto deck</a>
</td>
<td width="50%" valign="top">
<a href="plots/europe_population_change_r.png"><img src="plots/europe_population_change_r.png" alt="Population change in Europe, 2022–2023" width="100%"></a>
<br><b>Population change in Europe, 2022–2023</b><br><a href="R/Population_change_Europe.R">R script</a> · <a href="d3/europe_population_change_d3.html">D3 page</a> · <a href="quarto/europe-population-change/index.qmd">Quarto deck</a>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="plots/who-americans-spend-time-with_ggplot.svg"><img src="plots/who-americans-spend-time-with_ggplot.svg" alt="Who Americans spend time with" width="100%"></a>
<br><b>Who Americans spend time with</b><br><a href="R/Who_American_Spend_Time_With.R">R script</a> · <a href="d3/Who_Americans_Spend_Time_With_d3.html">D3 page</a> · <a href="quarto/time-with/index.qmd">Quarto deck</a>
</td>
<td width="50%" valign="top">
<a href="plots/us-births-ranked-area_ggplot.svg"><img src="plots/us-births-ranked-area_ggplot.svg" alt="Births by mother's age: US, ranked" width="100%"></a>
<br><b>Births by mother's age: US, ranked</b><br><sub>Same data, drawn in the style of the household types chart</sub><br><a href="R/US_Births_Ranked_Area.R">R script</a> · <a href="quarto/us-births-ranked/index.qmd">Quarto deck</a>
</td>
</tr>
</table>

### Population pyramids

<table>
<tr>
<td width="50%" valign="top">
<a href="plots/world-population-pyramid-1950-2100_ggplot.svg"><img src="plots/world-population-pyramid-1950-2100_ggplot.svg" alt="The demography of the world, 1950–2100" width="100%"></a>
<br><b>The demography of the world, 1950–2100</b><br><a href="R/World_Population_Pyramid.R">R script</a>
</td>
<td width="50%" valign="top">
<a href="plots/europe-population-pyramid-1950-2100_ggplot.svg"><img src="plots/europe-population-pyramid-1950-2100_ggplot.svg" alt="The demography of Europe, 1950–2100" width="100%"></a>
<br><b>The demography of Europe, 1950–2100</b><br><sub>Same design for Europe; semi-transparent fills because Europe's pyramids cross</sub><br><a href="R/Europe_Population_Pyramid.R">R script</a> · <a href="R/Europe_Population_data.R">data script</a>
</td>
</tr>
</table>

The same chart for the five most populous European countries: <a href="plots/russia-population-pyramid-1950-2100_ggplot.svg">Russia</a> · <a href="plots/germany-population-pyramid-1950-2100_ggplot.svg">Germany</a> · <a href="plots/united-kingdom-population-pyramid-1950-2100_ggplot.svg">United Kingdom</a> · <a href="plots/france-population-pyramid-1950-2100_ggplot.svg">France</a> · <a href="plots/italy-population-pyramid-1950-2100_ggplot.svg">Italy</a>

### Poverty, income and wellbeing

<table>
<tr>
<td width="50%" valign="top">
<a href="plots/extreme-poverty-by-region-1990-2040_ggplot.svg"><img src="plots/extreme-poverty-by-region-1990-2040_ggplot.svg" alt="Extreme poverty by region, 1990–2040" width="100%"></a>
<br><b>Extreme poverty by region, 1990–2040</b><br><a href="R/Poverty_by_Region.R">R script</a> · <a href="d3/Poverty_by_Region_d3.html">D3 page</a>
</td>
<td width="50%" valign="top">
<a href="plots/income-gap-us-vs-other-countries_ggplot.svg"><img src="plots/income-gap-us-vs-other-countries_ggplot.svg" alt="Income gap: US vs other countries" width="100%"></a>
<br><b>Income gap: US vs other countries</b><br><a href="R/gdp_per_capita_2023.R">R script</a> · <a href="d3/income_gap_d3.html">D3 page</a>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="plots/life-satisfaction-vs-gdp_ggplot.svg"><img src="plots/life-satisfaction-vs-gdp_ggplot.svg" alt="Life satisfaction vs GDP per capita" width="100%"></a>
<br><b>Life satisfaction vs GDP per capita</b><br><a href="R/LIfe_Satisfaction.R">R script</a> · <a href="d3/life_satisfaction_vs_gdp_d3.html">D3 page</a>
</td>
<td width="50%" valign="top">
<a href="plots/dissatisfaction-vs-gdp-per-capita_ggplot.svg"><img src="plots/dissatisfaction-vs-gdp-per-capita_ggplot.svg" alt="Dissatisfaction with standard of living vs GDP per capita" width="100%"></a>
<br><b>Dissatisfaction with standard of living vs GDP per capita</b><br><a href="R/Dissatifaction_gdp.R">R script</a>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="plots/life-satisfaction-germany_r.svg"><img src="plots/life-satisfaction-germany_r.svg" alt="Life satisfaction in Germany, by state" width="100%"></a>
<br><b>Life satisfaction in Germany</b><br><sub>Average by state, 2012–2016</sub><br><a href="R/Germany_Life_Satisfaction.R">R script</a> · <a href="d3/germany_life_satisfaction_d3.html">D3 page</a>
</td>
<td width="50%"></td>
</tr>
</table>

### Food and farming

<table>
<tr>
<td width="50%" valign="top">
<a href="plots/per-capita-sources-of-protein-2024_ggplot.svg"><img src="plots/per-capita-sources-of-protein-2024_ggplot.svg" alt="Sources of protein per capita, 2024" width="100%"></a>
<br><b>Sources of protein per capita, 2024</b><br><a href="R/Protein_per_Capita.R">R script</a> · <a href="d3/protein_d3.html">D3 page</a>
</td>
<td width="50%" valign="top">
<a href="plots/per-capita-meat-and-fish-2024_ggplot.svg"><img src="plots/per-capita-meat-and-fish-2024_ggplot.svg" alt="Meat and fish per capita, 2024" width="100%"></a>
<br><b>Meat and fish per capita, 2024</b><br><a href="R/Meat_Per_Capita.R">R script</a> · <a href="d3/meat_d3.html">D3 page</a>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="plots/land-animals-killed-for-food_ggplot.svg"><img src="plots/land-animals-killed-for-food_ggplot.svg" alt="Land animals killed for food" width="100%"></a>
<br><b>Land animals killed for food</b><br><a href="R/Land_Animals.R">R script</a>
</td>
<td width="50%" valign="top">
<a href="plots/factory-farms-us_ggplot.svg"><img src="plots/factory-farms-us_ggplot.svg" alt="Factory farms in the US" width="100%"></a>
<br><b>Factory farms in the US</b><br><a href="R/Factory_Farms.R">R script</a>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="plots/organic-vs-conventional-impacts_ggplot.svg"><img src="plots/organic-vs-conventional-impacts_ggplot.svg" alt="Environmental impacts: organic vs conventional" width="100%"></a>
<br><b>Environmental impacts: organic vs conventional</b><br><a href="R/Organic.R">R script</a>
</td>
<td width="50%" valign="top">
<a href="plots/carbon-footprint-protein-foods_r.svg"><img src="plots/carbon-footprint-protein-foods_r.svg" alt="Carbon footprint of protein-rich foods" width="100%"></a>
<br><b>Carbon footprint of protein-rich foods</b><br><a href="R/Protien_Footprint.R">R script</a> · <a href="d3/protein_footprint_d3.html">D3 page</a> · <a href="quarto/protein-footprint/index.qmd">Quarto deck</a>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="plots/climate-change-crop-yields_ggplot.svg"><img src="plots/climate-change-crop-yields_ggplot.svg" alt="How climate change could affect global crop yields" width="100%"></a>
<br><b>How climate change could affect global crop yields</b><br><a href="R/Crop_Yields.R">R script</a> · <a href="d3/crop_yields_d3.html">D3 page</a>
</td>
<td width="50%" valign="top">
<a href="plots/global-land-use-for-food_r.svg"><img src="plots/global-land-use-for-food_r.svg" alt="Global land use for food production" width="100%"></a>
<br><b>Global land use for food production</b><br><a href="R/Land_use.R">R script</a> · <a href="d3/land_use_d3.html">D3 page</a>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="plots/water-availability-crop-yields_r.svg"><img src="plots/water-availability-crop-yields_r.svg" alt="The impact of water availability on crop yields" width="100%"></a>
<br><b>The impact of water availability on crop yields</b><br><a href="R/Water_Yield.R">R script</a> · <a href="d3/water_yield_d3.html">D3 page</a>
</td>
<td width="50%"></td>
</tr>
</table>

### Environment

<table>
<tr>
<td width="50%" valign="top">
<a href="plots/antarctic-ozone-hole-area_ggplot.svg"><img src="plots/antarctic-ozone-hole-area_ggplot.svg" alt="Antarctic ozone hole area" width="100%"></a>
<br><b>Antarctic ozone hole area</b><br><a href="R/Ozone.R">R script</a> · <a href="d3/ozone_d3.html">D3 page</a> · <a href="quarto/ozone/index.qmd">Quarto deck</a>
</td>
<td width="50%" valign="top">
<a href="plots/fossil-fuel-subsidies-2022_ggplot.svg"><img src="plots/fossil-fuel-subsidies-2022_ggplot.svg" alt="Fossil fuel subsidies, 2022: where the IMF's $7 trillion comes from" width="100%"></a>
<br><b>Fossil fuel subsidies, 2022</b><br><sub>Where the IMF's $7 trillion figure comes from</sub><br><a href="R/Fossil_Fuel_Subsidies.R">R script</a> · <a href="d3/fossil_fuel_subsidies_d3.html">D3 page</a>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="plots/global-deaths-from-disasters_r.svg"><img src="plots/global-deaths-from-disasters_r.svg" alt="Global deaths from disasters, 1900–2020" width="100%"></a>
<br><b>Global deaths from disasters, 1900–2020</b><br><a href="R/Disaster_Deaths.R">R script</a> · <a href="d3/disaster_deaths_d3.html">D3 page</a> · <a href="quarto/disaster-deaths/index.qmd">Quarto deck</a>
</td>
<td width="50%" valign="top">
<a href="plots/who-emits-the-most-co2_r.svg"><img src="plots/who-emits-the-most-co2_r.svg" alt="Who emits the most CO₂? Emissions by country in 2017" width="100%"></a>
<br><b>Who emits the most CO₂?</b><br><sub>Emissions by country in 2017, grouped by continent</sub><br><a href="R/co2_treemap.R">R script</a> · <a href="d3/co2_treemap_d3.html">D3 page</a> · <a href="quarto/co2-treemap/index.qmd">Quarto deck</a>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="plots/deadliest-earthquakes_r.svg"><img src="plots/deadliest-earthquakes_r.svg" alt="The deadliest earthquakes in human history" width="100%"></a>
<br><b>The deadliest earthquakes in human history</b><br><a href="R/Earthquakes.R">R script</a> · <a href="d3/earthquakes_d3.html">D3 page</a> · <a href="quarto/earthquakes/index.qmd">Quarto deck</a>
</td>
<td width="50%"></td>
</tr>
</table>

### Beyond Our World in Data

Charts from other sources, rebuilt in the same way.

<table>
<tr>
<td width="50%" valign="top">
<a href="plots/household-types-ranked-area_ggplot.svg"><img src="plots/household-types-ranked-area_ggplot.svg" alt="U.S. household types, 1976–2021" width="100%"></a>
<br><b>U.S. household types, 1976–2021</b><br><sub>FlowingData-style chart, CPS / IPUMS data</sub><br><a href="R/Household_Types_Ranked_Area.R">R script</a>
</td>
<td width="50%" valign="top">
<a href="plots/abitanti-censiti-fuori-provincia-1901_ggplot.svg"><img src="plots/abitanti-censiti-fuori-provincia-1901_ggplot.svg" alt="People counted outside their province of birth, 1901" width="100%"></a>
<br><b>People counted outside their province of birth, 1901</b><br><sub>Italian census plate, 1901</sub><br><a href="R/Census_1901.R">R script</a> · <a href="d3/census1901_d3.html">D3 page</a>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="plots/erasmus-youth-meetings-abroad_ggplot.svg"><img src="plots/erasmus-youth-meetings-abroad_ggplot.svg" alt="Erasmus+ youth meetings abroad" width="100%"></a>
<br><b>Erasmus+ youth meetings abroad</b><br><sub>1901 census plate style, TidyTuesday data</sub><br><a href="R/Erasmus_Mobility.R">R script</a>
</td>
<td width="50%" valign="top">
<a href="plots/revenue-by-salesperson_ggplot.svg"><img src="plots/revenue-by-salesperson_ggplot.svg" alt="Revenue by salesperson" width="100%"></a>
<br><b>Revenue by salesperson</b><br><sub>Tableau chart</sub><br><a href="R/Sales_by_Customer.R">R script</a> · <a href="d3/revenue_by_salesperson_d3.html">D3 page</a>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="plots/negotiated-charges-by-hospital_ggplot.svg"><img src="plots/negotiated-charges-by-hospital_ggplot.svg" alt="Negotiated charges by hospital" width="100%"></a>
<br><b>Negotiated charges by hospital</b><br><sub>Styled like Our World in Data</sub><br><a href="R/Negotiated_Charges.R">R script</a>
</td>
<td width="50%" valign="top">
<a href="plots/negotiated-charges-ranked_ggplot.svg"><img src="plots/negotiated-charges-ranked_ggplot.svg" alt="Negotiated charges by hospital, ranked by median" width="100%"></a>
<br><b>Negotiated charges, ranked by median</b><br><sub>Horizontal version with the distribution of all rates on top, built by a reusable function</sub><br><a href="R/Negotiated_Charges_chart.R">R script</a>
</td>
</tr>
</table>

The ranked chart's function works for any number of hospitals. The same design also draws [by city](R/Negotiated_Charges_by_City.R) and [by payer category](R/Negotiated_Charges_by_Payer.R). Those two need a `city` or `payer_category` column, which `data/negotiated_charges.csv` doesn't have, so there are no example charts for them yet.

## Quarto slide decks

Revealjs decks (1920 × 1080) that rebuild a chart one layer at a time: each step of the code is highlighted next to the plot it draws. They share their styles and helpers in [`quarto/shared/`](quarto/shared).

| Chart | Deck |
|---|---|
| Smallpox elimination by country (map) | [`quarto/smallpox/`](quarto/smallpox/index.qmd) |
| Antarctic ozone hole area | [`quarto/ozone/`](quarto/ozone/index.qmd) |
| Carbon footprint of protein-rich foods | [`quarto/protein-footprint/`](quarto/protein-footprint/index.qmd) |
| Global deaths from disasters | [`quarto/disaster-deaths/`](quarto/disaster-deaths/index.qmd) |
| Who emits the most CO₂? (treemap) | [`quarto/co2-treemap/`](quarto/co2-treemap/index.qmd) |
| Highest female life expectancy | [`quarto/female-life-expectancy/`](quarto/female-life-expectancy/index.qmd) |
| Suicide rates, men vs women | [`quarto/suicide-rates/`](quarto/suicide-rates/index.qmd) |
| Who Americans spend time with | [`quarto/time-with/`](quarto/time-with/index.qmd) |
| Population change in Europe, 2022–2023 (map) | [`quarto/europe-population-change/`](quarto/europe-population-change/index.qmd) |
| Births in India by mother's age | [`quarto/india-births/`](quarto/india-births/index.qmd) |
| U.S. births by mother's age, ranked area | [`quarto/us-births-ranked/`](quarto/us-births-ranked/index.qmd) |
| Deadliest earthquakes (map) | [`quarto/earthquakes/`](quarto/earthquakes/index.qmd) |

To render one: `cd quarto/<deck> && quarto render index.qmd`. The CO₂ deck needs the `treemapify` package.

## Running the scripts

Run R scripts from the project root, for example `Rscript R/Ozone.R`. `renv` and [`R/packages.R`](R/packages.R) install the packages they need. The D3 pages are self-contained: open them in a browser.

The negotiated-charges chart files define functions. Source one and pass it a dataframe, or run the city and payer files with a CSV in and an SVG out:

```r
source("R/Negotiated_Charges_chart.R")
plot_negotiated_charges(read.csv("data/negotiated_charges.csv"), "plots/negotiated-charges-ranked_ggplot.svg")
```
```sh
Rscript R/Negotiated_Charges_by_City.R  data/your_file.csv plots/negotiated-charges-by-city_ggplot.svg
Rscript R/Negotiated_Charges_by_Payer.R data/your_file.csv plots/negotiated-charges-by-payer_ggplot.svg
```
