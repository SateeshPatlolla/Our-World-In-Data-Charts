# Who Americans spend their time with, by age and gender - Data package

This data package contains the data that powers the chart ["Who Americans spend their time with, by age and gender"](https://ourworldindata.org/grapher/time-spent-alone-by-age-and-gender?v=1&csvType=full&useColumnShortNames=false) on the Our World in Data website.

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


### With family
Time spent with family, by gender and age. This data is measured in hours per day and based on averages from surveys in the United States between 2010 and 2024.
Last updated: March 10, 2026  
Next expected update: March 2027  
Date range: 15–85  
Unit: hours per day  
Source: U.S. Bureau of Labor Statistics (2025) – with major processing by Our World in Data  

#### How to cite this data

U.S. Bureau of Labor Statistics (2025) – with major processing by Our World in Data

#### What you should know about this data
- This data is based on the American Time Use Survey (ATUS), which is conducted by the U.S. Bureau of Labor Statistics. This is an annual, cross-sectional survey that measures how people spend their time and who they spend it with.
- The question is phrased as "Who was with in the room with you?" or "Who accompanied you?". If people are on a phone or video call, they are not counted as being with someone, unless someone else is in the room with them.
- We pool the ATUS data from 2010 to 2024 and then calculate averages for each age group.
- We have combined some categories for presentation purposes: "children" include related and household children under 18, grandchildren and other related children under 18, "friends" include roommates or lodgers and "partner" includes spouses, boy-/girlfriends, and co-habiting partners.
- Time spent with multiple people can be counted more than once (e.g., attending a party with friends and partner counts toward both "friends" and "partner").
- The "Other" category includes all other relationships not covered by the other categories, such as neighbors, customers or non-related, non-household children.
- Since this is a cross-sectional survey, it queries a new sample from the U.S. population every year. This means that we are actually seeing the result of two underlying trends: the effect of aging on social connections, but also the effect of cohort trends. Different generations have different experiences, preferences and social norms, which are reflected in the data.
- All individuals aged 80-84 are included in the "age 80" category.

#### Notes on our processing step for this indicator
- Data points have been weighted to make them more representative of the population with the survey weights provided by ATUS in the original data.
- Data for 2020 is excluded, since the American Time Use Survey was not conducted during the period March 18, 2020 to May 9, 2020. Therefore data collected for 2020 is not representative of the entire year.
- The visual presentation and data processing has been adapted from Lindberg (2017). You can find the original script here: https://gist.github.com/halhen/d969234077c9b70df4c4b8dd902bea38.


### With friends
Time spent with friends, by gender and age. This data is measured in hours per day and based on averages from surveys in the United States between 2010 and 2024.
Last updated: March 10, 2026  
Next expected update: March 2027  
Date range: 15–85  
Unit: hours per day  
Source: U.S. Bureau of Labor Statistics (2025) – with major processing by Our World in Data  

#### How to cite this data

U.S. Bureau of Labor Statistics (2025) – with major processing by Our World in Data

#### What you should know about this data
- This data is based on the American Time Use Survey (ATUS), which is conducted by the U.S. Bureau of Labor Statistics. This is an annual, cross-sectional survey that measures how people spend their time and who they spend it with.
- The question is phrased as "Who was with in the room with you?" or "Who accompanied you?". If people are on a phone or video call, they are not counted as being with someone, unless someone else is in the room with them.
- We pool the ATUS data from 2010 to 2024 and then calculate averages for each age group.
- We have combined some categories for presentation purposes: "children" include related and household children under 18, grandchildren and other related children under 18, "friends" include roommates or lodgers and "partner" includes spouses, boy-/girlfriends, and co-habiting partners.
- Time spent with multiple people can be counted more than once (e.g., attending a party with friends and partner counts toward both "friends" and "partner").
- The "Other" category includes all other relationships not covered by the other categories, such as neighbors, customers or non-related, non-household children.
- Since this is a cross-sectional survey, it queries a new sample from the U.S. population every year. This means that we are actually seeing the result of two underlying trends: the effect of aging on social connections, but also the effect of cohort trends. Different generations have different experiences, preferences and social norms, which are reflected in the data.
- All individuals aged 80-84 are included in the "age 80" category.

#### Notes on our processing step for this indicator
- Data points have been weighted to make them more representative of the population with the survey weights provided by ATUS in the original data.
- Data for 2020 is excluded, since the American Time Use Survey was not conducted during the period March 18, 2020 to May 9, 2020. Therefore data collected for 2020 is not representative of the entire year.
- The visual presentation and data processing has been adapted from Lindberg (2017). You can find the original script here: https://gist.github.com/halhen/d969234077c9b70df4c4b8dd902bea38.


### With coworkers
Time spent with co-workers, by gender and age. This data is measured in hours per day and based on averages from surveys in the United States between 2010 and 2024.
Last updated: March 10, 2026  
Next expected update: March 2027  
Date range: 15–85  
Unit: hours per day  
Source: U.S. Bureau of Labor Statistics (2025) – with major processing by Our World in Data  

#### How to cite this data

U.S. Bureau of Labor Statistics (2025) – with major processing by Our World in Data

#### What you should know about this data
- This data is based on the American Time Use Survey (ATUS), which is conducted by the U.S. Bureau of Labor Statistics. This is an annual, cross-sectional survey that measures how people spend their time and who they spend it with.
- The question is phrased as "Who was with in the room with you?" or "Who accompanied you?". If people are on a phone or video call, they are not counted as being with someone, unless someone else is in the room with them.
- We pool the ATUS data from 2010 to 2024 and then calculate averages for each age group.
- We have combined some categories for presentation purposes: "children" include related and household children under 18, grandchildren and other related children under 18, "friends" include roommates or lodgers and "partner" includes spouses, boy-/girlfriends, and co-habiting partners.
- Time spent with multiple people can be counted more than once (e.g., attending a party with friends and partner counts toward both "friends" and "partner").
- The "Other" category includes all other relationships not covered by the other categories, such as neighbors, customers or non-related, non-household children.
- Since this is a cross-sectional survey, it queries a new sample from the U.S. population every year. This means that we are actually seeing the result of two underlying trends: the effect of aging on social connections, but also the effect of cohort trends. Different generations have different experiences, preferences and social norms, which are reflected in the data.
- All individuals aged 80-84 are included in the "age 80" category.

#### Notes on our processing step for this indicator
- Data points have been weighted to make them more representative of the population with the survey weights provided by ATUS in the original data.
- Data for 2020 is excluded, since the American Time Use Survey was not conducted during the period March 18, 2020 to May 9, 2020. Therefore data collected for 2020 is not representative of the entire year.
- The visual presentation and data processing has been adapted from Lindberg (2017). You can find the original script here: https://gist.github.com/halhen/d969234077c9b70df4c4b8dd902bea38.


### With partner
Time spent with partner, by gender and age. This data is measured in hours per day and based on averages from surveys in the United States between 2010 and 2024.
Last updated: March 10, 2026  
Next expected update: March 2027  
Date range: 15–85  
Unit: hours per day  
Source: U.S. Bureau of Labor Statistics (2025) – with major processing by Our World in Data  

#### How to cite this data

U.S. Bureau of Labor Statistics (2025) – with major processing by Our World in Data

#### What you should know about this data
- This data is based on the American Time Use Survey (ATUS), which is conducted by the U.S. Bureau of Labor Statistics. This is an annual, cross-sectional survey that measures how people spend their time and who they spend it with.
- The question is phrased as "Who was with in the room with you?" or "Who accompanied you?". If people are on a phone or video call, they are not counted as being with someone, unless someone else is in the room with them.
- We pool the ATUS data from 2010 to 2024 and then calculate averages for each age group.
- We have combined some categories for presentation purposes: "children" include related and household children under 18, grandchildren and other related children under 18, "friends" include roommates or lodgers and "partner" includes spouses, boy-/girlfriends, and co-habiting partners.
- Time spent with multiple people can be counted more than once (e.g., attending a party with friends and partner counts toward both "friends" and "partner").
- The "Other" category includes all other relationships not covered by the other categories, such as neighbors, customers or non-related, non-household children.
- Since this is a cross-sectional survey, it queries a new sample from the U.S. population every year. This means that we are actually seeing the result of two underlying trends: the effect of aging on social connections, but also the effect of cohort trends. Different generations have different experiences, preferences and social norms, which are reflected in the data.
- All individuals aged 80-84 are included in the "age 80" category.

#### Notes on our processing step for this indicator
- Data points have been weighted to make them more representative of the population with the survey weights provided by ATUS in the original data.
- Data for 2020 is excluded, since the American Time Use Survey was not conducted during the period March 18, 2020 to May 9, 2020. Therefore data collected for 2020 is not representative of the entire year.
- The visual presentation and data processing has been adapted from Lindberg (2017). You can find the original script here: https://gist.github.com/halhen/d969234077c9b70df4c4b8dd902bea38.


### With children
Time spent with children, by gender and age. This data is measured in hours per day and based on averages from surveys in the United States between 2010 and 2024.
Last updated: March 10, 2026  
Next expected update: March 2027  
Date range: 15–85  
Unit: hours per day  
Source: U.S. Bureau of Labor Statistics (2025) – with major processing by Our World in Data  

#### How to cite this data

U.S. Bureau of Labor Statistics (2025) – with major processing by Our World in Data

#### What you should know about this data
- This data is based on the American Time Use Survey (ATUS), which is conducted by the U.S. Bureau of Labor Statistics. This is an annual, cross-sectional survey that measures how people spend their time and who they spend it with.
- The question is phrased as "Who was with in the room with you?" or "Who accompanied you?". If people are on a phone or video call, they are not counted as being with someone, unless someone else is in the room with them.
- We pool the ATUS data from 2010 to 2024 and then calculate averages for each age group.
- We have combined some categories for presentation purposes: "children" include related and household children under 18, grandchildren and other related children under 18, "friends" include roommates or lodgers and "partner" includes spouses, boy-/girlfriends, and co-habiting partners.
- Time spent with multiple people can be counted more than once (e.g., attending a party with friends and partner counts toward both "friends" and "partner").
- The "Other" category includes all other relationships not covered by the other categories, such as neighbors, customers or non-related, non-household children.
- Since this is a cross-sectional survey, it queries a new sample from the U.S. population every year. This means that we are actually seeing the result of two underlying trends: the effect of aging on social connections, but also the effect of cohort trends. Different generations have different experiences, preferences and social norms, which are reflected in the data.
- All individuals aged 80-84 are included in the "age 80" category.

#### Notes on our processing step for this indicator
- Data points have been weighted to make them more representative of the population with the survey weights provided by ATUS in the original data.
- Data for 2020 is excluded, since the American Time Use Survey was not conducted during the period March 18, 2020 to May 9, 2020. Therefore data collected for 2020 is not representative of the entire year.
- The visual presentation and data processing has been adapted from Lindberg (2017). You can find the original script here: https://gist.github.com/halhen/d969234077c9b70df4c4b8dd902bea38.


### Alone
Time spent alone, by gender and age. This data is measured in hours per day and based on averages from surveys in the United States between 2010 and 2024.
Last updated: March 10, 2026  
Next expected update: March 2027  
Date range: 15–85  
Unit: hours per day  
Source: U.S. Bureau of Labor Statistics (2025) – with major processing by Our World in Data  

#### How to cite this data

U.S. Bureau of Labor Statistics (2025) – with major processing by Our World in Data

#### What you should know about this data
- This data is based on the American Time Use Survey (ATUS), which is conducted by the U.S. Bureau of Labor Statistics. This is an annual, cross-sectional survey that measures how people spend their time and who they spend it with.
- The question is phrased as "Who was with in the room with you?" or "Who accompanied you?". If people are on a phone or video call, they are not counted as being with someone, unless someone else is in the room with them.
- We pool the ATUS data from 2010 to 2024 and then calculate averages for each age group.
- We have combined some categories for presentation purposes: "children" include related and household children under 18, grandchildren and other related children under 18, "friends" include roommates or lodgers and "partner" includes spouses, boy-/girlfriends, and co-habiting partners.
- Time spent with multiple people can be counted more than once (e.g., attending a party with friends and partner counts toward both "friends" and "partner").
- The "Other" category includes all other relationships not covered by the other categories, such as neighbors, customers or non-related, non-household children.
- Since this is a cross-sectional survey, it queries a new sample from the U.S. population every year. This means that we are actually seeing the result of two underlying trends: the effect of aging on social connections, but also the effect of cohort trends. Different generations have different experiences, preferences and social norms, which are reflected in the data.
- All individuals aged 80-84 are included in the "age 80" category.

#### Notes on our processing step for this indicator
- Data points have been weighted to make them more representative of the population with the survey weights provided by ATUS in the original data.
- Data for 2020 is excluded, since the American Time Use Survey was not conducted during the period March 18, 2020 to May 9, 2020. Therefore data collected for 2020 is not representative of the entire year.
- The visual presentation and data processing has been adapted from Lindberg (2017). You can find the original script here: https://gist.github.com/halhen/d969234077c9b70df4c4b8dd902bea38.


## Sources

These are the sources behind the data in this package. Each time series above names the ones it draws on in its citation.

### U.S. Bureau of Labor Statistics – American Time Use Survey

The American Time Use Survey (ATUS) measures the amount of time people spend doing various activities, such as paid work, childcare, volunteering, and socializing. It provides nationally representative estimates of how, where, and with whom Americans spend their time, and is the only federal survey providing data on the full range of nonmarket activities, from childcare to volunteering.

Producer: U.S. Bureau of Labor Statistics  
Published: 2025-06-26  
Retrieved on: 2026-03-10  
Retrieved from: https://www.bls.gov/tus/data/datafiles-0324.htm  
Direct download: https://www.bls.gov/tus/datafiles/atussum-0324.zip  
License: Public Domain (https://www.bls.gov/opub/copyright-information.htm)  

Citation: American Time Use Survey, U.S. Bureau of Labor Statistics, https://www.bls.gov/tus/, 2025.

    