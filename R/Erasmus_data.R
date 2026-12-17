# Builds the two input dataframes for R/Erasmus_Mobility.R from the TidyTuesday Erasmus file (2022-03-08).
# Source: https://github.com/rfordatascience/tidytuesday/tree/main/data/2022/2022-03-08 (Erasmus+ youth meetings, KA347,
# academic years 2014-15 to 2019-20; one row per group of participants).
#
# Outputs, shaped like the 1901 census inputs:
#   data/erasmus_flows.csv      origin × destination: participants sent abroad by each sending country, per hosting country
#   data/erasmus_countries.csv  sending countries in clockwise order, with the sector angle (1° = total / 360 participants)
#
# Only cross-border mobility is kept (sending ≠ receiving country): domestic meetings are 94% of all participants and
# would swamp every sector. Sectors are the 16 largest senders (65% of cross-border participants); destinations are the
# 15 largest hosts of those senders plus "Other".

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages(library(dplyr))

URL <- "https://raw.githubusercontent.com/rfordatascience/tidytuesday/main/data/2022/2022-03-08/erasmus.csv"
N_ORIGINS <- 16; N_DEST <- 15

NAMES <- c(AT = "Austria", BE = "Belgium", BG = "Bulgaria", CY = "Cyprus", CZ = "Czechia", DE = "Germany", DK = "Denmark",
           EE = "Estonia", EL = "Greece", ES = "Spain", FI = "Finland", FR = "France", HR = "Croatia", HU = "Hungary",
           IE = "Ireland", IS = "Iceland", IT = "Italy", LI = "Liechtenstein", LT = "Lithuania", LU = "Luxembourg",
           LV = "Latvia", MK = "North Macedonia", MT = "Malta", NL = "Netherlands", NO = "Norway", PL = "Poland",
           PT = "Portugal", RO = "Romania", RS = "Serbia", SE = "Sweden", SI = "Slovenia", SK = "Slovakia", TR = "Turkey",
           UK = "United Kingdom")

# clockwise around the map from the north-west, like the compartments on the 1901 plate
CLOCKWISE <- c("UK", "NL", "BE", "DE", "SE", "PL", "CZ", "AT", "HU", "RO", "BG", "TR", "EL", "IT", "ES", "FR")

abroad <- read.csv(URL) |>
  filter(sending_country_code != receiving_country_code) |>
  count(origin = sending_country_code, destination = receiving_country_code, wt = participants, name = "participants")

origins <- abroad |> count(origin, wt = participants, name = "abroad") |> slice_max(abroad, n = N_ORIGINS)
stopifnot(setequal(origins$origin, CLOCKWISE))

flows <- abroad |> filter(origin %in% CLOCKWISE)
hosts <- flows |> count(destination, wt = participants, sort = TRUE) |> slice_head(n = N_DEST) |> pull(destination)

# destinations stacked from the centre outward: largest host first, "Other" outermost
flows <- flows |>
  mutate(destination = ifelse(destination %in% hosts, NAMES[destination], "Other"),
         destination_order = ifelse(destination == "Other", N_DEST + 1, match(destination, NAMES[hosts]))) |>
  count(origin, destination, destination_order, wt = participants, name = "participants") |>
  mutate(origin_order = match(origin, CLOCKWISE), origin = NAMES[origin]) |>
  tidyr::complete(tidyr::nesting(origin, origin_order), tidyr::nesting(destination, destination_order),
                  fill = list(participants = 0)) |>
  arrange(origin_order, destination_order) |>
  select(origin, origin_order, destination, destination_order, participants)

dms <- function(deg) { m <- round(deg * 60); sprintf("%d°%d′", m %/% 60, m %% 60) }
countries <- origins |>
  mutate(order = match(origin, CLOCKWISE), origin = NAMES[origin], angle_deg = 360 * abroad / sum(abroad),
         angle_label = dms(angle_deg)) |>
  arrange(order) |>
  select(origin, order, angle_label, angle_deg, abroad)

write.csv(flows, "data/erasmus_flows.csv", row.names = FALSE)
write.csv(countries, "data/erasmus_countries.csv", row.names = FALSE)
