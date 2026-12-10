# Antarctic ozone hole area - Data package

This data package contains the data that powers the chart ["Antarctic ozone hole area"](https://ourworldindata.org/grapher/antarctic-ozone-hole-area?v=1&csvType=full&useColumnShortNames=false) on the Our World in Data website.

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


### Maximum hole area
Yearly maximum daily ozone hole area.

Last updated: November 11, 2026  
Next expected update: November 2027  
Date range: 1979–2025  
Unit: square kilometers  
Source: NASA Ozone Watch (2025) – with minor processing by Our World in Data  

#### How to cite this data

NASA Ozone Watch (2025) – with minor processing by Our World in Data

#### What you should know about this data
The ozone hole area is determined from total ozone satellite measurements. It is defined to be that region of ozone values below 220 Dobson Units (DU) located south of 40°S. Values below 220 DU represent anthropogenic ozone losses over Antarctica.


### Seasonal mean hole area
Mean of the Ozone hole area (07 September - 13 October) for each year.

Last updated: November 11, 2026  
Next expected update: November 2027  
Date range: 1979–2025  
Unit: square kilometers  
Source: NASA Ozone Watch (2025) – with minor processing by Our World in Data  

#### How to cite this data

NASA Ozone Watch (2025) – with minor processing by Our World in Data

#### What you should know about this data
The ozone hole area is determined from total ozone satellite measurements. It is defined to be that region of ozone values below 220 Dobson Units (DU) located south of 40°S. Values below 220 DU represent anthropogenic ozone losses over Antarctica.


## Sources

These are the sources behind the data in this package. Each time series above names the ones it draws on in its citation.

### NASA Ozone Watch – Ozone hole area and concentration

Annual maximum and Antarctic stratospheric ozone hole area, resultant from the emission of ozone-depleting substances.

Minimum and mean Southern Hemisphere daily ozone concentrations, measured in Dobson Units (DU).

Producer: NASA Ozone Watch  
Published: 2025-10-20  
Retrieved on: 2026-11-11  
Retrieved from: http://ozonewatch.gsfc.nasa.gov/meteorology/annual_data.html  
Direct download: https://ozonewatch.gsfc.nasa.gov/statistics/ytd_data.txt  
License: CC BY (https://science.data.nasa.gov/license/)  

Citation: NASA, Goddard Space Flight Center. 2025. NASA Ozone Watch.

    