# Build data/organic-vs-conventional-hashemi-2024.csv for Organic.R
#
# Source: Hashemi et al. (2024), Supplementary Data 1 (Zenodo, doi:10.5281/zenodo.11032394, CC BY 4.0), saved in
#         data/hashemi-2024/. One row per study × product, with organic and conventional values side by side for
#         each impact category (columns described in "Description of Supplementary Data 1.docx").
#
# Kept: rows with a numeric organic AND conventional value for the impact, measured per unit of food (kg, t, litre,
#       eggs…) rather than per area (ha, m2). pct_difference = (organic − conventional) / conventional × 100,
#       so negative means organic has the lower impact.

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
suppressPackageStartupMessages({ library(dplyr); library(readxl) })

raw <- suppressMessages(read_excel("data/hashemi-2024/Supplementary Data 1.xlsx", col_names = FALSE,
                                   col_types = "text", .name_repair = "minimal"))

# spreadsheet columns: value columns for organic and conventional, each preceded by Unit and Information columns
impacts <- tribble(
  ~impact,                    ~organic, ~conventional,
  "Land use",                 17,       38,
  "Greenhouse gas emissions", 20,       41,
  "Ecotoxicity",              26,       47,
  "Eutrophication",           29,       50,
  "Acidification",            35,       56
)

# numbers as text; also accepts a decimal comma ("0,52"), anything else (ranges, lists, notes) becomes NA
as_num <- function(s) suppressWarnings(as.numeric(ifelse(grepl("^-?[0-9]+,[0-9]+$", s), sub(",", ".", s), s)))
per_area <- function(fu) grepl("\\bha\\b|1ha|hectare|area|m2|\\b10 a\\b|surface|land used|farmland", tolower(fu))

studies <- raw[!is.na(as_num(raw[[3]])), ]          # data rows have a study number in column 3
out <- bind_rows(lapply(seq_len(nrow(impacts)), function(k) {
  m <- impacts[k, ]
  tibble(study          = studies[[14]],
         food_category  = studies[[4]],
         product        = studies[[5]],
         system_boundary = studies[[6]],
         functional_unit = studies[[7]],
         country        = studies[[13]],
         impact         = m$impact,
         unit           = studies[[m$organic - 2]],
         organic        = as_num(studies[[m$organic]]),
         conventional   = as_num(studies[[m$conventional]]))
})) |>
  filter(!is.na(organic), !is.na(conventional), conventional != 0, !per_area(functional_unit)) |>
  mutate(across(where(is.character), ~ trimws(gsub("\\s+", " ", .x))),
         pct_difference = round((organic - conventional) / conventional * 100, 1),
         side = case_when(pct_difference < 0 ~ "organic better",
                          pct_difference > 0 ~ "conventional better",
                          TRUE               ~ "no difference"))

write.csv(out, "data/organic-vs-conventional-hashemi-2024.csv", row.names = FALSE, fileEncoding = "UTF-8")
print(count(out, impact))
