test_that("label_ipea() uses a dot for thousands and a comma for decimals", {
  expect_equal(label_ipea()(c(1500, 20000, 1250000)), c("1.500", "20.000", "1.250.000"))
  expect_equal(label_ipea()(c(0.5, 1.25)), c("0,50", "1,25"))
  expect_equal(label_ipea(accuracy = 0.1)(c(3, 12.345)), c("3,0", "12,3"))
})

test_that("label_ipea(decimal.mark = '.') uses the English format", {
  expect_equal(label_ipea(decimal.mark = ".", accuracy = 0.1)(c(1500.5, 20000)), c("1,500.5", "20,000.0"))
  expect_equal(label_ipea(decimal.mark = ".")(c(1500, 20000)), c("1,500", "20,000"))
})

test_that("years get no thousands separator", {
  expect_equal(label_ipea()(2015:2017), c("2015", "2016", "2017"))
  expect_equal(label_ipea()(c(1995, NA, 2020)), c("1995", NA, "2020"))
  # fora do intervalo, ou com decimais, nao sao anos
  expect_equal(label_ipea()(c(2000, 2500)), c("2.000", "2.500"))
  expect_equal(label_ipea()(c(1500, 2000)), c("1.500", "2.000"))
})

test_that("the year argument overrides the automatic detection", {
  expect_equal(label_ipea(year = FALSE)(c(1900, 2000, 2100)), c("1.900", "2.000", "2.100"))
  expect_equal(label_ipea(year = TRUE)(c(10000, 20000)), c("10000", "20000"))
})

test_that("label_ipea() validates its arguments", {
  expect_error(label_ipea(decimal.mark = ";"), 'must be "," or "."')
  expect_error(label_ipea(year = "sim"), "NA, TRUE or FALSE")
})

test_that("other arguments are passed on to scales::label_number()", {
  expect_equal(label_ipea(accuracy = 0.1, scale = 1e-3, suffix = " mil")(c(1500, 20000)),
               c("1,5 mil", "20,0 mil"))
})
