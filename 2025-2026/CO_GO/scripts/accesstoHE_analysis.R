# ==============================================================================
# ACCESS TO HE OFFER RATE ANALYSIS
#
# PURPOSE:
# Assess differences in Offer Rates of Access HE applications between
# 2024 and 2026
#
# OUTPUTS:
# - Logistic regression models
# - Estimated marginal means (Offer Rates)
# - Summary workbook
# ==============================================================================

# ==============================================================================
# 1. Setup
# ==============================================================================

library(dplyr)
library(emmeans)
library(openxlsx)
library(tidyr)
library(broom)


# ==============================================================================
# 2. Load data
# ==============================================================================

dat <- read.csv("dummy_accesstoHE_applications_offers.csv")

# ==============================================================================
# 3. Prepare data
# ==============================================================================
# Change Cycle to factor
dat <- dat %>%
mutate(CAP_CYCL = factor(CAP_CYCL))

# Extract mature Access to HE applications 
mature_dat <- dat %>%
  filter(MATURE_YN == "Yes")



# ==============================================================================
# 4. Descriptive statistics 
# ==============================================================================
overall_desc <- dat %>%
  group_by(CAP_CYCL) %>%
  summarise(
    Applications = n(),
    Offers = sum(OFFER),
    Offer_Rate = round(mean(OFFER) * 100, 1),
    .groups = "drop") %>%
  mutate(
    MATURE_YN = "All") %>%
  relocate(MATURE_YN, .after = CAP_CYCL)

mature_status_desc <- dat %>%
  group_by(CAP_CYCL, MATURE_YN) %>%
  summarise(
    Applications = n(),
    Offers = sum(OFFER),
    Offer_Rate = round(mean(OFFER) * 100, 1),
    .groups = "drop")

access_desc_combined <- bind_rows(
  overall_desc,
  mature_status_desc) %>%
  arrange(CAP_CYCL, MATURE_YN)

# ==============================================================================
# 5. Build Models
# ==============================================================================
# ------------------------------------------------------------------------------
# 5.1 Mature Model
# ------------------------------------------------------------------------------
model_mature <- glm(
  OFFER ~ CAP_CYCL,
  family = binomial,
  data = mature_dat)

summary(model_mature)

# ------------------------------------------------------------------------------
# 5.2 Mature vs Non-mature Model
# ------------------------------------------------------------------------------
model_mature_nonmature <- glm(
  OFFER ~ CAP_CYCL * MATURE_YN,
  family = binomial,
  data = dat)

summary(model_mature_nonmature)

# ==============================================================================
# 5.3. Mature vs Non-mature model interaction test 
# ==============================================================================
interaction_test <- drop1(model_mature_nonmature, test = "Chisq")

# ==============================================================================
# 6. Estimated marginal means
# ==============================================================================
# ------------------------------------------------------------------------------
# 6.1 Mature Model marginal means
# ------------------------------------------------------------------------------
mature_emm<-emmeans(model_mature,
                    pairwise ~ CAP_CYCL,
                    type = "response")

summary(mature_emm)

# ------------------------------------------------------------------------------
# 6.2 Mature vs non-mature Model marginal means
# ------------------------------------------------------------------------------
mature_nonmature_emm <- emmeans(
  model_mature_nonmature,
  ~ CAP_CYCL * MATURE_YN,
  type = "response")

summary(mature_nonmature_emm)

# ==============================================================================
# 7. Create results workbook
# ==============================================================================
wb <- createWorkbook()

# ==============================================================================
# 7.1 Descriptive Results
# ==============================================================================

addWorksheet(wb, "Descriptive Results")

writeData(wb,
          "Descriptive Results",
          "Overall Descriptive Statistics")

writeData(wb,
          "Descriptive Results",
          overall_desc,
          startRow = 2)

writeData(wb,
          "Descriptive Results",
          "Mature and Non-Mature Descriptive Statistics",
          startRow = nrow(overall_desc) + 5)

writeData(wb,
          "Descriptive Results",
          mature_status_desc,
          startRow = nrow(overall_desc) + 6)

# Publication table

table3 <- bind_rows(overall_desc,
                    mature_status_desc) %>%
  select(
    CAP_CYCL,
    MATURE_YN,
    Offer_Rate) %>%
  pivot_wider(
    names_from = MATURE_YN,
    values_from = Offer_Rate) %>%
  rename(`All Access to HE offer rate (%)` = All,
         `Mature Access to HE offer rate (%)` = Yes,
         `Non-mature Access to HE offer rate (%)` = No)

pub_row <- nrow(overall_desc) +
  nrow(mature_status_desc) + 10

writeData(wb,
          "Descriptive Results",
          "Publication Table",
          startRow = pub_row)

writeData(wb,
          "Descriptive Results",
          table3,
          startRow = pub_row + 1)

# ==============================================================================
# 7.2 Mature Applicant Model
# ==============================================================================

addWorksheet(wb, "Mature Model")

writeData(wb,                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      
          "Mature Model",
          "Model Coefficients")

writeData(wb,
          "Mature Model",
          tidy(model_mature),
          startRow = 2)

writeData(wb,
          "Mature Model",
          "Estimated Marginal Means",
          startRow = 10)

writeData(wb,
          "Mature Model",
          as.data.frame(
            summary(mature_emm$emmeans)),
          startRow = 11)

writeData(wb,
          "Mature Model",
          "Pairwise Comparisons",
          startRow = 18)

writeData(wb,
          "Mature Model",
          as.data.frame(
            summary(mature_emm$contrasts)),
          startRow = 19)

# ==============================================================================
# 7.3 Mature vs Non-Mature Interaction Model
# ==============================================================================

addWorksheet(wb, "Interaction Model")

writeData(wb,
          "Interaction Model",
          "Model Coefficients")

writeData(wb,
          "Interaction Model",
          tidy(model_mature_nonmature),
          startRow = 2)

writeData(wb,
          "Interaction Model",
          "Estimated Marginal Means",
          startRow = 12)

writeData(wb,
          "Interaction Model",
          as.data.frame(
            summary(mature_nonmature_emm)),
          startRow = 13)

writeData(wb,
          "Interaction Model",
          "Likelihood Ratio Test")

writeData(wb,
          "Interaction Model",
          interaction_test,
          startRow = 25,
          rowNames = TRUE)

# ==============================================================================
# 7.4 Formatting
# ==============================================================================

header_style <- createStyle(
  textDecoration = "bold",
  fgFill = "#D9EAD3",
  border = "Bottom"
)

for(sheet in sheets(wb)) {
  
  setColWidths(
    wb,
    sheet,
    cols = 1:20,
    widths = "auto"
  )
  
}

# ==============================================================================
# 7.5 Save workbook
# ==============================================================================

saveWorkbook(wb,
             "Access_to_HE_Results.xlsx",
             overwrite = TRUE)


# ==============================================================================
# END
# ==============================================================================


