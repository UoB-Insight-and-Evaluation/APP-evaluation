# APP-evaluation

**Analysis code and synthetic datasets supporting the University of Bristol's annual Access and Participation Plan (APP) impact evaluation reports.**

## Overview

This repository contains analysis scripts, synthetic datasets and supporting documentation accompanying the University of Bristol's Access and Participation Plan (APP) evaluation reports.

It aims to support **methodological transparency, reproducibility of analytical workflows and sharing of evaluation methods** by making the approaches used in APP impact evaluations publicly accessible.

Materials are organised by reporting year, with separate folders for individual evaluations. The repository will be updated as new reports and supporting materials become available.

## Repository contents

| Reporting year | Description | Materials |
|---|---|---|
| 2025/26 | Analysis code and synthetic datasets accompanying the 2025/26 APP impact evaluations. | [2025-2026](./2025-2026/) |

Additional reporting years will be added as materials become available.

### Repository structure

```text
APP-evaluation/
├── README.md
└── 2025-2026/
    ├── README.md
    └── MHAS/
        ├── README.md
        ├── MHAS_CORE_Outcome_Analysis.R
        └── dummy_MHAS_CORE_data.csv
```

Each reporting year may contain:

- **Evaluation folders:** Materials for individual evaluations included in annual APP impact reporting.
- **Analysis scripts:** R or other statistical code implementing the analyses.
- **Synthetic datasets:** Artificially generated data reflecting the structure and variable formats of the original evaluation datasets.
- **Documentation:** Evaluation-specific READMEs describing methods, data requirements, software dependencies and instructions for running the code.

## Data availability and reproducibility

The original datasets used in APP impact evaluations may contain sensitive or confidential individual-level information and are not made publicly available where disclosure would be inappropriate.

Where appropriate, synthetic datasets are provided to demonstrate analytical methods without disclosing restricted information. These materials allow users to:

- Examine the statistical methods used in the evaluations.
- Run and test accompanying analysis scripts.
- Understand the structure and requirements of the input data.
- Adapt analytical approaches for other evaluation contexts.

> **Important:** Synthetic datasets do not contain original participant data. Analyses using them will not reproduce the findings presented in published evaluation reports. Results generated from synthetic data are illustrative and should not be interpreted as substantive evaluation findings.

## Using the repository

1. Select a reporting year from the table above.
2. Open the relevant evaluation folder.
3. Read its `README.md` for methods, data structure and software requirements.
4. Download the analysis scripts and synthetic datasets.
5. Follow the evaluation-specific instructions to run the analytical workflow.

Software requirements and methods may differ between evaluations.

## Licence

Copyright © University of Bristol.

The associated deposit in the University of Bristol Research Data Repository (data.bris) is made available under the **Non-Commercial Government Licence for public sector information**.

This licence permits reuse of covered information for non-commercial purposes, subject to its terms and attribution requirements. The licensing terms applicable to materials hosted in this GitHub repository should be confirmed separately, particularly for analysis code. Until confirmed, do not assume that the data.bris licence automatically applies to every file in this repository.

## Citation

When referencing or reusing materials from this repository, please acknowledge the University of Bristol's Insight and Evaluation Team and cite the relevant evaluation report.

Where available, follow the citation guidance in the individual evaluation folder.

## Contact

**Insight and Evaluation Team**  
University of Bristol  
[uob-evaluation@bristol.ac.uk](mailto:uob-evaluation@bristol.ac.uk)
