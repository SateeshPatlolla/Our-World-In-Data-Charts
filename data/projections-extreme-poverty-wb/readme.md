# Total population living in extreme poverty by world region - Data package

This data package contains the data that powers the chart ["Total population living in extreme poverty by world region"](https://ourworldindata.org/grapher/projections-extreme-poverty-wb?v=1&csvType=full&useColumnShortNames=false) on the Our World in Data website. It was downloaded on December 4, 2026.

### Active Filters

A filtered subset of the full data was downloaded. The following filters were applied:

## CSV structure

Each row is an observation for an entity (usually a country or region) at a timepoint.

- "Entity" — the name of the entity, e.g. "United States".
- "Code" — our internal entity code. For most countries this is the [ISO alpha-3](https://en.wikipedia.org/wiki/ISO_3166-1_alpha-3) code, e.g. "USA"; historical and other non-standard entities get a custom code.
- "Year" or "Day" — the timepoint. Annual data has a "Year" column holding an integer year; otherwise a "Day" column holds a date string in the form "YYYY-MM-DD".
- The final column is the data column — the time series that powers the chart. Downloaded with the "full data" option it corresponds to the time series below; with "only selected data visible in the chart" it is transformed depending on the chart type, so the correspondence may be less direct.


## Metadata.json structure

The .metadata.json file contains metadata about the data package. The "charts" key contains information to recreate the chart, like the title, subtitle etc. The "columns" key contains information about each of the columns in the csv, like the unit, timespan covered, citation for the data etc.

## How we process data at Our World in Data

Our World in Data is almost never the original producer of the data - almost all of the data we use has been compiled by others. If you want to re-use data, it is your responsibility to ensure that you adhere to the sources' license and to credit them correctly. Please note that a single time series may have more than one source - e.g. when we stitch together data from different time periods by different producers or when we calculate per capita metrics using population data from a second source.

Preparing this data involves several processing steps. Depending on the data, this can include standardizing country names and world region definitions, converting units, calculating derived indicators such as per capita measures, as well as adding or adapting metadata such as the name or the description given to an indicator.
[Read about our data pipeline](https://docs.owid.io/projects/etl/).

## Detailed information about the data


### Number of people in poverty ($3 a day)
Number of people living in households with an income or consumption below $3 per day.
Last updated: September 22, 2026  
Next expected update: March 2027  
Date range: 1981–2050  
Unit: people  
Source: Lakner et al. (2025) (updated using World Bank PIP in September 2026) – with major processing by Our World in Data  

#### How to cite this data

Lakner et al. (2025) (updated using World Bank PIP in September 2026) – with major processing by Our World in Data

#### What you should know about this data
- The World Bank defines extreme poverty as living on less than $3 per day. This threshold, known as the “International Poverty Line”, is set so that poverty can be compared across countries. This indicator plays an important and successful role in focusing the world’s attention on the very poorest people. The UN uses this indicator to track progress toward [ending extreme poverty by 2030](https://ourworldindata.org/sdgs/no-poverty).
- Two centuries ago, most of the world’s population was extremely poor. Many believed that widespread poverty was inevitable. But this turned out to be wrong. Economic growth is possible, and poverty can decline. With this poverty line, we can track whether countries are leaving the worst poverty behind.
- This data is expressed in constant international dollars to adjust for inflation and differences in living costs between countries. Read more in our article, [What are international dollars?](https://ourworldindata.org/international-dollars)
- Many people, today and in the past, have no monetary income. This data accounts for this by including the estimated value of non-market income, such as food grown by subsistence farmers for their own use.
- The data refers to income (after taxes and benefits) or to consumption, per capita.
- This data combines data based on household surveys or extrapolated up until the year of the data release using GDP per capita growth estimates and forecasts, with projections from 2027–2030 based on GDP per capita growth projections from the World Bank’s Global Economic Prospects (June 2026), complemented by the World Bank’s Macro Poverty Outlook (April 2026) and the IMF’s World Economic Outlook (April 2026). For the period 2031–2050, the data is projected using the average annual historical GDP per capita growth over 2015–2024.

#### Notes on our processing step for this indicator
We obtained regional estimates of the number in poverty by summing the number of people in poverty in each region. For global estimates, we proceeded in a similar way, but summing the regional data. To calculate the share in poverty, we divided these results by the total population in each region or globally, and multiplied by 100 to get a percentage.


## Sources

These are the sources behind the data in this package. Each time series above names the ones it draws on in its citation.

### Lakner et al. – Poverty projections from World Bank PIP

This dataset was created using the September 2026 vintage of [Poverty and Inequality Platform](https://pip.worldbank.org/home) (PIP). This dataset contains a series of country-level and global-level poverty rate projections up to 2050, updating the projections reported in [Poverty, Prosperity, and Planet Report (2024)](https://www.worldbank.org/en/publication/poverty-prosperity-and-planet). The methodology and the reproducibility package for the projections can be found [here](https://reproducibility.worldbank.org/catalog/250).

Producer: Lakner et al.  
Published: 2026-09-21  
Retrieved on: 2026-09-22  
Retrieved from: https://datacatalog.worldbank.org/search/dataset/0067066/pip-poverty-projections  
Direct download: https://datacatalogfiles.worldbank.org/ddh-published/0067066/DR0096010/Country_FGT_1981_2050_20260922_2021_01_02_PROD.dta  
License: CC0 (https://datacatalog.worldbank.org/search/dataset/0067066/pip-poverty-projections)  

Citation: Lakner, C., Genoni, M. E., Stemmler, H., Yonzan, N., & Tetteh Baah, S. K. (2025). Reproducibility package for Poverty, Prosperity and Planet Report 2024. World Bank. https://doi.org/10.60572/01JA-MK74. Updated with Poverty and Inequality Platform (September 2026).

    