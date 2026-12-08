# Additional practical tools -------------------------------------------------

tool_lab_summary <- function(data) {
  ellmer::tool(
    fun = function(lab_col = NULL, flag_col = NULL) {
      if (is.null(lab_col)) {
        return(list(error = "Please specify a laboratory value column (lab_col)"))
      }
      check <- validate_column(data, lab_col, must_be_numeric = TRUE)
      if (!check$ok) return(list(error = check$error))
      
      x <- data[[lab_col]]
      result <- list(
        column = lab_col,
        n = sum(!is.na(x)),
        mean = round(mean(x, na.rm = TRUE), 2),
        median = round(median(x, na.rm = TRUE), 2),
        sd = round(sd(x, na.rm = TRUE), 2),
        min = min(x, na.rm = TRUE),
        max = max(x, na.rm = TRUE)
      )
      
      if (!is.null(flag_col) && flag_col %in% names(data)) {
        flags <- table(data[[flag_col]], useNA = "ifany")
        result$abnormal_flags <- as.list(flags)
      }
      
      result$message <- "Laboratory summary generated"
      result
    },
    name = "lab_summary",
    description = "Summarize a laboratory parameter with optional abnormal flag counts.",
    arguments = list(
      lab_col = ellmer::type_string("Numeric laboratory value column"),
      flag_col = ellmer::type_string("Optional column with abnormal flags (H/L/N)", required = FALSE)
    )
  )
}

tool_treatment_summary <- function(data) {
  ellmer::tool(
    fun = function(treatment_col, response_col = NULL) {
      check <- validate_column(data, treatment_col)
      if (!check$ok) return(list(error = check$error))
      
      tab <- table(data[[treatment_col]], useNA = "ifany")
      result <- list(
        treatment_counts = as.list(tab),
        total = sum(tab)
      )
      
      if (!is.null(response_col) && response_col %in% names(data)) {
        xt <- table(data[[treatment_col]], data[[response_col]])
        result$response_by_treatment <- as.list(xt)
      }
      
      result$message <- "Treatment arm summary generated"
      result
    },
    name = "treatment_summary",
    description = "Summarize subjects by treatment arm, optionally with response rates.",
    arguments = list(
      treatment_col = ellmer::type_string("Column containing treatment arm"),
      response_col = ellmer::type_string("Optional response or outcome column", required = FALSE)
    )
  )
}

tool_missing_summary <- function(data) {
  ellmer::tool(
    fun = function() {
      miss <- sapply(data, function(x) sum(is.na(x)))
      miss_pct <- round(100 * miss / nrow(data), 1)
      vars_with_missing <- miss[miss > 0]
      
      list(
        n_rows = nrow(data),
        n_columns = ncol(data),
        variables_with_missing = length(vars_with_missing),
        missing_counts = as.list(head(sort(vars_with_missing, decreasing = TRUE), 15)),
        message = "Missing data summary generated"
      )
    },
    name = "missing_data_summary",
    description = "Summarize missing data across all variables."
  )
}
