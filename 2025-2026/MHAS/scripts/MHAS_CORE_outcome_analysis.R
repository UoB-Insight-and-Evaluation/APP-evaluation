# ==============================================================================
# MHAS CORE score analysis
#
# PURPOSE:
# Analyse MHAS CORE-10 and CORE-34 data to:
# - Assess patterns of missing outcome data
# - Describe attendance and service utilisation
# - Model change in CORE scores over time using mixed-effects models
# - Compare first and last recorded CORE scores
#
# INPUT: 
# - MHAS CORE score csv
#
# OUTPUTS:
# - Completion statistics and missingness models
# - Descriptive summaries
# - Mixed-effects model results and diagnostics
# - Longitudinal outcome figures
# - First-versus-last score analyses
# - Publication-ready figures
# ==============================================================================

# ==============================================================================
# 1. SETUP
# ==============================================================================
# ------------------------------------------------------------------------------
# 1.1 Load Packages 
# ------------------------------------------------------------------------------
library(dplyr)
library(tidyr)

# Modelling
library(lme4)
library(lmerTest)
library(ggeffects)
library(broom.mixed)

# Reporting
library(ggplot2)
library(rstatix)
library(ggthemes)
library(scales)

# ==============================================================================
# 2. DATA IMPORT
# ==============================================================================

MHAS_Data <- read.csv("dummy_MHAS_CORE_data.csv")


# ==============================================================================
# 3. Data Preparation
# ==============================================================================
# ------------------------------------------------------------------------------
# 3.1 Variable Renaming
# ------------------------------------------------------------------------------

# Rename ID column to studentID
MHAS_Data <- MHAS_Data %>%
  rename(StudentID = id)

# ------------------------------------------------------------------------------
# 3.2 Form Type Variables
# ------------------------------------------------------------------------------

# Recode form type
MHAS_Data$formtype[MHAS_Data$formtype == "Full Form"] <- "CORE34"

# Convert to factor
MHAS_Data$formtype <- factor(MHAS_Data$formtype)

# ------------------------------------------------------------------------------
# 3.3 Attendance Variables
# ------------------------------------------------------------------------------

# Create simplified attendance category
MHAS_Data <- MHAS_Data %>%
  mutate(status_cat = case_when(
    status %in% c("DNA", "Cancelled by service", "Cancelled by client") ~ "Not attended",
    status == "Attended" ~ "Attended",
    TRUE ~ NA_character_
  ))

# Set reference category
MHAS_Data$status_cat <- factor(MHAS_Data$status_cat,
                               levels = c("Attended", "Not attended"))
# ------------------------------------------------------------------------------
# 3.4 Session Variables
# ------------------------------------------------------------------------------
# Change date form given from character to date
MHAS_Data$dateformgiven <- as.Date(MHAS_Data$dateformgiven, format = "%d/%m/%Y")

# Order records chronologically and create session number
MHAS_Data<- MHAS_Data %>%
  arrange(StudentID, dateformgiven) %>%
  group_by(StudentID) %>%
  mutate(session_number = row_number()) %>%
  ungroup()

# ------------------------------------------------------------------------------
# 3.5 Time between sessions
# ------------------------------------------------------------------------------

# Calculate time gap between consecutive sessions
MHAS_Data<-MHAS_Data %>%
  group_by(StudentID) %>%
  mutate(time_gap = as.numeric(dateformgiven - lag(dateformgiven)))

# First session assigned a gap of 0 days
MHAS_Data$time_gap[is.na(MHAS_Data$time_gap)] <- 0

# ------------------------------------------------------------------------------
# 3.6 Time Gap Categories
# ------------------------------------------------------------------------------
# Categorise time_gap by weeks
MHAS_Data$gap_cat <- cut(MHAS_Data$time_gap,
                         breaks = c(0, 1 , 7, 14, 30, Inf),
                         labels = c("start","≤1 week", "1–2 weeks", 
                                    "2–4 weeks", ">1 month"))

# Label first session
MHAS_Data$gap_cat <- as.character(MHAS_Data$gap_cat)
MHAS_Data$gap_cat[is.na(MHAS_Data$gap_cat)] <- "First session"
MHAS_Data$gap_cat <- factor(MHAS_Data$gap_cat)

# Set reference category
MHAS_Data$gap_cat <- factor(MHAS_Data$gap_cat,
                            levels = c("First session","≤1 week", "1–2 weeks", 
                                       "2–4 weeks", ">1 month"))

# ------------------------------------------------------------------------------
# 3.7 Treatment Stage Variables
# ------------------------------------------------------------------------------
# Recode treatment stage
MHAS_Data$stage <- factor(
  MHAS_Data$stage,
  levels = c(
    "A Assessment",
    "D During Therapy",
    "L Last Session"))

MHAS_Data <- MHAS_Data %>%
  mutate(
    stage = recode(
      stage,
      "A Assessment" = "Assessment",
      "D During Therapy" = "During Therapy",
      "L Last Session" = "Last Session"))

# Rename variable
MHAS_Data <- MHAS_Data %>%
  rename(stage_cat = stage)

# Set factor levels
MHAS_Data$stage_cat <- factor(
  MHAS_Data$stage_cat,
  levels = c(
    "Assessment",
    "During Therapy",
    "Last Session"))

# ==============================================================================
# 4. Missing Data Assessment
# ==============================================================================
# ------------------------------------------------------------------------------
# 4.1 Create Completion Indicator
# ------------------------------------------------------------------------------
# Indicator for whether a CORE score was completed
MHAS_Data$core_completed <- !is.na(MHAS_Data$score)

# ------------------------------------------------------------------------------
# 4.2 Overall completion rates
# ------------------------------------------------------------------------------
# Frequency and proportion of completed CORE measures
table(MHAS_Data$core_completed)

prop.table(
  table(MHAS_Data$core_completed))

# ------------------------------------------------------------------------------
# 4.3 Completion rates by Attendance status
# ------------------------------------------------------------------------------
table(MHAS_Data$core_completed, MHAS_Data$status_cat)


# ------------------------------------------------------------------------------
# 4.4 Completion rates by Treatment stage
# ------------------------------------------------------------------------------
table(MHAS_Data$core_completed, MHAS_Data$stage_cat)

# ------------------------------------------------------------------------------
# 4.5 Completion Across Sessions
# ------------------------------------------------------------------------------

completion_by_session <- MHAS_Data %>%
  group_by(session_number) %>%
  summarise(
    completion_rate = mean(core_completed),
    n_sessions = n(),
    .groups = "drop")

completion_by_session


# ------------------------------------------------------------------------------
# 4.6 Missingness Model
# ------------------------------------------------------------------------------

completion_model <- glm(core_completed ~session_number +status_cat +stage_cat +
                          formtype,family = binomial,
                        data = MHAS_Data)

summary(completion_model)


# ------------------------------------------------------------------------------
# 4.7 Missingness Model Odds Ratios
# ------------------------------------------------------------------------------

exp(cbind(OR = coef(completion_model),
          confint(completion_model)))


# ------------------------------------------------------------------------------
# 4.8 Visualisation: Completion Rate by Session
# ------------------------------------------------------------------------------

completion_rate_plot <- ggplot(MHAS_Data, aes(x = session_number,
                                              y = as.numeric(core_completed))) +
  stat_summary(fun = mean,geom = "line") +
  stat_summary(fun = mean,geom = "point") +
  labs(x = "Session Number",y = "Proportion of CORE Forms Completed") +
  theme_minimal()

completion_rate_plot

ggsave("completion_rate_plot.png",
       completion_rate_plot,
  width = 7,
  height = 5,
  dpi = 300)


# ------------------------------------------------------------------------------
# 4.9 Visualisation: Factors associated with CORE completion Odds Ratio
# ------------------------------------------------------------------------------
# Calculate odds ratios and Wald 95% confidence intervals
model_results <- summary(completion_model)$coefficients

forest_data <- data.frame(
  term = rownames(model_results),
  estimate = model_results[, "Estimate"],
  p_value = model_results[, "Pr(>|z|)"],
  lower = model_results[, "Estimate"] -
    1.96 * model_results[, "Std. Error"],
  upper = model_results[, "Estimate"] +
    1.96 * model_results[, "Std. Error"]
) %>%
  filter(
    term != "(Intercept)",
    term != "formtypeNone"
  ) %>%
  mutate(
    OR = exp(estimate),
    CI_lower = exp(lower),
    CI_upper = exp(upper),
    label = case_when(
      term == "session_number" ~ "Each additional session",
      term == "status_catNot attended" ~ "Not attended vs attended",
      term == "stage_catDuring Therapy" ~ "During therapy vs assessment",
      term == "stage_catLast Session" ~ "Last session vs assessment",
      term == "formtypeCORE34" ~ "CORE-34 vs CORE-10",
      TRUE ~ term
    )
  )

# Plot odds ratios
Odds_Ratio_Plot<-ggplot(
  forest_data,
  aes(x = OR,
      y = reorder(label, OR))) +
  geom_vline(
    xintercept = 1,
    linetype = "dashed",
    colour = "grey50") +
  geom_errorbar(
    aes(xmin = CI_lower, xmax = CI_upper),
    orientation = "y",
    width = 0.2) +
  geom_point(size = 3) +
  scale_x_log10(breaks = c(0.1, 0.2, 0.3, 0.5, 0.75, 1),
                labels = c("0.1", "0.2", "0.3", "0.5", "0.75", "1.0")) +
  coord_cartesian(xlim = c(0.1, 1.05))+
  labs(x = "Adjusted odds ratio (log scale)",
       y = NULL) +
  theme_classic() +
  theme(panel.grid.major.y = element_blank())

Odds_Ratio_Plot


ggsave("Odds_Ratio_Plot.png",
       Odds_Ratio_Plot,
       width = 7,
       height = 5,
       dpi = 300)

# ------------------------------------------------------------------------------
# 4.10 Completion Rates by Therapist
# ------------------------------------------------------------------------------

completion_by_therapist <- MHAS_Data %>%
  group_by(therapist) %>%
  summarise(n_expected = n(),n_completed = sum(core_completed),
            completion_rate = n_completed / n_expected,
            .groups = "drop") %>%
  arrange(desc(completion_rate))

completion_by_therapist


# ------------------------------------------------------------------------------
# 4.11 Anonymise Therapist Identifiers
# ------------------------------------------------------------------------------

completion_by_therapist_anonymous <- completion_by_therapist %>%
  mutate(therapist = paste0("Therapist ",row_number()))

# ------------------------------------------------------------------------------
# 4.12 Re-order anonymised therapists
# ------------------------------------------------------------------------------
completion_by_therapist_anonymous <-completion_by_therapist_anonymous %>%
  mutate(therapist = paste0(therapist,
      " (n = ", n_expected, ")"))

# ------------------------------------------------------------------------------
# 4.13 Add in number of appointments
# ------------------------------------------------------------------------------
completion_by_therapist_anonymous <- completion_by_therapist_anonymous %>%
  mutate(
    therapist = factor(
      therapist,
      levels = rev(therapist)))

# ------------------------------------------------------------------------------
# 4.14 Visualisation: Completion Rate by Therapist
# ------------------------------------------------------------------------------

therapist_completion_plot <- ggplot(
  completion_by_therapist_anonymous,
  aes(x = reorder(therapist,completion_rate),
      y = completion_rate)) +
  geom_col(fill = "#002060") +
  geom_text(aes(label = scales::percent(completion_rate,accuracy = 1)),
            colour = "white",hjust = 1.5) +
  coord_flip() +
  scale_y_continuous(labels = scales::percent_format(),limits = c(0, 1)) +
  labs(x = "Therapist",y = "CORE Completion Rate") +
  theme_classic()

therapist_completion_plot

ggsave("therapist_completion_plot.png",
       therapist_completion_plot,
       width = 7,
       height = 5,
       dpi = 300)

# ==============================================================================
# 5. Descriptive statistics
# ==============================================================================
# ------------------------------------------------------------------------------
# 5.1 Cohort Size
# ------------------------------------------------------------------------------

# Number of unique students
MHAS_Data %>%
  summarise(n_students = n_distinct(StudentID))

# Number of therapists
MHAS_Data %>% summarise(n_therapists = n_distinct(therapist))


# ------------------------------------------------------------------------------
# 5.2 Session Volume
# ------------------------------------------------------------------------------

# Total number of recorded sessions
MHAS_Data %>%
  summarise(n_sessions = n())

# Sessions by attendance status
MHAS_Data %>%
  count(status_cat) %>%
  mutate(percentage = round(100 * n / sum(n), 1))


# ------------------------------------------------------------------------------
# 5.3 CORE Score Completion
# ------------------------------------------------------------------------------

MHAS_Data %>%
  summarise(
    n_completed = sum(core_completed),
    n_missing = sum(!core_completed),
    completion_rate = round(100 * mean(core_completed), 1))


# ------------------------------------------------------------------------------
# 5.4 Session Characteristics
# ------------------------------------------------------------------------------

session_summary <- MHAS_Data %>%
  group_by(StudentID) %>%
  summarise(
    total_sessions = n(),
    sessions_attended = sum(status_cat == "Attended",na.rm = TRUE),
    sessions_not_attended = sum(status_cat == "Not attended",na.rm = TRUE),
    .groups = "drop")

session_summary

session_summary %>%
  summarise(
    median_sessions = median(total_sessions),
    mean_sessions = mean(total_sessions),
    min_sessions = min(total_sessions),
    max_sessions = max(total_sessions))


# ------------------------------------------------------------------------------
# 5.5 Attendance Characteristics
# ------------------------------------------------------------------------------

attendance_summary <- MHAS_Data %>%
  group_by(StudentID) %>%
  summarise(n_appointments = n(),
            n_attended = sum(status_cat == "Attended",na.rm = TRUE),
            attendance_rate =n_attended / n_appointments,.groups = "drop")

attendance_summary


attendance_summary %>%
  summarise(
    mean_attendance_rate =
      mean(attendance_rate) * 100,
    median_attendance_rate =
      median(attendance_rate) * 100,
    min_attendance_rate =
      min(attendance_rate) * 100,
    max_attendance_rate =
      max(attendance_rate) * 100)


# ------------------------------------------------------------------------------
# 5.6 Attendance Rate Bands
# ------------------------------------------------------------------------------

attendance_bands <- attendance_summary %>%
  mutate(attendance_band = cut(
    attendance_rate * 100,
    breaks = seq(0, 100, 10),
    include.lowest = TRUE,
    right = FALSE,
    labels = c(
      "0-9%", "10-19%", "20-29%", "30-39%", "40-49%",
      "50-59%", "60-69%", "70-79%", "80-89%", "90-100%"
    )
  )) %>%
  count(attendance_band) %>%
  mutate(percentage =round(100 * n / sum(n), 1))

attendance_bands


# ------------------------------------------------------------------------------
# 5.7 CORE Score Summary
# ------------------------------------------------------------------------------

MHAS_Data %>%
  filter(!is.na(score)) %>%
  summarise(n_scores = n(),
            mean_score = mean(score),
            median_score = median(score),
            sd_score = sd(score),
            min_score = min(score),
            max_score = max(score))


# ------------------------------------------------------------------------------
# 5.8 CORE Scores by Treatment Stage
# ------------------------------------------------------------------------------

MHAS_Data %>%
  filter(!is.na(score)) %>%
  group_by(stage_cat) %>%
  summarise(n = n(),
            mean_score = mean(score),
            median_score = median(score),
            sd_score = sd(score),
            .groups = "drop")


# ------------------------------------------------------------------------------
# 5.9 Time Between Sessions
# ------------------------------------------------------------------------------

MHAS_Data %>%
  filter(session_number > 1) %>%
  summarise(mean_gap_days = mean(time_gap),
            median_gap_days = median(time_gap),
            min_gap_days = min(time_gap),
            max_gap_days = max(time_gap))

MHAS_Data %>%
  count(gap_cat) %>%
  mutate(percentage =round(100 * n / sum(n), 1))


# ------------------------------------------------------------------------------
# 5.10 Distribution of Sessions per Student
# ------------------------------------------------------------------------------

total_session_freq <- session_summary %>%
  count(total_sessions,name = "n_students") %>%
  mutate(percentage =round(100 * n_students /sum(n_students),1))

total_session_freq

# ------------------------------------------------------------------------------
# 5.11 Descriptive Visualisations
# ------------------------------------------------------------------------------
# 5.11.1 Proportion of Cohort by Attendance Rate Band
attendance_rate_band_plot <- ggplot(attendance_bands,
                                    aes(x = attendance_band,y = percentage)) +
  geom_col(fill = "#002060",
           colour = "white") +
  geom_text(aes(label = paste0(round(percentage, 0),"%")),
            colour = "white",vjust = 1.5,size = 3.5) +
  labs(x = "Attendance Rate Band", y = "% of Cohort") +
  scale_y_continuous(expand = c(0, 0)) +
  theme_bw()

attendance_rate_band_plot

ggsave(
  "attendance_rate_band_plot.png",
  attendance_rate_band_plot,
  width = 7,
  height = 5,
  dpi = 300
)

# ==============================================================================
# 6. Linear Mixed Effects Models
# ==============================================================================
# Outcome:
# CORE score
#
# Clustering:
# Repeated sessions nested within students
#
# Estimation:
# Restricted Maximum Likelihood (REML)
#
# Note:
# Mixed-effects models are fitted using observations with
# non-missing CORE scores. Missingness is examined separately
# in Section 4.
#
# ------------------------------------------------------------------------------
# 6.1 Null Model(M0)
# ------------------------------------------------------------------------------
M0 <- lmer(score ~ 1 + (1 | StudentID), data = MHAS_Data)

summary(M0)

# ------------------------------------------------------------------------------
# 6.2 Add Time Effect (session) (M1)
# ------------------------------------------------------------------------------
# Tests whether CORE scores change across sessions.
M1 <- lmer(score ~ session_number + (1 | StudentID), data = MHAS_Data)

summary(M1)

# ------------------------------------------------------------------------------
# 6.3 Add Random Slopes (M2)
# ------------------------------------------------------------------------------
# Allows individual students to vary in their rate of change over time.
M2 <- lmer(score ~ session_number + (session_number | StudentID), 
           data = MHAS_Data)

summary(M2)

# ------------------------------------------------------------------------------
# 6.4 Add Therapist Clustering (M3)
# ------------------------------------------------------------------------------

# Accounts for variation attributable to therapists
M3 <- lmer(score ~ session_number + 
             (session_number | StudentID) + 
             (1 | therapist),
           data = MHAS_Data)

summary(M3)

# ------------------------------------------------------------------------------
# 6.5 Add Form Type (M4)
# ------------------------------------------------------------------------------
# Controls for differences between CORE-10 and CORE-34 measures.
M4 <- lmer(score ~ session_number + formtype + 
             (session_number | StudentID) + 
             (1 | therapist),
           data = MHAS_Data)

summary (M4)

# ------------------------------------------------------------------------------
# 6.6 Add Attendance Status (M5)
# ------------------------------------------------------------------------------
# Tests whether attended and missed appointments are associated with
# different CORE scores
M5 <- lmer(score ~ session_number + formtype + status_cat +
             (session_number | StudentID) + 
             (1 | therapist),
           data = MHAS_Data)

summary (M5)

# ------------------------------------------------------------------------------
# 6.7 Add Treatment Stage (M6)
# ------------------------------------------------------------------------------
# Controls for location within the therapeutic pathway
M6 <- lmer(score ~ session_number + formtype + status_cat + stage_cat + 
             (session_number | StudentID) + 
             (1 | therapist),
           data = MHAS_Data)

summary (M6)

# ------------------------------------------------------------------------------
# 6.8 Add Time Between Sessions (M7)
# ------------------------------------------------------------------------------
# Examines whether the interval between appointments is associated
# with CORE score
M7 <- lmer(score ~ session_number + formtype + status_cat + stage_cat + gap_cat +
             (session_number | StudentID) + 
             (1 | therapist),
           data = MHAS_Data)

summary (M7)

# ------------------------------------------------------------------------------
# 6.9 Final Model: Session × Attendance Interaction (M8)
# ------------------------------------------------------------------------------
# Tests whether the rate of change across sessions differs according
# to attendance status
M8 <- lmer(score ~ session_number * status_cat + formtype + stage_cat + gap_cat + 
             (session_number | StudentID) + 
             (1 | therapist),
           data = MHAS_Data)

summary (M8)

# ------------------------------------------------------------------------------
# 6.10 Model Comparison
# ------------------------------------------------------------------------------

anova(M0,M1,M2,M3,M4,M5,M6,M7,M8)


# ==============================================================================
# 7. Model Diagnostics
# ==============================================================================
# Diagnostics are conducted on the final model to assess:
# - Normality of residuals
# - Homoscedasticity
# - Influential outliers
# - Random effects assumptions
# - Model convergence

# ------------------------------------------------------------------------------
# 7.1 Residual Normality
# ------------------------------------------------------------------------------
# Q-Q plot of residuals
qqnorm(residuals(M8))
qqline(residuals(M8))

# Histogram of residuals
ggplot(data.frame(residuals = residuals(M8)),aes(x = residuals)) +
  geom_histogram(bins = 30,fill = "#002060",colour = "white") +
  labs(x = "Residuals", y = "Frequency") +
  theme_bw()

# ------------------------------------------------------------------------------
# 7.2 Homoscedasticity
# ------------------------------------------------------------------------------

# Residuals versus fitted values
plot(fitted(M8), residuals(M8),
     xlab = "Fitted Values", ylab = "Residuals")

abline(h = 0, lty = 2, col = "red")

# ------------------------------------------------------------------------------
# 7.3 Residuals vs Fitted Values Plot
# ------------------------------------------------------------------------------

diagnostic_data <- data.frame(
  fitted = fitted(M8),
  residuals = residuals(M8))

ggplot(diagnostic_data, aes(x = fitted, y = residuals)) +
  geom_point(alpha = 0.4) + geom_hline(yintercept = 0,
                                       linetype = "dashed", colour = "red") +
  labs(x = "Fitted Values", y = "Residuals") +
  theme_bw()

# ------------------------------------------------------------------------------
# 7.4 Random Effects Distribution
# ------------------------------------------------------------------------------

student_effects <- ranef(M8)$StudentID

qqnorm(student_effects[, 1])
qqline(student_effects[, 1])


# ------------------------------------------------------------------------------
# 7.5 Model Convergence
# ------------------------------------------------------------------------------

summary(M8)

isSingular(M8)


# ------------------------------------------------------------------------------
# 7.6 Variance Components
# ------------------------------------------------------------------------------

VarCorr(M8)


# ------------------------------------------------------------------------------
# 7.7 Fixed Effect Estimates
# ------------------------------------------------------------------------------
# Retrieve results table that includes confidence interval
M8_results <- tidy(M8,effects = "fixed",conf.int = TRUE)

M8_results

# ==============================================================================
# 8. Model Figures
# ==============================================================================
# ------------------------------------------------------------------------------
# 8.1 Individual CORE Score Trajectories
# ------------------------------------------------------------------------------

individual_trajectory_plot <- ggplot(MHAS_Data, 
                                     aes(x = session_number,
                                         y = score,group = StudentID)) + 
  geom_line(alpha = 0.20, colour = "#002060") +
  labs(x = "Session Number", y = "CORE Score") +
  coord_cartesian(xlim = c(0, 20)) +
  theme_bw()

individual_trajectory_plot

ggsave(
  "individual_trajectory_plot.png",
  individual_trajectory_plot,
  width = 7,
  height = 5,
  dpi = 300
)

# ------------------------------------------------------------------------------
# 8.2 Linear Mixed Effects Model Coefficient Plot
# ------------------------------------------------------------------------------

# Extract fixed effects
tidy_model <- tidy(M8, effects = "fixed") %>%
  filter(term != "(Intercept)") %>%
  mutate(term = recode(term,
                       "session_number" = "Session number",
                       "status_catNot attended" = "Missed session (vs attended)",
                       "session_number:status_catNot attended" = "Missed × session (change over time)",
                       "formtypeCORE34" = "CORE-34 (vs CORE-10)",
                       "stage_catDuring Therapy" = "During therapy",
                       "stage_catLast Session" = "Last session",
                       "gap_cat≤1 week" = "≤1 week gap",
                       "gap_cat1–2 weeks" = "1–2 week gap",
                       "gap_cat2–4 weeks" = "2–4 week gap",
                       "gap_cat>1 month" = ">1 month gap"))

# Order terms for presentation
tidy_model$term <- factor(tidy_model$term,
                          levels = rev(c(
                            "Missed × session (change over time)",
                            "Missed session (vs attended)",
                            "Session number",
                            "During therapy",
                            "Last session",
                            "≤1 week gap",
                            "1–2 week gap",
                            "2–4 week gap",
                            ">1 month gap",
                            "CORE-34 (vs CORE-10)")))

# Plot Coefficients
lme_coefficient_plot<-ggplot(tidy_model, aes(x = estimate, y = term)) +
  geom_point(size = 3) +
  geom_errorbarh(aes(xmin = estimate - 1.96 * std.error,
                     xmax = estimate + 1.96 * std.error),
                 height = 0.2) +
  geom_vline(xintercept = 0, linetype = "dashed") +
  labs(
    x = "Effect on CORE score",
    y = "") +
  theme_bw(base_size = 13)+
  theme(plot.title = element_text(face = "bold"),
        axis.text.y = element_text(size = 11))

lme_coefficient_plot

ggsave(
  "lme_coefficient_plot.png",
  lme_coefficient_plot,
  width = 7,
  height = 5,
  dpi = 300
)

# ==============================================================================
# 9. Secondary Analyses
# ==============================================================================
# ------------------------------------------------------------------------------
# 9.1.1 Create First and Last Score Dataset
# ------------------------------------------------------------------------------
first_last <- MHAS_Data %>%
  filter(!is.na(score)) %>%
  arrange(StudentID, session_number) %>%
  group_by(StudentID) %>%
  summarise(
    first_score = first(score),
    last_score = last(score),
    n_scores = n(),
    .groups = "drop") %>%
  filter(n_scores >= 2)

# ------------------------------------------------------------------------------
# 9.1.2 Calculate Change Scores
# ------------------------------------------------------------------------------

first_last <- first_last %>%
  mutate(change_score = last_score - first_score)

# ------------------------------------------------------------------------------
# 9.1.3 Change Score Summary
# ------------------------------------------------------------------------------

summary(first_last$change_score)

# ------------------------------------------------------------------------------
# 9.1.4 Normality Assessment
# ------------------------------------------------------------------------------

shapiro.test(first_last$change_score)

# ------------------------------------------------------------------------------
# 9.1.5 Wilcoxon Signed-Rank Test
# ------------------------------------------------------------------------------

wilcox.test(
  first_last$last_score,
  first_last$first_score,
  paired = TRUE)

# ------------------------------------------------------------------------------
# 9.1.6 Effect Size
# ------------------------------------------------------------------------------

long_data <- first_last %>%
  mutate(id = row_number()) %>%
  pivot_longer(
    c(first_score, last_score),
    names_to = "time",
    values_to = "score")

long_data %>%
  wilcox_effsize(
    score ~ time,
    paired = TRUE)

# ------------------------------------------------------------------------------
# 9.1.7 Visualisation: First and Last Recorded CORE Scores
# ------------------------------------------------------------------------------
# Reshape data to long format
plot_data <- first_last %>%
  pivot_longer(
    cols = c(first_score, last_score),
    names_to = "Timepoint",
    values_to = "Score") %>%
  mutate(Timepoint = factor(
    Timepoint,
    levels = c(
      "first_score",
      "last_score"),
    labels = c("First", "Last")))

# Boxplot with paired observations
first_last_boxplot<-ggplot(plot_data,
                           aes(Timepoint, Score, group = StudentID)) +
  geom_line(alpha = 0.2, colour = "grey60") +
  geom_boxplot(aes(group = Timepoint),
               width = 0.4,
               alpha = 0.4,
               outlier.shape = NA) +
  labs(x = "", y = "CORE Score") +
  theme_bw()

first_last_boxplot

ggsave(
  "first_last_boxplot.png",
  first_last_boxplot,
  width = 7,
  height = 5,
  dpi = 300
)

# ==============================================================================
# END
# ==============================================================================
