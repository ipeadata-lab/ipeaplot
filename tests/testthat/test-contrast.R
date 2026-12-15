test_that("dark backgrounds get white text and light ones get the ink colour", {
  expect_equal(ipea_contrast_color("#02377C"), "white")
  expect_equal(ipea_contrast_color("#4A001F"), "white")
  expect_equal(ipea_contrast_color("#ADCDEC"), "#231F20")
  expect_equal(ipea_contrast_color("#FAD5E5"), "#231F20")
  expect_equal(ipea_contrast_color(c("black", "white")), c("white", "#231F20"))
})

test_that("ipea_contrast_color() is vectorised and keeps NA", {
  cores <- ipea_colors("td")
  expect_length(ipea_contrast_color(cores), length(cores))
  expect_equal(ipea_contrast_color(c("#02377C", NA)), c("white", NA))
  expect_equal(ipea_contrast_color(character(0)), character(0))
  expect_null(names(ipea_contrast_color("navy")))
})

test_that("the first colour of every palette is dark enough for white labels", {
  for (nome in ipea_styles()) {
    expect_equal(ipea_contrast_color(ipea_colors(nome, 1)), "white")
  }
})
