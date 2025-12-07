
# ==============================================================================
# Analysis: Solow Growth Model (Basic)
# Description: Testing the Solow Growth Model using multiple linear regression.
#              Models the relationship between Growth, Initial Income, Schooling, 
#              Savings Rate (csh_i), and Labor Growth (emp).
# ==============================================================================

# 1. Configuration & Libraries
if (!require("readxl")) install.packages("readxl")
if (!require("car")) install.packages("car")

library(readxl)
library(car)
library(here)

# Load Plotting Utilities
source(here("utils", "plotting.R"))

# Data Path (Assuming processed data from ETL pipeline)
DATA_PATH <- here("data", "merged_data.xlsx") # Adjust if needed

# 2. Data Loading
if (!file.exists(DATA_PATH)) {
  stop("Merged data not found. Run 'etl/data_processing_pipeline.R' first.")
}

mydata <- read_excel(DATA_PATH, sheet = 1)

# 3. Model Definitions

# Model 0: Base Model (Initial Income + Schooling)
model_0 <- lm(growth ~ `ln(initial_y)` + `ln(school)`, data = mydata)
cat("\n--- Model 0 Summary ---\n")
print(summary(model_0))

# Model 1: Added Savings Rate (Solow Variable 1)
# Note: Variable names must match actual Excel columns. 
# Using names from original code for consistency, assuming they exist in merged_data.
model_1 <- lm(growth ~ `ln(initial_y)` + `ln(school)` + `ln(avg_of_csh_i)`, data = mydata)
cat("\n--- Model 1 Summary (Added Savings) ---\n")
print(summary(model_1))

# Visualization: Savings vs Growth (Partial Out)
# Logic: Plot x1 (Savings) vs Growth, controlling for others if needed, or raw scatter.
# Using 'draw_growth_scatter' from utils
p1 <- draw_growth_scatter(mydata, 
                          x_var = "`ln(avg_of_csh_i)`", 
                          y_var = "growth", 
                          title_text = "Savings Rate vs Economic Growth",
                          x_lab = "Ln(Savings Rate)",
                          y_lab = "Growth Rate")
print(p1)


# Model 2: Added Population Growth (Solow Variable 2)
model_2 <- lm(growth ~ `ln(initial_y)` + `ln(school)` + `ln(avg_of_csh_i)` + `ln(avg_of_emp)`, data = mydata)
cat("\n--- Model 2 Summary (Added Pop Growth) ---\n")
print(summary(model_2))

# Visualization: Labor Growth vs Growth
p2 <- draw_growth_scatter(mydata, 
                          x_var = "`ln(avg_of_emp)`", 
                          y_var = "growth", 
                          title_text = "Labor Growth vs Economic Growth",
                          x_lab = "Ln(Labor Growth)",
                          y_lab = "Growth Rate")
print(p2)

# 4. Partial Regression (Partial Out) Analysis
# Demonstrate "Pure" effect of Savings Rate controlling for Initial Income & Schooling

# Step 1: Regress Savings on Controls
pure_x1 <- lm(`ln(avg_of_csh_i)` ~ `ln(initial_y)` + `ln(school)`, data = mydata)

# Step 2: Get Residuals
resid_x1 <- residuals(pure_x1)
resid_y <- residuals(model_0) # Growth residuals after controlling for base vars

# Step 3: Plot Partial Residuals
p3 <- draw_partial_plot(resid_x1, resid_y, "Partial Regression Plot: Savings Rate")
print(p3)

cat("Analysis Complete. Check plots for visual insights.\n")
