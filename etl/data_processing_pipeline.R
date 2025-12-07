
# ==============================================================================
# ETL Pipeline: Global Economic Growth Data
# Description: Loads raw PWT and Foreign Aid data, cleanses, mult-joins, and exports 
#              processed datasets for analysis.
# ==============================================================================

# 1. Configuration & Libraries
if (!require("dplyr")) install.packages("dplyr")
if (!require("tidyr")) install.packages("tidyr")
if (!require("readxl")) install.packages("readxl")
if (!require("openxlsx")) install.packages("openxlsx")
if (!require("here")) install.packages("here")

library(dplyr)
library(tidyr)
library(readxl)
library(openxlsx)
library(here)

# Parameters
START_YEAR <- 1970
END_YEAR <- 2015
TARGET_YEAR_SPLIT <- 1976 # Special case for 1976 (due to fiscal year change in US data)
RAW_DATA_PATH <- "../data/"
OUTPUT_DATA_PATH <- "../data/"

# ==============================================================================
# 2. Data Loading
# ==============================================================================

# Helper function to read excel safely
read_data_safe <- function(file_name, sheet_name = 1) {
  path <- paste0(RAW_DATA_PATH, file_name)
  if (!file.exists(path)) {
    warning(paste("File not found:", path))
    return(NULL)
  }
  read_excel(path, sheet = sheet_name)
}

# Load Penn World Table
pwt <- read_data_safe("pwt1001.xlsx", sheet = "Data") # Assumed filename

# Load US Foreign Aid Data
df_aid <- read_data_safe("us_foreign_aid_country.xlsx") # Assumed filename

if (is.null(pwt) || is.null(df_aid)) {
  stop("Missing required input files. Please place 'pwt1001.xlsx' and 'us_foreign_aid_country.xlsx' in the data folder.")
}

# ==============================================================================
# 3. Data Cleaning & Transformation
# ==============================================================================

# 3.1 Clean PWT Data
filtered_pwt <- pwt %>%
  filter(year >= START_YEAR, year <= END_YEAR) %>%
  select(countrycode, country, year, cgdpo, csh_i) # GDP and Investment Share

# 3.2 Clean Aid Data & Handle 1976 Split
# Issue: 1976 data is split into "1976" and "1976tq" (Transition Quarter)
df_aid <- df_aid %>% mutate(`Fiscal Year` = as.character(`Fiscal Year`))

# Extract & Sum 1976 + 1976tq
aid_76 <- df_aid %>% filter(`Fiscal Year` == "1976")
aid_76tq <- df_aid %>% filter(`Fiscal Year` == "1976tq")

# Merge sum logic
aid_sum_76 <- left_join(aid_76, aid_76tq, by = "Country Code") %>%
  mutate(
    constant_amount = rowSums(select(., constant_amount.x, constant_amount.y), na.rm = TRUE) # Assumes col names from join
    # Note: actual column names depends on join suffix, safer to rename before join or check names. 
    # Simplified here based on original logic logic:
    # constant_76 = constant_amount, constant_76tq = constant_amount
  ) %>%
  mutate(`Fiscal Year` = "1976") %>%
  select(`Country Code`, `Fiscal Year`, constant_amount)

# Logic correction for safer join:
# Rename cols before join for clarity
aid_76_clean <- aid_76 %>% rename(amount_base = constant_amount) %>% select(`Country Code`, amount_base)
aid_76tq_clean <- aid_76tq %>% rename(amount_tq = constant_amount) %>% select(`Country Code`, amount_tq)

aid_sum_76_fixed <- left_join(aid_76_clean, aid_76tq_clean, by = "Country Code") %>%
  mutate(constant_amount = rowSums(select(., amount_base, amount_tq), na.rm = TRUE)) %>%
  mutate(`Fiscal Year` = "1976") %>%
  select(`Country Code`, `Fiscal Year`, constant_amount)

# Remove original 1976 entries and append fixed ones
df_aid_clean <- df_aid %>% 
  filter(!(`Fiscal Year` %in% c("1976", "1976tq"))) %>%
  select(`Country Code`, `Fiscal Year`, constant_amount) # Consistency

df_aid_final <- bind_rows(df_aid_clean, aid_sum_76_fixed) %>%
  arrange(`Country Code`, `Fiscal Year`)

# Standardize Columns
colnames(df_aid_final) <- c("countrycode", "year", "constant_amount")
df_aid_final$year <- as.numeric(df_aid_final$year)

# Filter Years
filtered_aid <- df_aid_final %>%
  filter(year >= START_YEAR, year <= END_YEAR)

# ==============================================================================
# 4. Merging Datasets
# ==============================================================================

merged_data <- left_join(filtered_aid, filtered_pwt, by = c("countrycode", "year"))

# Feature Engineering: Aid portion relative to GDP
merged_data <- merged_data %>%
  mutate(constant_to_cgdpo = constant_amount / cgdpo)

# Export Merged Data
write.xlsx(merged_data, paste0(OUTPUT_DATA_PATH, "merged_data.xlsx"))
cat("Exported merged_data.xlsx\n")


# ==============================================================================
# 5. Categorical Mode Analysis (Optional Step from Original Code)
# ==============================================================================
# Calculates the most frequent (mode) category for each country (Region, Income Group, etc.)

# Using original df_aid to access categorical columns
df_categorical <- df_aid %>%
  mutate(year = as.numeric(ifelse(`Fiscal Year` == "1976tq", 1976, `Fiscal Year`))) %>% # Simple fix for numeric conversion
  filter(year >= START_YEAR, year <= END_YEAR) %>%
  select(countrycode = `Country Code`, RegionID = `Region ID`, IncomeGroup = `Income Group Acronym`, TransactionType = `Transaction Type ID`)

# Pivot Long
df_long <- df_categorical %>%
  pivot_longer(cols = -countrycode, names_to = "variable", values_to = "value")

# Calculate Frequency
mode_table <- df_long %>%
  group_by(countrycode, variable, value) %>%
  summarise(count = n(), .groups = "drop") %>%
  group_by(countrycode, variable) %>%
  slice_max(order_by = count, n = 1, with_ties = FALSE) %>% # Get Mode
  ungroup() %>%
  select(countrycode, variable, value) %>%
  pivot_wider(names_from = variable, values_from = value, names_prefix = "mode_")

# Export Type Data
write.xlsx(mode_table, paste0(OUTPUT_DATA_PATH, "country_types.xlsx"))
cat("Exported country_types.xlsx\n")
