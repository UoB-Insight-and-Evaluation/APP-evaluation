================================================================================
TITLE: Mental Health Advisory Service (MHAS) CORE Outcome Measure Analysis:
       Analysis Script and Synthetic Test Data
================================================================================

1. OVERVIEW
--------------------------------------------------------------------------------
This deposit contains the R analysis script accompanying the University of
Bristol Mental Health Advisory Service (MHAS) outcome evaluation report 2025/2026.

The script analyses Clinical Outcomes in Routine Evaluation (CORE) data
collected during MHAS appointments and performs a series of analyses to:

  1) Assess patterns of CORE measure completion and missing data.
  2) Describe service utilisation, attendance, and engagement.
  3) Model changes in CORE scores over successive appointments using
     linear mixed-effects models.
  4) Compare first and last recorded CORE scores among students with
     multiple completed measures.

The analysis combines descriptive statistics, logistic regression, and
longitudinal mixed-effects modelling to examine factors associated with CORE
completion and changes in psychological distress over time.

Associated Project:
Mental Health Advisory Service (MHAS) Outcome Monitoring and Evaluation

Authors / Contact:
Insight and Evaluation Team, University of Bristol
uob-evaluation@bristol.ac.uk


2. DATA AVAILABILITY & SYNTHETIC DATA NOTICE
--------------------------------------------------------------------------------
* Restricted Source Data:
  The original MHAS dataset contains sensitive, individual-level health and
  wellbeing information and cannot be shared publicly under UK GDPR, UK Data
  Protection legislation, and University of Bristol data governance policies.

* Synthetic Test Data:
  The included CSV file ("dummy_MHAS_CORE_data.csv") contains synthetic data
  created to mirror the structure and variable formats of the original MHAS
  dataset.

* Purpose of Synthetic Data:
  The synthetic dataset is provided solely to:
    - Demonstrate the required input schema.
    - Allow users to execute the analysis script end-to-end.
    - Verify that the analytical workflow operates correctly.

* IMPORTANT:
  Running the script on the synthetic dataset produces placeholder results
  for testing purposes only and WILL NOT reproduce the findings obtained from
  the original MHAS dataset.


3. FILE INVENTORY
--------------------------------------------------------------------------------
Ensure all files listed below are saved in the same working directory before
running the script.

  * README.txt
      This documentation file.

  * MHAS_CORE_Outcome_Analysis.R
      R script performing data preparation, missing data assessment,
      descriptive analyses, mixed-effects modelling, model diagnostics,
      and longitudinal outcome analyses.

  * dummy_MHAS_CORE_data.csv
      Synthetic dataset matching the structure of the MHAS CORE outcome
      monitoring data.


4. DATA DICTIONARY (INPUT SCHEMA)
--------------------------------------------------------------------------------

  * id
      Character or numeric.
      Unique student identifier.

  * therapist
      Character.
      Therapist providing support.

  * score
      Numeric.
      CORE questionnaire score.

  * formtype
      Character.
      Type of CORE questionnaire administered
      (e.g. CORE-10, CORE-34).

  * status
      Character.
      Appointment attendance status.

      Values:
      - Attended
      - DNA
      - Cancelled by client
      - Cancelled by service

  * stage
      Character.
      Treatment stage at which the CORE measure was collected.

      Example values:
        - A Assessment
        - D During Therapy
        - L Last Session

  * dateformgiven
      Date.
      Date the CORE questionnaire was sent to client. 
      It is typically at 2 pm the day before the appointment; 
      clients fill in the form at the start of the appt if not 
      completed beforehand.


5. ANALYSES PERFORMED
--------------------------------------------------------------------------------

5.1 Data Preparation

The script:

  * Standardises variable names.
  * Creates attendance categories.
  * Generates within-student session numbers.
  * Calculates time gaps between appointments.
  * Creates appointment interval categories.
  * Recodes treatment stage variables.

5.2 Missing Data Assessment

A logistic regression model is fitted to identify factors associated with
successful completion of a CORE measure.

Predictor variables include:

  * Session number
  * Attendance status
  * Treatment stage
  * CORE form type

Outputs include:

  * Completion rates
  * Odds ratios
  * Confidence intervals
  * Completion rate figures

5.3 Descriptive Statistics

The script produces summaries of:

  * Number of students
  * Number of therapists
  * Session volumes
  * Attendance patterns
  * CORE completion rates
  * Sessions attended per student
  * Attendance rates
  * Time between appointments
  * CORE score distributions

5.4 Longitudinal Outcome Modelling

A series of linear mixed-effects models are fitted to assess longitudinal
changes in CORE scores.

Model development includes:

  * Session effects
  * Random effects for students
  * Therapist-level clustering
  * Form type effects
  * Attendance status effects
  * Treatment stage effects
  * Time-gap effects
  * Session-by-attendance interactions

5.5 Model Diagnostics

Diagnostics are conducted on the final model to assess:

  * Residual normality
  * Homoscedasticity
  * Random-effects assumptions
  * Variance components
  * Model convergence

5.6 Secondary Analysis

For students with two or more recorded CORE measures:

  * First and last scores are identified.
  * Change scores are calculated.
  * Distributional assumptions are assessed.
  * Wilcoxon signed-rank tests are performed.
  * Effect sizes are estimated.
  * Supporting visualisations are produced.


6. OUTPUTS
--------------------------------------------------------------------------------
The script generates statistical summaries, model outputs, and figures
including:

  * CORE completion summaries
  * Missingness model results
  * Odds ratios and confidence intervals
  * Therapist completion rate summaries
  * Attendance summaries
  * Session summaries
  * CORE score summaries
  * Mixed-effects model results
  * Model comparison statistics
  * Model diagnostics
  * First-versus-last score analyses

Figures produced include:

  * Completion rate by session number
  * Missingness odds ratio plot
  * Therapist completion rate plot
  * Attendance rate distribution plot
  * Individual score trajectory plot
  * Mixed-effects coefficient plot
  * First-versus-last score plot


7. SOFTWARE & PACKAGE REQUIREMENTS
--------------------------------------------------------------------------------
The script was developed and tested using:

  * R version: R 4.5.1

Required R packages:

      - dplyr
      - tidyr
      - lme4
      - lmerTest
      - ggeffects
      - broom.mixed
      - ggplot2
      - rstatix
      - ggthemes
      - scales


To install the required packages in R, run:

install.packages(c(
  "dplyr",
  "tidyr",
  "lme4",
  "lmerTest",
  "ggeffects",
  "broom.mixed",
  "ggplot2",
  "rstatix",
  "ggthemes",
  "scales"
))


8. INSTRUCTIONS TO RUN THE CODE
--------------------------------------------------------------------------------
1. Download all files into a single folder.

2. Open RStudio and set the working directory to that folder.

3. Open and run MHAS_CORE_Outcome_Analysis.R from top to bottom.

4. By default, the script should be configured to read:

      "dummy_MHAS_CORE_data.csv"

5. Review the generated statistical outputs and figures.


9. LICENCE
--------------------------------------------------------------------------------
Repository's standard open re-use terms:

  * Non-Commercial Government License for public sector information

Copyright:
University of Bristol.

10. CITATION
--------------------------------------------------------------------------------
When referencing or adapting these materials, please acknowledge:

University of Bristol, Insight and Evaluation Team (2026). Mental Health 
Advisory Service (MHAS): CORE Outcome Measure Analysis. Analysis code and 
synthetic data.
