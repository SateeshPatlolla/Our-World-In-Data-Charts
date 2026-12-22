# Builds data/europe_population_by_age_sex_1950_2100.csv for R/Europe_Population_Pyramid.R.
# Source: UN World Population Prospects 2024 via the wpp2024 R package (https://github.com/PPgp/wpp2024).
#   popAge1dt      estimates by single year of age and sex, 1949–2023
#   popprojAge1dt  projections, medium variant, 2024–2100
#   UNlocations    location codes and names
# The whole package is ~1 GB unpacked, so only these three files are downloaded (~50 MB) into data/wpp2024/,
# which is git-ignored. Later runs reuse them.
#
# Locations: Europe (UN region 908) and the five most populous European countries in 2023.
# Output: location, year, age (0–100, 100 = 100+), popM, popF in thousands; the same columns as
# data/world_population_by_age_sex_1950_2100.csv plus `location`.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages(library(dplyr))

DIR <- "data/wpp2024"
OUT <- "data/europe_population_by_age_sex_1950_2100.csv"
BASE <- "https://raw.githubusercontent.com/PPgp/wpp2024/main/data/"
EUROPE <- 908
N_COUNTRIES <- 5

dir.create(DIR, showWarnings = FALSE, recursive = TRUE)
for (f in c("popAge1dt.rda", "popprojAge1dt.rda", "UNlocations.txt")) {
  path <- file.path(DIR, f)
  if (!file.exists(path)) { options(timeout = max(600, getOption("timeout"))); download.file(paste0(BASE, f), path, mode = "wb") }
}
load_rda <- function(f) { e <- new.env(); load(file.path(DIR, f), e); as.data.frame(get(ls(e)[1], e)) }
estimates   <- load_rda("popAge1dt.rda")
projections <- load_rda("popprojAge1dt.rda")
locations   <- read.delim(file.path(DIR, "UNlocations.txt"))

pop <- bind_rows(select(estimates, country_code, year, age, popM, popF),
                 select(projections, country_code, year, age, popM, popF) |> mutate(year = as.integer(year))) |>   # stored as text
  filter(year >= 1950, year <= 2100)

# European countries (location_type 4) whose region is in Europe; rank them by 2023 population
countries <- locations |> filter(location_type == 4, area_code == EUROPE)
top <- pop |> filter(year == 2023, country_code %in% countries$country_code) |>
  count(country_code, wt = popM + popF, name = "pop") |> slice_max(pop, n = N_COUNTRIES) |> pull(country_code)

codes <- c(EUROPE, top)
out <- pop |>
  filter(country_code %in% codes) |>
  mutate(location = locations$name[match(country_code, locations$country_code)],
         location = factor(location, levels = locations$name[match(codes, locations$country_code)])) |>
  arrange(location, year, age) |>
  transmute(location = as.character(location), year, age, popM = round(popM, 3), popF = round(popF, 3))

stopifnot(!anyNA(out), all(count(out, location, year)$n == 101), n_distinct(out$year) == 151)
write.csv(out, OUT, row.names = FALSE)
message("Wrote ", OUT, ": ", paste(unique(out$location), collapse = ", "))
