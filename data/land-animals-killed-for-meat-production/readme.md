# Land animals killed for meat production - Data package

This data package contains the data that powers the chart ["Land animals killed for meat production"](https://ourworldindata.org/grapher/animals-killed-for-food?animal=land_animals_stacked&based_on=production&per_capita=false&v=1&csvType=full&useColumnShortNames=true) on the Our World in Data website.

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


### Chickens killed for meat production – FAOSTAT
Animals are attributed to the country where they are killed, not where their meat is consumed.
Last updated: November 25, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: animals  
Source: Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data

#### What you should know about this data
- Additional deaths that happen during meat and dairy production prior to the slaughter, for example due to disease or accidents, are not included.
- This data does not include male chicks killed soon after hatching in the egg industry, or laying hens that are killed but not used for meat.

#### How this data is described by its producers
Item: Meat of chickens, fresh or chilled

Description: Meat of chickens, fresh or chilled This subclass includes: -  meat of chickens, Gallus domesticus, birds of subclass 02151, fresh or chilled This subclass does not include: -  meat of chickens, frozen, cf. 21141 - edible offal of chicken, cf. 21160

Metric: Producing Animals/Slaughtered


### Ducks killed for meat production – FAOSTAT
Animals are attributed to the country where they are killed, not where their meat is consumed.
Last updated: November 25, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: animals  
Source: Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data

#### What you should know about this data
Additional deaths that happen during meat and dairy production prior to the slaughter, for example due to disease or accidents, are not included.

#### How this data is described by its producers
Item: Meat of ducks, fresh or chilled

Description: Meat of ducks, fresh or chilled This subclass includes: -  meat of ducks, birds of subclass 02154, fresh or chilled This subclass does not include: -  meat of ducks, frozen, cf. 21142 - fatty liver of duck, cf. 21160 - edible offal of duck, cf. 21160

Metric: Producing Animals/Slaughtered


### Pigs killed for meat production – FAOSTAT
Animals are attributed to the country where they are killed, not where their meat is consumed.
Last updated: November 25, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: animals  
Source: Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data

#### What you should know about this data
Additional deaths that happen during meat and dairy production prior to the slaughter, for example due to disease or accidents, are not included.

#### How this data is described by its producers
Item: Meat of pig with the bone, fresh or chilled

Description: Meat, with the bone in, of domestic or wild pigs (e.g. wild boars), whether fresh or chilled. (Unofficial definition)

Metric: Producing Animals/Slaughtered


### Geese killed for meat production – FAOSTAT
Animals are attributed to the country where they are killed, not where their meat is consumed.
Last updated: November 25, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: animals  
Source: Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data

#### What you should know about this data
Additional deaths that happen during meat and dairy production prior to the slaughter, for example due to disease or accidents, are not included.

#### How this data is described by its producers
Item: Meat of geese, fresh or chilled

Description: Meat of geese, fresh or chilled This subclass includes: -  meat of geese, birds of subclass 02153, fresh or chilled This subclass does not include: -  meat of geese, frozen, cf. 21143 - fatty liver of geese, cf. 21160 - edible offal of geese, cf. 21160

Metric: Producing Animals/Slaughtered


### Sheep killed for meat production – FAOSTAT
Animals are attributed to the country where they are killed, not where their meat is consumed.
Last updated: November 25, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: animals  
Source: Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data

#### What you should know about this data
Additional deaths that happen during meat and dairy production prior to the slaughter, for example due to disease or accidents, are not included.

#### How this data is described by its producers
Item: Meat of sheep, fresh or chilled

Description: Meat of sheep, fresh or chilled This subclass is defined through the following headings/subheadings of the HS 2007: 0204.10 - .23.

Metric: Producing Animals/Slaughtered


### Rabbits and hares killed for meat production – FAOSTAT
Animals are attributed to the country where they are killed, not where their meat is consumed.
Last updated: November 25, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: animals  
Source: Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data

#### What you should know about this data
Additional deaths that happen during meat and dairy production prior to the slaughter, for example due to disease or accidents, are not included.

#### How this data is described by its producers
Item: Meat of rabbits and hares, fresh or chilled

Description: Meat of rabbits and hares, fresh or chilled This subclass includes: -  meat of rabbits and hares, animals of subclass 0219 1, fresh or chilled This subclass does not include: -  meat of rabbits and hares, frozen, cf. 21134 - edible offal of rabbits and hares, cf. 21159

Metric: Producing Animals/Slaughtered


### Turkeys killed for meat production – FAOSTAT
Animals are attributed to the country where they are killed, not where their meat is consumed.
Last updated: November 25, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: animals  
Source: Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data

#### What you should know about this data
Additional deaths that happen during meat and dairy production prior to the slaughter, for example due to disease or accidents, are not included.

#### How this data is described by its producers
Item: Meat of turkeys, fresh or chilled

Description: Meat of turkeys, fresh or chilled This subclass includes: -  meat of turkeys, birds of subclass 02152, fresh or chilled This subclass does not include: -  meat of turkeys, frozen, cf. 21144 - edible offal of turkey, cf. 21160

Metric: Producing Animals/Slaughtered


### Goats killed for meat production – FAOSTAT
Animals are attributed to the country where they are killed, not where their meat is consumed.
Last updated: November 25, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: animals  
Source: Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data

#### What you should know about this data
Additional deaths that happen during meat and dairy production prior to the slaughter, for example due to disease or accidents, are not included.

#### How this data is described by its producers
Item: Meat of goat, fresh or chilled

Description: Meat of goat, fresh or chilled This subclass includes: -  meat of goat, animals of subclass 02123, fresh or chilled This subclass does not include: -  meat of goat, frozen, cf. 21136 - edible offal of goat, cf. 21156

Metric: Producing Animals/Slaughtered


### Cattle killed for meat production – FAOSTAT
Animals are attributed to the country where they are killed, not where their meat is consumed.
Last updated: November 25, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: animals  
Source: Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data

#### What you should know about this data
Additional deaths that happen during meat and dairy production prior to the slaughter, for example due to disease or accidents, are not included.

#### How this data is described by its producers
Item: Meat of cattle with the bone, fresh or chilled

Description: Meat of bovine animals, fresh or chilled, with bone in. Common trade names are beef and veal. (Unofficial definition)

Metric: Producing Animals/Slaughtered


### Other land animals killed for meat production – FAOSTAT
Animals are attributed to the country where they are killed, not where their meat is consumed.
Last updated: November 25, 2026  
Next expected update: November 2027  
Date range: 1961–2024  
Unit: animals  
Source: Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data  

#### How to cite this data

Food and Agriculture Organization of the United Nations (2025) – with minor processing by Our World in Data

#### What you should know about this data
Additional deaths that happen during meat and dairy production prior to the slaughter, for example due to disease or accidents, are not included.


## Sources

These are the sources behind the data in this package. Each time series above names the ones it draws on in its citation.

### Food and Agriculture Organization of the United Nations – Production: Crops and livestock products

Crop and livestock statistics are recorded for 278 products, covering the following categories:

1) Crops primary: Cereals, Citrus Fruit, Fiber Crops, Fruit, Oil Crops, Oil Crops and Cakes in Oil Equivalent, Pulses, Roots and Tubers, Sugar Crops, Treenuts and Vegetables. Data are expressed in terms of area harvested, production quantity and yield. Cereals: Area and production data on cereals relate to crops harvested for dry grain only. Cereal crops harvested for hay or harvested green for food, feed or silage or used for grazing are therefore excluded.

2) Crops processed: Beer of barley; Cotton lint; Cottonseed; Margarine, short; Molasses; Oil, coconut (copra); Oil, cottonseed; Oil, groundnut; Oil, linseed; Oil, maize; Oil, olive, virgin; Oil, palm; Oil, palm kernel; Oil, rapeseed; Oil, safflower; Oil, sesame; Oil, soybean; Oil, sunflower; Palm kernels; Sugar Raw Centrifugal; Wine.

3) Live animals: Animals live n.e.s.; Asses; Beehives; Buffaloes; Camelids, other; Camels; Cattle; Chickens; Ducks; Geese and guinea fowls; Goats; Horses; Mules; Pigeons, other birds; Pigs; Rabbits and hares; Rodents, other; Sheep; Turkeys.

4) Livestock primary: Beeswax; Eggs (various types); Hides buffalo, fresh; Hides, cattle, fresh; Honey, natural; Meat (ass, bird nes, buffalo, camel, cattle, chicken, duck, game, goat, goose and guinea fowl, horse, mule, Meat nes, meat other camelids, Meat other rodents, pig, rabbit, sheep, turkey); Milk (buffalo, camel, cow, goat, sheep); Offals, nes; Silk-worm cocoons, reelable; Skins (goat, sheep); Snails, not sea; Wool, greasy.

5) Livestock processed: Butter (of milk from sheep, goat, buffalo, cow); Cheese (of milk from goat, buffalo, sheep, cow milk); Cheese of skimmed cow milk; Cream fresh; Ghee (cow and buffalo milk); Lard; Milk (dry buttermilk, skimmed condensed, skimmed cow, skimmed dried, skimmed evaporated, whole condensed, whole dried, whole evaporated); Silk raw; Tallow; Whey (condensed and dry); Yogurt.

Producer: Food and Agriculture Organization of the United Nations  
Published: 2025-12-31  
Retrieved on: 2026-11-23  
Retrieved from: http://www.fao.org/faostat/en/#data/QCL  
Direct download: https://bulks-faostat.fao.org/production/Production_Crops_Livestock_E_All_Data_(Normalized).zip  
License: CC BY 4.0 (https://www.fao.org/contact-us/terms/db-terms-of-use/en)  

Citation: Food and Agriculture Organization of the United Nations – Production: Crops and livestock products (2025).

    