
# ==============================================================================
# Utility Functions for Visualization
# ==============================================================================

if (!require("ggplot2")) install.packages("ggplot2")
library(ggplot2)

#' Draw Scatter Plot with Regression Line
#'
#' @param data Dataframe containing the variables.
#' @param x_var String. Name of the X-axis variable.
#' @param y_var String. Name of the Y-axis variable.
#' @param title_text String. Title of the plot.
#' @param x_lab String. Label for X-axis.
#' @param y_lab String. Label for Y-axis.
#' @return A ggplot object.
draw_growth_scatter <- function(data, x_var, y_var, title_text, x_lab = NULL, y_lab = NULL) {
  
  # Use default labels if not provided
  if (is.null(x_lab)) x_lab <- x_var
  if (is.null(y_lab)) y_lab <- y_var
  
  p <- ggplot(data, aes_string(x = x_var, y = y_var)) + # aes_string for compatibility with string inputs
    geom_point(alpha = 0.6, color = "blue") +
    geom_smooth(method = "lm", se = FALSE, color = "red", linetype = "dashed") +
    labs(title = title_text, x = x_lab, y = y_lab) +
    theme_minimal()
  
  return(p)
}

#' Draw Partial Residual Plot
#'
#' @param x_resid Numeric vector. Residuals of the explanatory variable.
#' @param y_resid Numeric vector. Residuals of the dependent variable.
#' @param title_text String. Title of the plot.
#' @return A ggplot object.
draw_partial_plot <- function(x_resid, y_resid, title_text) {
  
  df_temp <- data.frame(X_Resid = x_resid, Y_Resid = y_resid)
  
  p <- ggplot(df_temp, aes(x = X_Resid, y = Y_Resid)) +
    geom_point(alpha = 0.6, color = "darkgreen") +
    geom_smooth(method = "lm", se = FALSE, color = "red") +
    labs(
      title = title_text,
      x = "Residuals of Explanatory Var (Controlled)",
      y = "Residuals of Growth Rate (Controlled)"
    ) +
    theme_minimal()
  
  return(p)
}
