
# ==============================================================================
# Analysis: Robustness Checks
# Description: Advanced diagnostics for the Solow Growth Model.
#              Includes Model Comparison (ANOVA), Stargazer tables, 
#              Multicollinearity check (VIF), and Added Variable Plots.
# ==============================================================================

# 1. Configuration & Libraries
if (!require("stargazer")) install.packages("stargazer")
if (!require("car")) install.packages("car")

library(stargazer)
library(car)
library(readxl)
library(here)

DATA_PATH <- here("data", "merged_data.xlsx")

if (!file.exists(DATA_PATH)) {
  stop("Merged data not found. Run 'etl/data_processing_pipeline.R' first.")
}

mydata <- read_excel(DATA_PATH, sheet = 1)


# 2. Re-fit Models (Ensure context exists if running separately)
# Note: In a real project, you might save models to .RData, but re-fitting is fast here.
model_0 <- lm(growth ~ `ln(initial_y)` + `ln(school)`, data = mydata)
model_1 <- lm(growth ~ `ln(initial_y)` + `ln(school)` + `ln(avg_of_csh_i)`, data = mydata)
model_2 <- lm(growth ~ `ln(initial_y)` + `ln(school)` + `ln(avg_of_csh_i)` + `ln(avg_of_emp)`, data = mydata)


# 3. Model Comparison (ANOVA)
cat("\n[1] ANOVA Test: Model 1 vs Model 2\n")
# Tests if adding Labor Growth (x2) significantly improves the model
anova_res <- anova(model_1, model_2)
print(anova_res)

# Interpretation Hint:
if (anova_res$`Pr(>F)`[2] < 0.05) {
  cat(">> Result: Model 2 is significantly better (Variable added is significant).\n")
} else {
  cat(">> Result: No significant improvement by adding Labor Growth variable.\n")
}


# 4. Publication-Ready Tables (Stargazer)
cat("\n[2] Generating Stargazer Table (Text output)\n")
# Generates a text-based table comparing all models. 
# Copy-paste this into your Latex/Markdown report.
stargazer(model_0, model_1, model_2, 
          type = "text", 
          title = "Regression Results: Solow Growth Model",
          keep.stat = c("n", "rsq", "adj.rsq", "f"),
          digits = 3)


# 5. Multicollinearity Check (VIF)
cat("\n[3] Variance Inflation Factor (VIF) Check\n")
vif_res <- vif(model_2)
print(vif_res)

if (any(vif_res > 10)) {
  cat(">> Warning: High multicollinearity detected (VIF > 10).\n")
} else {
  cat(">> Pass: Multicollinearity is within acceptable limits (VIF < 10).\n")
}


# 6. Added Variable Plot (AvPlots)
# Visualizes the marginal effect of one variable given the others are in the model.
cat("\n[4] Generating Added Variable Plots\n")

# Need to set graphics device if running in non-interactive mode, 
# but for RStudio user, standard plot() works.
avPlots(model_2, main = "Added Variable Plots - Model 2")
