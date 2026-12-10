# Per capita sources of protein - Data package

This data package contains the data that powers the chart ["Per capita sources of protein"](https://ourworldindata.org/grapher/per-capita-sources-of-protein?v=1&csvType=full&useColumnShortNames=false) on the Our World in Data website.

### Active Filters

A filtered subset of the full data was downloaded. The following filters were applied:

## CSV structure

Each row is an observation for an entity (usually a country or region) at a timepoint.

- "Entity" — the name of the entity, e.g. "United States".
- "Code" — our internal entity code. For most countries this is the [ISO alpha-3](https://en.wikipedia.org/wiki/ISO_3166-1_alpha-3) code, e.g. "USA"; historical and other non-standard entities get a custom code.
- "Year" or "Day" — the timepoint. Annual data has a "Year" column holding an integer year; otherwise a "Day" column holds a date string in the form "YYYY-MM-DD".
- Every remaining column is a data column, each one a time series. Downloaded with the "full data" option each corresponds to one time series below; with "only selected data visible in the chart" they are transformed depending on the chart type, so the correspondence may be less direct.


## Metadata.json structure

The .metadata.json file contains metadata about the data package. The "charts" key contains information to recreate the chart, like the title, subtitle etc. The "columns" key contains information about each of the columns in the csv, like the unit, timespan covered, citation for the data etc.

## How we process data at Our World in Data

Our World in Data is almost never the original producer of the data - almost all of the data we use has been compiled by others. If you want to re-use data, it is your responsibility to ensure that you adhere to the sources' license and to credit them correctly. Please note that a single time series may have more than one source - e.g. when we stitch together data from different time periods by different producers or when we calculate per capita metrics using population data from a second source.

Preparing this data involves several processing steps. Depending on the data, this can include standardizing country names and world region definitions, converting units, calculating derived indicators such as per capita measures, as well as adding or adapting metadata such as the name or the description given to an indicator.
[Read about our data pipeline](https://docs.owid.io/projects/etl/).

## Detailed information about each time series


### Daily per capita supply of proteins from vegetal products – FAOSTAT
Quantity that is available for consumption at the end of the supply chain. It does not account for consumer waste, so the quantity that is actually consumed may be lower.
Last updated: November 23, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: grams of protein per day per capita  
Source: Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data

#### How this data is described by its producers
Item: Vegetal Products


Metric: Protein supply quantity (g/capita/day)

Description: Average quantity of protein available from the food supply, expressed in grams per person per day. This is an availability estimate rather than measured consumption.

#### Notes on our processing step for this indicator
* Per-capita values were obtained by dividing total figures by Our World in Data's population.
* For regions defined by FAOSTAT, per-capita values were calculated using FAOSTAT's original population data, if available.
* This data was originally given per-capita by FAOSTAT. We converted this data into total figures by multiplying by FAOSTAT's population.

The latest FAOSTAT release (published on 2026-11-23) is missing data for Burundi, Central African Republic, Somalia, and South Sudan, due to an ongoing review. To avoid data gaps, we sourced data for those countries from a previous FAOSTAT release.


### Daily per capita supply of proteins from fish and seafood – FAOSTAT
Quantity that is available for consumption at the end of the supply chain. It does not account for consumer waste, so the quantity that is actually consumed may be lower.
Last updated: November 23, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: grams of protein per day per capita  
Source: Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data

#### How this data is described by its producers
Item: Aquatic Animals


Metric: Protein supply quantity (g/capita/day)

Description: Average quantity of protein available from the food supply, expressed in grams per person per day. This is an availability estimate rather than measured consumption.

#### Notes on our processing step for this indicator
* Per-capita values were obtained by dividing total figures by Our World in Data's population.
* For regions defined by FAOSTAT, per-capita values were calculated using FAOSTAT's original population data, if available.
* This data was originally given per-capita by FAOSTAT. We converted this data into total figures by multiplying by FAOSTAT's population.

The latest FAOSTAT release (published on 2026-11-23) is missing data for Burundi, Central African Republic, Somalia, and South Sudan, due to an ongoing review. To avoid data gaps, we sourced data for those countries from a previous FAOSTAT release.


### Daily per capita supply of proteins from all meat – FAOSTAT
Quantity that is available for consumption at the end of the supply chain. It does not account for consumer waste, so the quantity that is actually consumed may be lower.
Last updated: November 23, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: grams of protein per day per capita  
Source: Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data

#### How this data is described by its producers
Item: Meat


Metric: Protein supply quantity (g/capita/day)

Description: Average quantity of protein available from the food supply, expressed in grams per person per day. This is an availability estimate rather than measured consumption.

#### Notes on our processing step for this indicator
* Per-capita values were obtained by dividing total figures by Our World in Data's population.
* For regions defined by FAOSTAT, per-capita values were calculated using FAOSTAT's original population data, if available.
* This data was originally given per-capita by FAOSTAT. We converted this data into total figures by multiplying by FAOSTAT's population.

The latest FAOSTAT release (published on 2026-11-23) is missing data for Burundi, Central African Republic, Somalia, and South Sudan, due to an ongoing review. To avoid data gaps, we sourced data for those countries from a previous FAOSTAT release.


### Daily per capita supply of proteins from all egg products – FAOSTAT
Quantity that is available for consumption at the end of the supply chain. It does not account for consumer waste, so the quantity that is actually consumed may be lower.
Last updated: November 23, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: grams of protein per day per capita  
Source: Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data

#### How this data is described by its producers
Item: Eggs

Description: SUA item composition (CPC code — SUA item name): 23993.01 — egg albumin (calories only); 0231 — hen eggs in shell, fresh; 23993.02 — eggs, liquid; 23993.03 — eggs, dried; 0232 — eggs from other birds in shell, fresh, n.e.c.

Metric: Protein supply quantity (g/capita/day)

Description: Average quantity of protein available from the food supply, expressed in grams per person per day. This is an availability estimate rather than measured consumption.

#### Notes on our processing step for this indicator
* Per-capita values were obtained by dividing total figures by Our World in Data's population.
* For regions defined by FAOSTAT, per-capita values were calculated using FAOSTAT's original population data, if available.
* This data was originally given per-capita by FAOSTAT. We converted this data into total figures by multiplying by FAOSTAT's population.

The latest FAOSTAT release (published on 2026-11-23) is missing data for Burundi, Central African Republic, Somalia, and South Sudan, due to an ongoing review. To avoid data gaps, we sourced data for those countries from a previous FAOSTAT release.


### Daily per capita supply of proteins from milk – FAOSTAT
Quantity that is available for consumption at the end of the supply chain. It does not account for consumer waste, so the quantity that is actually consumed may be lower.
Last updated: November 23, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: grams of protein per day per capita  
Source: Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data

#### How this data is described by its producers
Item: Milk - Excluding Butter


Metric: Protein supply quantity (g/capita/day)

Description: Average quantity of protein available from the food supply, expressed in grams per person per day. This is an availability estimate rather than measured consumption.

#### Notes on our processing step for this indicator
* Per-capita values were obtained by dividing total figures by Our World in Data's population.
* For regions defined by FAOSTAT, per-capita values were calculated using FAOSTAT's original population data, if available.
* This data was originally given per-capita by FAOSTAT. We converted this data into total figures by multiplying by FAOSTAT's population.

The latest FAOSTAT release (published on 2026-11-23) is missing data for Burundi, Central African Republic, Somalia, and South Sudan, due to an ongoing review. To avoid data gaps, we sourced data for those countries from a previous FAOSTAT release.


## Sources

These are the sources behind the data in this package. Each time series above names the ones it draws on in its citation.

### Food and Agriculture Organization of the United Nations – Food Balances: Food Balances (-2013, old methodology and population)

Food Balance Sheet presents a comprehensive picture of the pattern of a country's food supply during a specified reference period.

The food balance sheet shows for each food item - i.e. each primary commodity and a number of processed commodities potentially available for human consumption - the sources of supply and its utilization. The total quantity of foodstuffs produced in a country added to the total quantity imported and adjusted to any change in stocks that may have occurred since the beginning of the reference period gives the supply available during that period. On the utilization side a distinction is made between the quantities exported, fed to livestock, used for seed, put to manufacture for food use and non-food uses, losses during storage and transportation, and food supplies available for human consumption.

The per caput supply of each such food item available for human consumption is then obtained by dividing the respective quantity by the related data on the population actually partaking of it. Data on per caput food supplies are expressed in terms of quantity and - by applying appropriate food composition factors for all primary and processed products - also in terms of caloric value and protein and fat content.

Producer: Food and Agriculture Organization of the United Nations  
Published: 2023-03-10  
Retrieved on: 2026-11-23  
Retrieved from: http://www.fao.org/faostat/en/#data/FBSH  
Direct download: https://bulks-faostat.fao.org/production/FoodBalanceSheetsHistoric_E_All_Data_(Normalized).zip  
License: CC BY 4.0 (https://www.fao.org/contact-us/terms/db-terms-of-use/en)  

Citation: Food and Agriculture Organization of the United Nations – Food Balances: Food Balances (-2013, old methodology and population) (2023).

### Food and Agriculture Organization of the United Nations – Food Balances: Food Balances (2010-)

A food balance sheet presents a comprehensive picture of the pattern of a country's food supply during a specified reference period.

The food balance sheet shows for each food item - i.e. each primary commodity and a number of processed commodities potentially available for human consumption - the sources of supply and its utilization. The total quantity of foodstuffs produced in a country added to the total quantity imported and adjusted to any change in stocks that may have occurred since the beginning of the reference period gives the supply available during that period. On the utilization side a distinction is made between the quantities exported, fed to livestock, used for seed, put to manufacture for food use and non-food uses, losses during storage and transportation, and food supplies available for human consumption.

The per caput supply of each such food item available for human consumption is then obtained by dividing the respective quantity by the related data on the population actually partaking of it. Data on per capita food supplies are expressed in terms of quantity and - by applying appropriate food composition factors for all primary and processed products - also in terms of caloric value and protein and fat content.

Producer: Food and Agriculture Organization of the United Nations  
Published: 2026-11-23  
Retrieved on: 2026-11-23  
Retrieved from: http://www.fao.org/faostat/en/#data/FBS  
Direct download: https://bulks-faostat.fao.org/production/FoodBalanceSheets_E_All_Data_(Normalized).zip  
License: CC BY 4.0 (https://www.fao.org/contact-us/terms/db-terms-of-use/en)  

Citation: Food and Agriculture Organization of the United Nations – Food Balances: Food Balances (2010-) (2026).

    