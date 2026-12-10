# Death rate from road injuries - Data package

This data package contains the data that powers the chart ["Death rate from road injuries"](https://ourworldindata.org/grapher/global-health?v=1&csvType=full&useColumnShortNames=false&health_area=injuries&indicator=road_injuries&metric=death_rate&source=who_ghe) on the Our World in Data website. It was downloaded on December 10, 2026.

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


### Death rate from road injury among both sexes
Estimated number of deaths from road injury in both sexes, per 100,000 people.
Last updated: July 30, 2024  
Date range: 2000–2021  
Unit: deaths per 100,000 people  
Source: World Health Organization (2024) – with major processing by Our World in Data  

#### How to cite this data

World Health Organization (2024) – with major processing by Our World in Data


## Sources

These are the sources behind the data in this package. Each time series above names the ones it draws on in its citation.

### World Health Organization – Global Health Estimates

WHO's Global Health Estimates (GHE) provide the latest available data on death and disability globally, by region and country, and by age, sex and cause. The latest updates include global, regional and country trends from 2000 to 2021 inclusive. By providing key insights on mortality and morbidity trends, these estimates are a powerful tool to support informed decision-making on health policy and resource allocation.

**Methods:**
WHO's Global Health Estimates present comprehensive and comparable time-series data from 2000 onwards for health-related indicators, including life expectancy, healthy life expectancy, mortality and morbidity, as well as burden of diseases at global, regional and country levels, disaggregated by age, sex and cause.

They are produced using data from multiple consolidated sources, including national vital registration data, latest estimates from WHO technical programs, United Nations partners and inter-agency groups, as well as the Global Burden of Disease and other scientific studies. A broad spectrum of robust and well-established scientific methods were applied for the processing, synthesis and analysis of data.

Technical report with the full methodology can be found [here](https://cdn.who.int/media/docs/default-source/gho-documents/global-health-estimates/ghe2021_cod_methods.pdf).

Producer: World Health Organization  
Published: 2024-05-16  
Retrieved on: 2024-07-30  
Retrieved from: https://www.who.int/data/global-health-estimates  
License: CC BY-NC-SA 3.0 IGO (https://www.who.int/about/policies/publishing/copyright)  

Citation: Global Health Estimates 2021: Deaths by Cause, Age, Sex, by Country and by Region, 2000-2021. Geneva, World Health Organization; 2024.

    