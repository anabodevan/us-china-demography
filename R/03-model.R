
# ============================================================
# 03 - DEMOGRAPHIC SCENARIOS
# Project: US-China Demography
# ============================================================

library(dplyr)
library(here)

# 1. Load cleaned data

indicators_clean <- readRDS(
  here("data", "processed", "indicators_clean.rds")
)

# 2. Select US baseline

us_baseline <- indicators_clean %>%
  filter(
    Location == "United States of America",
    Time >= 2025,
    Time <= 2100
  ) %>%
  arrange(Time)

# 3. Define migration scenarios

historical_net_migration <- 574  # Thousands of people/year

# 4. Calculate population scenarios

us_scenarios <- us_baseline %>%
  mutate(
    # UN baseline
    population_un = TPopulation1July,

    # Population under historical net migration
    population_historical = NA_real_,

    # Population under zero net migration
    population_zero = NA_real_
  )

# Set initial population (2025)
us_scenarios$population_historical[1] <-
  us_scenarios$population_un[1]

us_scenarios$population_zero[1] <-
  us_scenarios$population_un[1]

# Calculate counterfactual population from 2026 onward
for (i in 2:nrow(us_scenarios)) {

  # Historical migration scenario
  us_scenarios$population_historical[i] <-
    us_scenarios$population_historical[i - 1] +
    us_scenarios$Births[i] -
    us_scenarios$Deaths[i] +
    historical_net_migration

  # Zero migration scenario
  us_scenarios$population_zero[i] <-
    us_scenarios$population_zero[i - 1] +
    us_scenarios$Births[i] -
    us_scenarios$Deaths[i]
}

# 5. Reshape results ------------------------------------------

us_scenarios_long <- bind_rows(
  us_scenarios %>%
    transmute(
      Time,
      scenario = "UN Medium",
      population = population_un
    ),

  us_scenarios %>%
    transmute(
      Time,
      scenario = "Historical net migration (574k)",
      population = population_historical
    ),

  us_scenarios %>%
    transmute(
      Time,
      scenario = "Zero net migration",
      population = population_zero
    )
)

# 6. Save results

saveRDS(
  us_scenarios,
  here("data", "processed", "us_scenarios.rds")
)

saveRDS(
  us_scenarios_long,
  here("data", "processed", "us_scenarios_long.rds")
)
