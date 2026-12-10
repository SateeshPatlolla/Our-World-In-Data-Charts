# Per capita meat and fish consumption - Data package

This data package contains the data that powers the chart ["Per capita meat and fish consumption"](https://ourworldindata.org/grapher/per-capita-meat-type?v=1&csvType=full&useColumnShortNames=false) on the Our World in Data website.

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


### Yearly per capita supply of poultry meat – FAOSTAT
Quantity that is available for consumption at the end of the supply chain. It does not account for consumer waste, so the quantity that is actually consumed may be lower.
Last updated: November 23, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: kilograms per year per capita  
Source: Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data

#### How this data is described by its producers
Item: Poultry Meat

Description: SUA item composition (CPC code — SUA item name): 21121 — meat of chickens, fresh or chilled; 21189.02 — fatty liver preparations; F1061 — poultry meat preparations; 21122 — meat of ducks, fresh or chilled; 21123 — meat of geese, fresh or chilled; 21124 — meat of turkeys, fresh or chilled

Metric: Food supply quantity (kg/capita/yr)

Description: Average quantity of food available for human consumption, expressed in kilograms per person per year. Calculated from food available for human consumption and the population.

#### Notes on our processing step for this indicator
* Per-capita values were obtained by dividing total figures by Our World in Data's population.
* For regions defined by FAOSTAT, per-capita values were calculated using FAOSTAT's original population data, if available.
* This data was originally given per-capita by FAOSTAT. We converted this data into total figures by multiplying by FAOSTAT's population.

The latest FAOSTAT release (published on 2026-11-23) is missing data for Burundi, Central African Republic, Somalia, and South Sudan, due to an ongoing review. To avoid data gaps, we sourced data for those countries from a previous FAOSTAT release.


### Yearly per capita supply of beef and buffalo meat – FAOSTAT
Quantity that is available for consumption at the end of the supply chain. It does not account for consumer waste, so the quantity that is actually consumed may be lower.
Last updated: November 23, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: kilograms per year per capita  
Source: Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data

#### How this data is described by its producers
Item: Bovine Meat

Description: SUA item composition (CPC code — SUA item name): 21111.01 — meat of cattle with the bone, fresh or chilled; 21111.02 — meat of cattle boneless, fresh or chilled; 21182 — bovine meat, salted, dried or smoked; 21185 — extracts and juices of meat, fish, crustaceans, molluscs or other aquatic invertebrates; 21184.01 — sausages and similar products of meat, offal or blood of beef and veal; F0875 — beef and veal preparations nes; 23991.04 — homogenized meat preparations; 21112 — meat of buffalo, fresh or chilled

Metric: Food supply quantity (kg/capita/yr)

Description: Average quantity of food available for human consumption, expressed in kilograms per person per year. Calculated from food available for human consumption and the population.

#### Notes on our processing step for this indicator
* Per-capita values were obtained by dividing total figures by Our World in Data's population.
* For regions defined by FAOSTAT, per-capita values were calculated using FAOSTAT's original population data, if available.
* This data was originally given per-capita by FAOSTAT. We converted this data into total figures by multiplying by FAOSTAT's population.

The latest FAOSTAT release (published on 2026-11-23) is missing data for Burundi, Central African Republic, Somalia, and South Sudan, due to an ongoing review. To avoid data gaps, we sourced data for those countries from a previous FAOSTAT release.


### Yearly per capita supply of sheep and goat meat – FAOSTAT
Quantity that is available for consumption at the end of the supply chain. It does not account for consumer waste, so the quantity that is actually consumed may be lower.
Last updated: November 23, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: kilograms per year per capita  
Source: Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data

#### How this data is described by its producers
Item: Mutton & Goat Meat

Description: SUA item composition (CPC code — SUA item name): 21115 — meat of sheep, fresh or chilled; 21116 — meat of goat, fresh or chilled

Metric: Food supply quantity (kg/capita/yr)

Description: Average quantity of food available for human consumption, expressed in kilograms per person per year. Calculated from food available for human consumption and the population.

#### Notes on our processing step for this indicator
* Per-capita values were obtained by dividing total figures by Our World in Data's population.
* For regions defined by FAOSTAT, per-capita values were calculated using FAOSTAT's original population data, if available.
* This data was originally given per-capita by FAOSTAT. We converted this data into total figures by multiplying by FAOSTAT's population.

The latest FAOSTAT release (published on 2026-11-23) is missing data for Burundi, Central African Republic, Somalia, and South Sudan, due to an ongoing review. To avoid data gaps, we sourced data for those countries from a previous FAOSTAT release.


### Yearly per capita supply of pig meat – FAOSTAT
Quantity that is available for consumption at the end of the supply chain. It does not account for consumer waste, so the quantity that is actually consumed may be lower.
Last updated: November 23, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: kilograms per year per capita  
Source: Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data

#### How this data is described by its producers
Item: Pigmeat

Description: SUA item composition (CPC code — SUA item name): 21113.01 — meat of pig with the bone, fresh or chilled; 21113.02 — meat of pig boneless, fresh or chilled; 21181 — pig meat, cuts, salted, dried or smoked (bacon and ham); 21184.02 — sausages and similar products of meat, offal or blood of pig; F1042 — pig meat preparations

Metric: Food supply quantity (kg/capita/yr)

Description: Average quantity of food available for human consumption, expressed in kilograms per person per year. Calculated from food available for human consumption and the population.

#### Notes on our processing step for this indicator
* Per-capita values were obtained by dividing total figures by Our World in Data's population.
* For regions defined by FAOSTAT, per-capita values were calculated using FAOSTAT's original population data, if available.
* This data was originally given per-capita by FAOSTAT. We converted this data into total figures by multiplying by FAOSTAT's population.

The latest FAOSTAT release (published on 2026-11-23) is missing data for Burundi, Central African Republic, Somalia, and South Sudan, due to an ongoing review. To avoid data gaps, we sourced data for those countries from a previous FAOSTAT release.


### Yearly per capita supply of other meat – FAOSTAT
Quantity that is available for consumption at the end of the supply chain. It does not account for consumer waste, so the quantity that is actually consumed may be lower.
Last updated: November 23, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: kilograms per year per capita  
Source: Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data

#### How this data is described by its producers
Item: Meat, Other

Description: SUA item composition (CPC code — SUA item name): 21170.01 — meat of pigeons and other birds n.e.c., fresh, chilled or frozen; 21118.01 — horse meat, fresh or chilled; 21118.02 — meat of asses, fresh or chilled; 21118.03 — meat of mules, fresh or chilled; 21117.01 — meat of camels, fresh or chilled; 21114 — meat of rabbits and hares, fresh or chilled; 21119.01 — meat of other domestic rodents, fresh or chilled; 21117.02 — meat of other domestic camelids, fresh or chilled; 21170.02 — game meat, fresh, chilled or frozen; 21183 — other meat and edible meat offal, salted, in brine, dried or smoked; edible flours and meals of meat or meat offal; 21170.92 — other meat n.e.c., fresh, chilled or frozen; F1172 — meat prepared n.e.c.; 02920 — snails, fresh, chilled, frozen, dried, salted or in brine, except sea snails

Metric: Food supply quantity (kg/capita/yr)

Description: Average quantity of food available for human consumption, expressed in kilograms per person per year. Calculated from food available for human consumption and the population.

#### Notes on our processing step for this indicator
* Per-capita values were obtained by dividing total figures by Our World in Data's population.
* For regions defined by FAOSTAT, per-capita values were calculated using FAOSTAT's original population data, if available.
* This data was originally given per-capita by FAOSTAT. We converted this data into total figures by multiplying by FAOSTAT's population.

The latest FAOSTAT release (published on 2026-11-23) is missing data for Burundi, Central African Republic, Somalia, and South Sudan, due to an ongoing review. To avoid data gaps, we sourced data for those countries from a previous FAOSTAT release.


### Yearly per capita supply of fish and seafood – FAOSTAT
Quantity that is available for consumption at the end of the supply chain. It does not account for consumer waste, so the quantity that is actually consumed may be lower.
Last updated: November 23, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: kilograms per year per capita  
Source: Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2026) – processed by Our World in Data

#### How this data is described by its producers
Item: Aquatic Animals


Metric: Food supply quantity (kg/capita/yr)

Description: Average quantity of food available for human consumption, expressed in kilograms per person per year. Calculated from food available for human consumption and the population.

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

    