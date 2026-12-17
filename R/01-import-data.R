
# ============================================================
# US-CHINA DEMOGRAPHY
# 01 - Import raw demographic data
# Source: UN World Population Prospects 2024
# ============================================================

# 1. Load packages

library(readr)
library(dplyr)
library(here)

# 2. Define data directories

raw_dir <- here("data", "raw")
processed_dir <- here("data", "processed")

dir.create(raw_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(processed_dir, recursive = TRUE, showWarnings = FALSE)

# 3. Define UN dataset URLs

url_indicators <- paste0(
  "https://population.un.org/wpp/assets/Excel%20Files/",
  "1_Indicator%20(Standard)/CSV_FILES/",
  "WPP2024_Demographic_Indicators_Medium.csv.gz"
)

url_population <- paste0(
  "https://population.un.org/wpp/assets/Excel%20Files/",
  "1_Indicator%20(Standard)/CSV_FILES/",
  "WPP2024_PopulationByAge5GroupSex_Medium.csv.gz"
)

# 4. Download datasets

download.file(
  url_indicators,
  destfile = file.path(
    raw_dir,
    "WPP2024_Demographic_Indicators_Medium.csv.gz"
  ),
  mode = "wb"
)

download.file(
  url_population,
  destfile = file.path(
    raw_dir,
    "WPP2024_PopulationByAge5GroupSex_Medium.csv.gz"
  ),
  mode = "wb"
)

# 5. Import datasets

indicators <- read_csv(
  file.path(
    raw_dir,
    "WPP2024_Demographic_Indicators_Medium.csv.gz"
  ),
  show_col_types = FALSE
)

population_age <- read_csv(
  file.path(
    raw_dir,
    "WPP2024_PopulationByAge5GroupSex_Medium.csv.gz"
  ),
  show_col_types = FALSE
)

# 6. Save imported objects ------------------------------------

saveRDS(
  indicators,
  file.path(processed_dir, "indicators_raw.rds")
)

saveRDS(
  population_age,
  file.path(processed_dir, "population_age_raw.rds")
)
