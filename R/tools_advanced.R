# Enhanced tools with better validation and privacy controls ------------------

#' Validate column exists and optionally check type
#' @noRd
validate_column <- function(data, column, must_be_numeric = FALSE) {
  if (is.null(column) || !nzchar(column)) {
    return(list(ok = FALSE, error = "Column name is required"))
  }
  if (!column %in% names(data)) {
    return(list(ok = FALSE, error = glue::glue("Column '{column}' not found in the dataset")))
  }
  if (must_be_numeric && !is.numeric(data[[column]])) {
    return(list(ok = FALSE, error = glue::glue("Column '{column}' must be numeric")))
  }
  list(ok = TRUE)
}

tool_histogram <- function(data) {
  ellmer::tool(
    fun = function(column) {
      check <- validate_column(data, column, must_be_numeric = TRUE)
      if (!check$ok) return(list(error = check$error))
      
      x <- data[[column]]
      list(
        type = "histogram",
        column = column,
        n = sum(!is.na(x)),
        n_missing = sum(is.na(x)),
        mean = round(mean(x, na.rm = TRUE), 2),
        median = round(median(x, na.rm = TRUE), 2),
        sd = round(sd(x, na.rm = TRUE), 2),
        min = min(x, na.rm = TRUE),
        max = max(x, na.rm = TRUE),
        message = "Histogram summary generated successfully"
      )
    },
    name = "create_histogram",
    description = "Generate a histogram summary for a numeric column including key statistics.",
    arguments = list(
      column = ellmer::type_string("Name of the numeric column to plot")
    )
  )
}

tool_barplot <- function(data) {
  ellmer::tool(
    fun = function(column, top_n = 10) {
      check <- validate_column(data, column)
      if (!check$ok) return(list(error = check$error))
      
      tab <- sort(table(data[[column]], useNA = "ifany"), decreasing = TRUE)
      top <- head(tab, top_n)
      
      list(
        type = "barplot",
        column = column,
        total_categories = length(tab),
        top_counts = as.list(top),
        message = glue::glue("Bar plot summary for top {length(top)} categories")
      )
    },
    name = "create_barplot",
    description = "Create a bar plot summary showing the most frequent values in a column.",
    arguments = list(
      column = ellmer::type_string("Name of the categorical column"),
      top_n = ellmer::type_number("Number of top categories to return (default 10)", required = FALSE)
    )
  )
}

tool_boxplot <- function(data) {
  ellmer::tool(
    fun = function(numeric_col, group_col = NULL) {
      check <- validate_column(data, numeric_col, must_be_numeric = TRUE)
      if (!check$ok) return(list(error = check$error))
      
      if (!is.null(group_col) && group_col != "") {
        check2 <- validate_column(data, group_col)
        if (!check2$ok) return(list(error = check2$error))
      }
      
      x <- data[[numeric_col]]
      result <- list(
        type = "boxplot",
        numeric_col = numeric_col,
        group_col = group_col,
        n = sum(!is.na(x)),
        median = round(median(x, na.rm = TRUE), 2),
        q1 = round(quantile(x, 0.25, na.rm = TRUE), 2),
        q3 = round(quantile(x, 0.75, na.rm = TRUE), 2)
      )
      result$message <- "Boxplot summary generated"
      result
    },
    name = "create_boxplot",
    description = "Generate a boxplot summary of a numeric variable, optionally grouped.",
    arguments = list(
      numeric_col = ellmer::type_string("Numeric column to plot"),
      group_col = ellmer::type_string("Optional grouping column", required = FALSE)
    )
  )
}

tool_filter <- function(data) {
  ellmer::tool(
    fun = function(expression) {
      if (is.null(expression) || !nzchar(expression)) {
        return(list(error = "Filter expression is required"))
      }
      
      # Basic safety: reject potentially dangerous expressions
      if (grepl("system|file\\.|source|eval|parse", expression, ignore.case = TRUE)) {
        return(list(error = "Expression contains disallowed functions"))
      }
      
      tryCatch({
        filtered <- dplyr::filter(data, !!rlang::parse_expr(expression))
        list(
          success = TRUE,
          n_original = nrow(data),
          n_filtered = nrow(filtered),
          percent_kept = round(100 * nrow(filtered) / nrow(data), 1),
          message = glue::glue("Filtered from {nrow(data)} to {nrow(filtered)} rows")
        )
      }, error = function(e) {
        list(error = "Could not apply filter. Check the expression syntax.")
      })
    },
    name = "filter_data",
    description = "Filter the dataset using a simple condition (e.g., age > 65 & sex == 'F').",
    arguments = list(
      expression = ellmer::type_string("R expression for filtering (e.g., 'age >= 65')")
    )
  )
}

tool_demographics <- function(data) {
  ellmer::tool(
    fun = function() {
      n <- nrow(data)
      numeric_cols <- names(data)[vapply(data, is.numeric, logical(1))]
      factor_cols <- names(data)[vapply(data, function(x) is.factor(x) || is.character(x), logical(1))]
      
      result <- list(n_subjects = n)
      
      # Numeric summaries (limit to first 8)
      if (length(numeric_cols) > 0) {
        nums <- numeric_cols[seq_len(min(8, length(numeric_cols)))]
        result$numeric_variables <- lapply(nums, function(col) {
          x <- data[[col]]
          list(
            mean = round(mean(x, na.rm = TRUE), 2),
            sd = round(sd(x, na.rm = TRUE), 2),
            median = round(median(x, na.rm = TRUE), 2),
            n_missing = sum(is.na(x))
          )
        })
        names(result$numeric_variables) <- nums
      }
      
      # Categorical summaries (limit to first 6)
      if (length(factor_cols) > 0) {
        cats <- factor_cols[seq_len(min(6, length(factor_cols)))]
        result$categorical_variables <- lapply(cats, function(col) {
          tab <- sort(table(data[[col]], useNA = "ifany"), decreasing = TRUE)
          as.list(head(tab, 8))
        })
        names(result$categorical_variables) <- cats
      }
      
      result$message <- "Demographics and baseline characteristics summary generated"
      result
    },
    name = "demographics_summary",
    description = "Generate a structured demographics and baseline characteristics summary."
  )
}

tool_ae_summary <- function(data) {
  ellmer::tool(
    fun = function(ae_col = NULL, serious_col = NULL) {
      if (is.null(ae_col)) {
        return(list(error = "Please specify the column containing adverse event terms (ae_col)"))
      }
      check <- validate_column(data, ae_col)
      if (!check$ok) return(list(error = check$error))
      
      tab <- sort(table(data[[ae_col]], useNA = "ifany"), decreasing = TRUE)
      result <- list(
        total_events = sum(tab),
        unique_terms = length(tab),
        top_10_aes = as.list(head(tab, 10))
      )
      
      if (!is.null(serious_col) && serious_col %in% names(data)) {
        result$serious_events <- sum(data[[serious_col]] %in% c(TRUE, "Y", "Yes", "Serious", 1), na.rm = TRUE)
      }
      
      result$message <- "Adverse event summary generated"
      result
    },
    name = "ae_summary",
    description = "Summarize adverse events by preferred term, with optional serious event count.",
    arguments = list(
      ae_col = ellmer::type_string("Column name containing adverse event terms"),
      serious_col = ellmer::type_string("Optional column indicating serious AEs", required = FALSE)
    )
  )
}
