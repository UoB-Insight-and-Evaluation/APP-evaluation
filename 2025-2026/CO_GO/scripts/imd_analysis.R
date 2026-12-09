########################################################
# IMD OFFER RATE ANALYSIS
#
# PURPOSE:
# Assess whether changes in Offer Rates between
# 2025/26 and 2026/27 differed according to IMD group.
#
# OUTPUTS:
# - Logistic regression models
# - Interaction tests
# - Estimated marginal means (Offer Rates)
# - Difference-in-differences comparisons
# - Summary workbook
# - Publication-ready figures
########################################################

########################################################
# 1. SETUP
########################################################

library(tidyverse)
library(emmeans)
library(openxlsx)

########################################################
# 2. LOAD DATA
########################################################

dat <- read_csv("dummy_imd_applications_offers.csv")

########################################################
# 3. CREATE VARIABLES
########################################################

dat <- dat %>%
  mutate(
    
    year = factor(`Entry year at end of cycle`),
    
    quintile = factor(
      IMD_QUINTILE,
      levels = c(1, 2, 3, 4, 5),
      labels = c("Q1", "Q2", "Q3", "Q4", "Q5")
    ),
    
    group3 = case_when(
      IMD_QUINTILE == 1 ~ "Q1",
      IMD_QUINTILE == 2 ~ "Q2",
      TRUE ~ "Q3_5"
    ),
    
    group2 = case_when(
      IMD_QUINTILE %in% c(1, 2) ~ "Q1_2",
      TRUE ~ "Q3_5"
    )
    
  )

dat$group3 <- factor(
  dat$group3,
  levels = c("Q1", "Q2", "Q3_5")
)

dat$group2 <- factor(
  dat$group2,
  levels = c("Q1_2", "Q3_5")
)

########################################################
# 4. FIT LOGISTIC REGRESSION MODELS
########################################################

model_5q <- glm(
  Offers ~ year * quintile,
  family = binomial,
  data = dat
)

model_3g <- glm(
  Offers ~ year * group3,
  family = binomial,
  data = dat
)

model_2g <- glm(
  Offers ~ year * group2,
  family = binomial,
  data = dat
)

########################################################
# 5. INTERACTION TESTS
#
# Likelihood-ratio tests of Year × IMD interaction
########################################################

interaction_5q <- as.data.frame(
  drop1(model_5q, test = "Chisq")
)

interaction_3g <- as.data.frame(
  drop1(model_3g, test = "Chisq")
)

interaction_2g <- as.data.frame(
  drop1(model_2g, test = "Chisq")
)

########################################################
# 6. ESTIMATED MARGINAL MEANS
#
# Predicted Offer Rates
########################################################

emm_5q <- as.data.frame(
  summary(
    emmeans(
      model_5q,
      ~ year * quintile,
      type = "response"
    )
  )
) %>%
  select(-df)

emm_3g <- as.data.frame(
  summary(
    emmeans(
      model_3g,
      ~ year * group3,
      type = "response"
    )
  )
) %>%
  select(-df)

emm_2g <- as.data.frame(
  summary(
    emmeans(
      model_2g,
      ~ year * group2,
      type = "response"
    )
  )
) %>%
  select(-df)

########################################################
# 7. DIFFERENCE-IN-DIFFERENCES COMPARISONS
#
# NOTE:
# Estimates are on the log-odds scale.
########################################################

did_5q <- as.data.frame(
  summary(
    contrast(
      emmeans(model_5q, ~ year * quintile),
      interaction = c("pairwise", "pairwise")
    )
  )
) %>%
  select(-df)

did_3g <- as.data.frame(
  summary(
    contrast(
      emmeans(model_3g, ~ year * group3),
      interaction = c("pairwise", "pairwise")
    )
  )
) %>%
  select(-df)

did_2g <- as.data.frame(
  summary(
    contrast(
      emmeans(model_2g, ~ year * group2),
      interaction = c("pairwise", "pairwise")
    )
  )
) %>%
  select(-df)

########################################################
# 8. OFFER RATE CHANGES (PERCENTAGE POINTS)
########################################################

change_5q <- emm_5q %>%
  select(year, quintile, prob) %>%
  pivot_wider(
    names_from = year,
    values_from = prob
  ) %>%
  mutate(
    change_pp = (`26/27` - `25/26`) * 100
  )

change_2g <- emm_2g %>%
  select(year, group2, prob) %>%
  pivot_wider(
    names_from = year,
    values_from = prob
  ) %>%
  mutate(
    change_pp = (`26/27` - `25/26`) * 100
  )

########################################################
# 9. SUMMARY TABLE
########################################################

summary_table <- tibble(
  
  Model = c(
    "Five Quintiles",
    "Q1 / Q2 / Q3-5",
    "Q1-2 / Q3-5"
  ),
  
  Interaction_P_Value = c(
    
    interaction_5q[
      rownames(interaction_5q) == "year:quintile",
      "Pr(>Chi)"
    ],
    
    interaction_3g[
      rownames(interaction_3g) == "year:group3",
      "Pr(>Chi)"
    ],
    
    interaction_2g[
      rownames(interaction_2g) == "year:group2",
      "Pr(>Chi)"
    ]
    
  )
)

########################################################
# 10. FIGURE 1
#
# Five Quintiles:
# Change in Offer Rates
########################################################

change_5q$quintile <- factor(
  change_5q$quintile,
  levels = c("Q5", "Q4", "Q3", "Q2", "Q1")
)

plot_5q <- ggplot(
  change_5q,
  aes(
    y = quintile,
    x = change_pp
  )
) +
  geom_col(fill = "#2166AC") +
  geom_text(
    aes(
      label = paste0(
        round(change_pp, 1),
        " pp"
      )
    ),
    hjust = -0.1
  ) +
  labs(
    title = "Change in Offer Rate by IMD Quintile",
    subtitle = "2025/26 to 2026/27",
    x = "Percentage Point Change",
    y = "IMD Quintile"
  ) +
  theme_minimal()

ggsave(
  "OfferRateChange_5Q.png",
  plot_5q,
  width = 8,
  height = 5,
  dpi = 300
)

########################################################
# 11. FIGURE 2
#
# Q1-2 versus Q3-5:
# Change in Offer Rates
########################################################

change_2g$group2 <- factor(
  change_2g$group2,
  levels = c("Q3_5", "Q1_2")
)

plot_2g <- ggplot(
  change_2g,
  aes(
    y = group2,
    x = change_pp
  )
) +
  geom_col(
    aes(fill = group2)
  ) +
  geom_text(
    aes(
      label = paste0(
        round(change_pp, 1),
        " pp"
      )
    ),
    hjust = -0.1
  ) +
  labs(
    title = "Change in Offer Rate",
    subtitle = "Q1-2 versus Q3-5",
    x = "Percentage Point Change",
    y = NULL
  ) +
  theme_minimal() +
  theme(
    legend.position = "none"
  )

ggsave(
  "OfferRateChange_2G.png",
  plot_2g,
  width = 8,
  height = 4,
  dpi = 300
)

########################################################
# 12. FIGURE 3
#
# Q1 / Q2 / Q3-5:
# Difference-in-Differences Forest Plot
########################################################

forest_dat <- did_3g %>%
  mutate(
    
    comparison = group3_pairwise,
    
    odds_ratio = exp(estimate),
    
    lower_ci = exp(
      estimate - (1.96 * SE)
    ),
    
    upper_ci = exp(
      estimate + (1.96 * SE)
    ),
    
    sig_label = case_when(
      p.value < .001 ~ "**",
      p.value < .05 ~ "*",
      TRUE ~ ""
    )
    
  )

forest_dat <- forest_dat %>%
  mutate(
    comparison = factor(
      comparison,
      levels = c(
        "Q1 - Q2",
        "Q1 - Q3_5",
        "Q2 - Q3_5"
      ),
      labels = c(
        "Q1 vs Q2",
        "Q1 vs Q3-5",
        "Q2 vs Q3-5"
      )
    )
  )

forest_plot <- ggplot(
  forest_dat,
  aes(
    x = odds_ratio,
    y = comparison
  )
)

forest_plot <- ggplot(
  forest_dat,
  aes(
    x = odds_ratio,
    y = reorder(comparison, odds_ratio)
  )
) +
  geom_vline(
    xintercept = 1,
    linetype = "dashed"
  ) +
  geom_errorbar(
    aes(
      xmin = lower_ci,
      xmax = upper_ci
    ),
    orientation = "y",
    width = .15
  ) +
  geom_point(
    size = 3.5,
    shape = 21,
    fill = "#2166AC"
  ) +
  geom_text(
    aes(label = sig_label),
    nudge_y = .2,
    size = 6,
    fontface = "bold"
  ) +
  labs(
    title = "Difference-in-Differences Comparisons",
    subtitle = "Q1, Q2 and Q3-5",
    x = "Odds Ratio",
    y = "Comparison",
    caption = "* p < .05     ** p < .001"
  ) +
  theme_minimal()

ggsave(
  "DID_ForestPlot_3G.png",
  forest_plot,
  width = 9,
  height = 5,
  dpi = 300
)

    

########################################################
# 13. EXPORT WORKBOOK
########################################################

wb <- createWorkbook()

addWorksheet(wb, "Summary")
addWorksheet(wb, "Five Quintiles")
addWorksheet(wb, "Q1,Q2 vs Q3-5")
addWorksheet(wb, "Q1+2 vs Q3+5")

# Summary

writeData(
  wb,
  "Summary",
  summary_table
)

# Five Quintiles

writeData(
  wb,
  "Five Quintiles",
  "Interaction Test"
)

writeData(
  wb,
  "Five Quintiles",
  interaction_5q,
  startRow = 2
)

writeData(
  wb,
  "Five Quintiles",
  "Estimated Marginal Means",
  startRow = 10
)

writeData(
  wb,
  "Five Quintiles",
  emm_5q,
  startRow = 11
)

writeData(
  wb,
  "Five Quintiles",
  "Offer Rate Change (Percentage Points)",
  startRow = 25
)

writeData(
  wb,
  "Five Quintiles",
  change_5q,
  startRow = 26
)

writeData(
  wb,
  "Five Quintiles",
  "Difference-in-Differences Comparisons",
  startRow = 40
)

writeData(
  wb,
  "Five Quintiles",
  did_5q,
  startRow = 41
)

# Q1 / Q2 / Q3-5

writeData(
  wb,
  "Q1,Q2 vs Q3-5",
  interaction_3g,
  startRow = 1
)

writeData(
  wb,
  "Q1,Q2 vs Q3-5",
  emm_3g,
  startRow = 10
)

writeData(
  wb,
  "Q1,Q2 vs Q3-5",
  did_3g,
  startRow = 25
)

# Q1-2 / Q3-5

writeData(
  wb,
  "Q1+2 vs Q3+5",
  interaction_2g,
  startRow = 1
)

writeData(
  wb,
  "Q1+2 vs Q3+5",
  emm_2g,
  startRow = 10
)

writeData(
  wb,
  "Q1+2 vs Q3+5",
  change_2g,
  startRow = 25
)

writeData(
  wb,
  "Q1+2 vs Q3+5",
  did_2g,
  startRow = 35
)

saveWorkbook(
  wb,
  "IMD_Offer_Rate_DiD_Analysis.xlsx",
  overwrite = TRUE
)

########################################################
# END
########################################################