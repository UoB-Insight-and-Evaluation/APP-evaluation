================================================================================
TITLE: Contextual and Guaranteed Offers Evaluation: IMD and Access to HE 
       Analysis Scripts and Synthetic Test Data
================================================================================

1. OVERVIEW
--------------------------------------------------------------------------------
This deposit contains the R analysis scripts accompanying the University of 
Bristol impact report evaluating Contextual Offers (CO) and Guaranteed Offers 
(GO). The scripts perform statistical analyses, generate summary tables and figures
assessing application and offer rates across two applicant groups:
  1) Index of Multiple Deprivation (IMD)
  2) Access to Higher Education (Access to HE) diploma applicants

Because the underlying student admissions records cannot be shared publicly, 
this deposit includes two 15-row synthetic datasets that mirror the exact 
structure of the restricted data so the scripts can be run and verified.

Associated Report: Contextual and Guaranteed offers: Access and Participation Plan Evaluation Report 2025/26 
Authors / Contact: Data, Insight and Evaluation Team, University of Bristol
                   uob-evaluation@bristol.ac.uk
Date of Deposit:   2026-12-01


2. DATA AVAILABILITY & SYNTHETIC DATA NOTICE
--------------------------------------------------------------------------------
* Restricted Source Data: The original student admissions datasets contain 
  sensitive, individual-level institutional records and cannot be published 
  under UK GDPR and University of Bristol data protection policies.
* Synthetic Test Data: The included CSV files ("dummy_imd_applications_offers.csv" 
  and "dummy_accesstoHE_applications_offers.csv") contain 15 rows of entirely 
  fabricated data. They are provided solely to demonstrate the required input 
  schema and allow users to execute the scripts end-to-end.
* IMPORTANT: Running the scripts on the synthetic datasets produces placeholder 
  outputs for code-testing purposes only and WILL NOT match the statistical 
  results published in the impact report.


3. FILE INVENTORY
--------------------------------------------------------------------------------
Ensure all files listed below are saved in the same working directory before 
running the scripts:

  * readme.txt
      This documentation file.

  * imd_analysis.R
      R script performing logistic regression models, interaction tests, estimated marginal means (Offer Rates) and 
      difference-in-differences comparisons. It also produces a summary workbook and publication-ready figures for   
      the IMD offer rate analysis.

  * accesstoHE_analysis.R
      R script performing logistic regression models, interaction tests and estimated marginal means. It also
      produces a summary workbook for the Access to HE offer rate analysis.

  * dummy_imd_applications_offers.csv
      15-row synthetic dataset matching the schema of the IMD admissions data.

  * dummy_accesstoHE_applications_offers.csv
      15-row synthetic dataset matching the schema of the Access to HE 
      admissions data.


4. DATA DICTIONARY (INPUT SCHEMA)
--------------------------------------------------------------------------------
4A. dummy_imd_applications_offers.csv
  * Unique ID : numeric - unique application ID
  * Entry year at end of cycle : character - entry year of application e.g. 25/26
  * IMD_QUINTILE : numeric - IMD Quintile of 1-5 (IMD2019)
  * Applications: numeric - binary variable denoting application made (1) or not made (0)
  * Offers: numeric - binary variable denoting application received an offer (1) or no offer (0)

4B. dummy_accesstoHE_applications_offers.csv
  * NEW_UNIQUE_ID : numeric - unique application ID
  * CAP_CYCL : numeric - the admissions cycle of the application e.g. 2025
  * MATURE_YN : character - applicant mature status (yes/no)
  * APPLICATION : numeric - binary variable denoting application made (1) or not made (0)
  * OFFER: numeric - binary variable denoting application received an offer (1) or no offer (0)



5. SOFTWARE & PACKAGE REQUIREMENTS
--------------------------------------------------------------------------------
The scripts were developed and tested using:
  * R version: R version 4.5.1
  * Required R packages:
      - tidyverse (v 2.0.0)
      - emmeans   (v 2.0.5)
      - openxlsx  (v 4.2.9)
      - dplyr	  (v 1.2.1) 
      - tidyr	  (v 1.3.2)  
      - broom	  (v 1.0.12)




To install the required packages in R, run:
  install.packages(c("tidyverse", "emmeans", "openxlsx","dplyr","tidyr","broom"))


6. INSTRUCTIONS TO RUN THE CODE
--------------------------------------------------------------------------------
1. Download all files from this folder into a single folder.
2. Open RStudio and set your working directory to that folder:
   - Session -> Set Working Directory -> To Source File Location
3. Open and run [IMD_analysis_script.R] from top to bottom.
   - By default, it reads "dummy_imd_applications_offers.csv".
   - Generated test output: "IMD_Offer_Rate_DiD_Analysis.xlsx"
4. Open and run [AccessToHE_analysis_script.R] from top to bottom.
   - By default, it reads "dummy_accesstoHE_applications_offers.csv".
   - Generated test output: "Access_to_HE_Results.xlsx"


7. LICENCE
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
