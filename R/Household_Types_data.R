# Builds data/household_types_ipums.csv for R/Household_Types_Ranked_Area.R from IPUMS-CPS ASEC microdata,
# replacing the values digitized from the published chart.
# Source: IPUMS-CPS (https://cps.ipums.org), ASEC (March) samples cps1976_03s … cps2021_03s, household weight ASECWTH.
#
# Needs a free IPUMS account and API key (https://account.ipums.org/api_keys), set once with
#   ipumsr::set_ipums_api_key("<key>", save = TRUE)      # writes IPUMS_API_KEY to ~/.Renviron
# The extract (~1 GB unpacked) is saved in data/ipums-cps/, which is git-ignored: IPUMS terms don't allow
# redistributing the microdata. Later runs reuse the saved extract instead of submitting a new one.
#
# Each household gets one of the chart's seven types, from its members' relationship to the householder
# (rules checked in this order, first match wins):
#   one_person           householder lives alone
#   composite            anyone not related to the householder (partner, roommate, boarder, foster child)
#   extended             any relative other than spouse or own child (parent, sibling, grandchild, in-law, …)
#   married_children     householder + spouse + own children
#   married_no_children  householder + spouse only
#   single_mother/father householder (by sex) + own children, no spouse
# The published chart doesn't state its rules, so shares can differ from it by a point or two. "Own children"
# are of any age by default: that brings married couples with children to 37% in 1976, as published, while
# counting only children under 18 gives about 34%. Set CHILD_MAX_AGE to change it; older children then count
# as other relatives, making the household extended.
#
# Output: year, household_type, share_pct, households (weighted count), n (unweighted sample households).

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(ipumsr) })

YEARS <- 1976:2021
DIR <- "data/ipums-cps"
OUT <- "data/household_types_ipums.csv"
CHILD_MAX_AGE <- Inf
VARS <- c("YEAR", "SERIAL", "PERNUM", "ASECWTH", "GQ", "RELATE", "SEX", "AGE")

# ---------------------------------------------------------------------------------------------------------------
# 1. Extract: reuse the saved one, otherwise submit, wait and download (usually 10–30 minutes)
# ---------------------------------------------------------------------------------------------------------------
ddi_file <- sort(list.files(DIR, pattern = "^cps_.*\\.xml$", full.names = TRUE), decreasing = TRUE)[1]
if (is.na(ddi_file)) {
  if (Sys.getenv("IPUMS_API_KEY") == "") stop("No saved extract in ", DIR, " and no IPUMS_API_KEY; see the header.")
  dir.create(DIR, showWarnings = FALSE, recursive = TRUE)
  samples <- paste0("cps", YEARS, "_03s")
  missing <- setdiff(samples, get_sample_info("cps")$name)
  if (length(missing)) stop("Samples not offered by IPUMS: ", paste(missing, collapse = ", "))
  extract <- define_extract_micro("cps", description = "Household types, ASEC 1976-2021", samples = samples, variables = VARS) |>
    submit_extract() |>
    wait_for_extract()
  ddi_file <- download_extract(extract, download_dir = DIR)
}
message("Reading ", ddi_file)
ddi <- read_ipums_ddi(ddi_file)
persons <- read_ipums_micro(ddi, vars = all_of(VARS), verbose = FALSE) |> filter(YEAR %in% YEARS)

# ---------------------------------------------------------------------------------------------------------------
# 2. Relationship groups from RELATE codes, checked against the extract's own value labels
# ---------------------------------------------------------------------------------------------------------------
# IPUMS codes relationships in blocks: 0101 householder, 02xx spouse, 03xx child, 04xx–10xx other relatives,
# 11xx–12xx non-relatives, 9xxx unknown. Older samples use fewer codes (e.g. "partner/roommate" before 1995).
relate_group <- function(code) case_when(
  code == 101 ~ "head", code %/% 100 == 2 ~ "spouse", code %/% 100 == 3 ~ "child",
  code >= 400 & code < 1100 ~ "relative", code >= 1100 & code < 1300 ~ "nonrelative", code >= 9000 ~ "unknown")
LABEL_CHECK <- c(head = "head|householder", spouse = "spouse|wife|husband", child = "child",
                 relative = "relative|parent|sibling|brother|sister|grand|in-law|nephew|niece|aunt|uncle|cousin",
                 nonrelative = "nonrelative|partner|roommate|housemate|roomer|boarder|lodger|foster",
                 unknown = "unknown|niu|armed forces")

labels <- ipums_val_labels(persons$RELATE) |> filter(val %in% unique(persons$RELATE)) |>
  mutate(group = relate_group(val), ok = mapply(grepl, LABEL_CHECK[group], lbl, ignore.case = TRUE))
if (any(is.na(labels$group) | !labels$ok)) {
  print(as.data.frame(labels)); stop("RELATE codes above don't fit the expected groups; update relate_group().")
}
sex_lbl <- ipums_val_labels(persons$SEX)
stopifnot(grepl("^male", sex_lbl$lbl[sex_lbl$val == 1], ignore.case = TRUE),
          grepl("^female", sex_lbl$lbl[sex_lbl$val == 2], ignore.case = TRUE))
gq_households <- with(ipums_val_labels(persons$GQ), val[grepl("^households?$", lbl, ignore.case = TRUE)])
stopifnot(length(gq_households) == 1)

# ---------------------------------------------------------------------------------------------------------------
# 3. Classify households
# ---------------------------------------------------------------------------------------------------------------
classify_households <- function(persons, child_max_age = CHILD_MAX_AGE) {
  persons |>
    mutate(group = relate_group(zap_labels(RELATE)),
           group = ifelse(group == "child" & AGE > child_max_age, "relative", group)) |>
    group_by(YEAR, SERIAL) |>
    summarise(weight = ASECWTH[group == "head"][1], head_sex = zap_labels(SEX[group == "head"][1]),
              size = n(), heads = sum(group == "head"), spouse = any(group == "spouse"), child = any(group == "child"),
              relative = any(group == "relative"), nonrelative = any(group == "nonrelative"),
              unknown = any(group == "unknown"), .groups = "drop") |>
    mutate(household_type = case_when(
      heads != 1 | unknown ~ NA_character_,
      size == 1 ~ "one_person",
      nonrelative ~ "composite",
      relative ~ "extended",
      spouse & child ~ "married_children",
      spouse ~ "married_no_children",
      child & head_sex == 1 ~ "single_father",
      child & head_sex == 2 ~ "single_mother"))
}

households <- persons |> filter(zap_labels(GQ) == gq_households) |> classify_households()

# Households with no single householder or with a member of unknown relationship are left out.
dropped <- households |> group_by(YEAR) |> summarise(pct = 100 * mean(is.na(household_type)))
message(sprintf("Households left unclassified: %.2f%% at most in one year (%d)",
                max(dropped$pct), dropped$YEAR[which.max(dropped$pct)]))

# Shares use the household weight. The 2014 ASEC holds two subsamples (HFLAG), each weighted to the full
# population; shares are unaffected by pooling them.
shares <- households |>
  filter(!is.na(household_type)) |>
  group_by(year = as.integer(YEAR), household_type) |>
  summarise(households = sum(weight), n = n(), .groups = "drop_last") |>
  mutate(share_pct = round(100 * households / sum(households), 2), households = round(households)) |>
  ungroup() |>
  select(year, household_type, share_pct, households, n) |>
  arrange(year, desc(share_pct))
stopifnot(n_distinct(shares$household_type) == 7, all(table(shares$year) == 7))
write.csv(shares, OUT, row.names = FALSE)
message("Wrote ", OUT)

# ---------------------------------------------------------------------------------------------------------------
# 4. Compare with the digitized values from the published chart
# ---------------------------------------------------------------------------------------------------------------
digitized <- read.csv("data/household_types_digitized.csv")
cmp <- inner_join(shares, digitized, by = c("year", "household_type"), suffix = c("", "_digitized")) |>
  mutate(diff = share_pct - share_pct_digitized)
print(cmp |> group_by(household_type) |>
        summarise(`1976` = sprintf("%.1f vs %.1f", share_pct[year == 1976], share_pct_digitized[year == 1976]),
                  `2021` = sprintf("%.1f vs %.1f", share_pct[year == 2021], share_pct_digitized[year == 2021]),
                  mean_abs_diff = round(mean(abs(diff)), 2), max_abs_diff = round(max(abs(diff)), 2)) |>
        arrange(desc(mean_abs_diff)), n = Inf)
