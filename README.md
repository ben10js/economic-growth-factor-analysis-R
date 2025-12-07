# 📈 Economic Growth Factor Analysis & ETL Pipeline

This repository hosts a comprehensive analysis of the Solow Growth Model using econometric techniques, supported by a robust data processing pipeline. It combines data engineering (ETL) and rigorous statistical analysis to explore the determinants of economic growth.

## 🗂️ Project Structure

```
├── etl/
│   └── data_processing_pipeline.R # Extracts PWT/Aid data, cleans, and merges them.
├── analysis/
│   ├── 01_solow_model_base.R     # Basic Solow Model (OLS) & Visualization.
│   └── 02_robustness_check.R     # Advanced Diagnostics (ANOVA, VIF, Stargazer).
├── utils/
│   └── plotting.R                # Helper functions for standardizing visualizations.
├── data/
│   └── README.md                 # Place 'pwt1001.xlsx' and 'us_foreign_aid_country.xlsx' here.
└── README.md
```

## 🚀 Key Features

### 1. ETL Pipeline (Data Engineering)
- **Script**: `etl/data_processing_pipeline.R`
- **Logic**: Handles complex data issues such as the 1976 US Fiscal Year split, merges Penn World Table (PWT) economic indicators with US Foreign Aid data, and calculates categorical mode statistics.

### 2. Solow Model Analysis (Econometrics)
- **Script**: `analysis/01_solow_model_base.R`
- **Models**:
    - **Model 0**: Base Convergence (Initial Income + Schooling)
    - **Model 1**: Added Physical Capital (Savings Rate)
    - **Model 2**: Added Population Dynamics (Labor Growth)
- **Visualization**: Partial regression plots to isolate the effect of specific variables.

### 3. Robustness Verification
- **Script**: `analysis/02_robustness_check.R`
- **Checks**:
    - **ANOVA**: Statistically verifies if Model 2 offers a significant improvement over Model 1.
    - **VIF**: Detects multicollinearity issues among predictors.
    - **Stargazer**: Generates publication-quality regression tables.

## 🛠️ How to Reproduce

1.  **Prepare Data**:
    *   Download [Penn World Table (version 10.0 or 10.01)](https://www.rug.nl/ggdc/productivity/pwt/) (`pwt1001.xlsx`).
    *   Get `us_foreign_aid_country.xlsx`.
    *   Place both files in the `data/` directory.

2.  **Run Pipeline**:
    *   Execute `etl/data_processing_pipeline.R`.
    *   This will generate `merged_data.xlsx` in the `data/` folder.

3.  **Run Analysis**:
    *   Execute `analysis/01_solow_model_base.R` for initial results.
    *   Execute `analysis/02_robustness_check.R` for diagnostic tests.
