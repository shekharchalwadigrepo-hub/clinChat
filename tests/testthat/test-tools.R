test_that("clinical_tools returns expected tools", {
  data <- data.frame(age = 1:10, sex = rep(c("M", "F"), 5))
  tools <- clinical_tools(data)
  expect_type(tools, "list")
  expect_gte(length(tools), 8)
})

test_that("validate_column works", {
  data <- data.frame(age = 1:5, name = letters[1:5])
  expect_true(validate_column(data, "age", must_be_numeric = TRUE)$ok)
  expect_false(validate_column(data, "missing")$ok)
  expect_false(validate_column(data, "name", must_be_numeric = TRUE)$ok)
})

test_that("create_clinical_chat requires data.frame", {
  expect_error(create_clinical_chat("not a data frame"), "data.frame")
})
