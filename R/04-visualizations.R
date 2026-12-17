# ============================================================
# 04 - VISUALIZATION
# Project: US-China Demography
# ============================================================

library(ggplot2)
library(dplyr)
library(hrbrthemes)
library(here)

# Load modeled data
us_scenarios_long <- readRDS(
  here("data", "processed", "us_scenarios_long.rds")
)

# Create figures folder
dir.create(
  here("figures"),
  showWarnings = FALSE
)

# Convert population from thousands to millions
us_scenarios_long <- us_scenarios_long %>%
  mutate(population_millions = population / 1000)

#### US POPULATION UNDER ALTERNATIVE SCENARIOS

# Set scenario order
us_scenarios_long$scenario <- factor(
  us_scenarios_long$scenario,
  levels = c(
    "UN Medium",
    "Historical net migration (574k)",
    "Zero net migration"
  )
)

# Population projection chart
us_population_plot <- ggplot(
  us_scenarios_long,
  aes(
    x = Time,
    y = population_millions,
    color = scenario
  )
) +
  geom_line(linewidth = 1.1) +
  scale_color_flexoki_light() +
  scale_x_continuous(
    breaks = seq(2025, 2100, by = 15)
  ) +
  labs(
    title = "US Population Under Alternative Migration Scenarios",
    subtitle = "Population projections, 2025–2100",
    x = NULL,
    y = "Population (millions)",
    color = NULL,
    caption = paste(
      "Source: UN World Population Prospects 2024.",
      "Counterfactual scenarios hold annual births and deaths",
      "at UN Medium values."
    )
  ) +
  theme_ipsum_rc() +
  theme(
    legend.position = "bottom",
    plot.title = element_text(face = "bold"),
    plot.caption = element_text(hjust = 0)
  )

# Display chart
print(us_population_plot)

# Save chart
ggsave(
  filename = here("figures", "us_population_scenarios.png"),
  plot = us_population_plot,
  width = 10,
  height = 6,
  dpi = 300
)

### US-CHINA AGING COMPARISON

# Median age

median_age <- indicators %>%
  filter(
    Location %in%
      c(
        "United States of America",
        "China"
      ),
    Time >= 2025,
    Time <= 2100
  ) %>%
  mutate(
    Location = as.character(Location),
    country = recode(
      Location,
      "United States of America" = "United States",
      "China" = "China"
    )
  )

median_age_plot <- ggplot(
  median_age,
  aes(
    x = Time,
    y = MedianAgePop,
    color = country
  )
) +
  geom_line(linewidth = 1.1) +
  scale_color_flexoki_light() +
  scale_x_continuous(
    breaks = seq(2025, 2100, by = 15)
  ) +
  labs(
    title = "The Aging of the US and China",
    subtitle = "Median age of the population, 2025–2100",
    x = NULL,
    y = "Median age (years)",
    color = NULL,
    caption = "Source: UN World Population Prospects 2024."
  ) +
  theme_ipsum_rc() +
  theme(
    legend.position = "bottom",
    plot.caption = element_text(hjust = 0)
  )

# +65 populaton

aging_indicators <- population_age %>%
  filter(
    Location %in% c(
      "United States of America",
      "China"
    ),
    Time >= 2025,
    Time <= 2100
  ) %>%
  mutate(
    Location = as.character(Location)
  ) %>%
  group_by(Location, Time) %>%
  summarise(
    total_population = sum(PopTotal, na.rm = TRUE),

    population_65_plus = sum(
      PopTotal[AgeGrpStart >= 65],
      na.rm = TRUE
    ),

    population_15_64 = sum(
      PopTotal[AgeGrpStart >= 15 & AgeGrpStart < 65],
      na.rm = TRUE
    ),

    .groups = "drop"
  ) %>%
  mutate(
    share_65_plus = population_65_plus /
      total_population * 100,

    old_age_dependency = population_65_plus /
      population_15_64 * 100,

    country = recode(
      Location,
      "United States of America" = "United States",
      "China" = "China"
    )
  )

aging_share_plot <- ggplot(
  aging_indicators,
  aes(
    x = Time,
    y = share_65_plus,
    color = country
  )
) +
  geom_line(linewidth = 1.1) +
  scale_color_flexoki_light() +
  scale_x_continuous(
    breaks = seq(2025, 2100, by = 15)
  ) +
  labs(
    title = "A Growing Share of Older People",
    subtitle = "Population aged 65 and over, 2025–2100",
    x = NULL,
    y = "Population aged 65+ (%)",
    color = NULL,
    caption = "Source: UN World Population Prospects 2024."
  ) +
  theme_ipsum_rc() +
  theme(
    legend.position = "bottom",
    plot.caption = element_text(hjust = 0)
  )

# Depedency

dependency_plot <- ggplot(
  aging_indicators,
  aes(
    x = Time,
    y = old_age_dependency,
    color = country
  )
) +
  geom_line(linewidth = 1.1) +
  scale_color_flexoki_light() +
  scale_x_continuous(
    breaks = seq(2025, 2100, by = 15)
  ) +
  labs(
    title = "The Old-Age Dependency Ratio",
    subtitle = "People aged 65+ per 100 people aged 15–64",
    x = NULL,
    y = "People aged 65+ per 100 people aged 15–64",
    color = NULL,
    caption = "Source: UN World Population Prospects 2024."
  ) +
  theme_ipsum_rc() +
  theme(
    legend.position = "bottom",
    plot.caption = element_text(hjust = 0)
  )

# Print plots

print(median_age_plot)
print(aging_share_plot)
print(dependency_plot)

# Save median age comparison
ggsave(
  filename = here("figures", "median_age_comparison.png"),
  plot = median_age_plot,
  width = 10,
  height = 6,
  dpi = 300
)

# Save population aged 65+
ggsave(
  filename = here("figures", "population_65_plus.png"),
  plot = aging_share_plot,
  width = 10,
  height = 6,
  dpi = 300
)

# Save old-age dependency ratio
ggsave(
  filename = here("figures", "old_age_dependency.png"),
  plot = dependency_plot,
  width = 10,
  height = 6,
  dpi = 300
)
