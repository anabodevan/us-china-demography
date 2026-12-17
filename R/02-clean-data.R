
# ============================================================
# 02 - CLEAN WPP 2024 DATA
# Project: US-China Demography
# ============================================================

library(dplyr)
library(here)

# 1. Load imported datasets

indicators <- readRDS(
  here("data", "processed", "indicators_raw.rds")
)

population_age <- readRDS(
  here("data", "processed", "population_age_raw.rds")
)

# 2. Define  scope

countries <- c(
  "China",
  "United States of America"
)

start_year <- 1950
end_year <- 2100

# 3. Clean indicators

indicators_clean <- indicators %>%
  filter(
    Location %in% countries,
    Variant == "Medium",
    Time >= start_year,
    Time <= end_year
  ) %>%
  arrange(Location, Time) %>%
  select(
    Location,
    ISO3_code,
    LocID,
    Variant,
    Time,
    TPopulation1July,
    TPopulationMale1July,
    TPopulationFemale1July,
    MedianAgePop,
    TFR,
    CBR,
    CDR,
    Births,
    Deaths,
    NetMigrations,
    PopGrowthRate,
    LEx,
    LExMale,
    LExFemale
  )

# 4. Clean age-sex population data

population_age_clean <- population_age %>%
  filter(
    Location %in% countries,
    Variant == "Medium",
    Time >= start_year,
    Time <= end_year
  ) %>%
  arrange(Location, Time, AgeGrpStart) %>%
  select(
    Location,
    ISO3_code,
    LocID,
    Variant,
    Time,
    AgeGrp,
    AgeGrpStart,
    AgeGrpSpan,
    PopMale,
    PopFemale,
    PopTotal
  )

#4. Save cleaned datasets

processed_dir <- here("data", "processed")

dir.create(
  processed_dir,
  recursive = TRUE,
  showWarnings = FALSE
)

saveRDS(
  indicators_clean,
  file.path(processed_dir, "indicators_clean.rds")
)

saveRDS(
  population_age_clean,
  file.path(processed_dir, "population_age_clean.rds")
)
