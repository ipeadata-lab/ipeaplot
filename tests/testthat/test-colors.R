eh_hex <- function(x) all(grepl("^#[0-9A-F]{6}$", x))

test_that("qualitative palettes are valid, unique hex colours", {
  for (nome in ipea_styles()) {
    cores <- ipea_colors(nome)
    expect_true(eh_hex(cores))
    expect_equal(anyDuplicated(cores), 0L)
    expect_gte(length(cores), 6)
  }
})

test_that("palettes keep the order measured in the publications", {
  expect_equal(ipea_colors("td", 4), c("#02377C", "#0073AE", "#00B0DE", "#ADCDEC"))
  expect_equal(ipea_colors("nt", 3), c("#4A001F", "#782368", "#A54A8C"))
  expect_equal(ipea_colors("livro", 3), c("#005B7F", "#0097C1", "#ABD3E2"))
})

test_that("the generic style uses the blue palette", {
  expect_equal(ipea_colors("ipea"), ipea_colors("td"))
})

test_that("ipea_colors() returns the first n colours and reverses on request", {
  expect_length(ipea_colors("td", 1), 1)
  expect_equal(ipea_colors("td", 0), character(0))
  expect_equal(ipea_colors("td", 3, reverse = TRUE), rev(ipea_colors("td", 3)))
})

test_that("a qualitative palette cannot be stretched", {
  n_max <- length(ipea_colors("nt"))
  expect_error(ipea_colors("nt", n_max + 1), "has 6 colours")
})

test_that("ipea_colors() validates n and reverse", {
  expect_error(ipea_colors("td", -1), "non-negative")
  expect_error(ipea_colors("td", 2.5), "whole number")
  expect_error(ipea_colors("td", c(1, 2)), "single")
  expect_error(ipea_colors("td", 2, reverse = NA), "TRUE or FALSE")
})

test_that("sequential palettes interpolate from the darkest to the lightest tone", {
  cores <- ipea_colors("td", 10, type = "sequential")
  expect_length(cores, 10)
  expect_true(eh_hex(cores))
  ancoras <- ipea_colors("td", type = "sequential")
  expect_equal(cores[1], ancoras[1])
  expect_equal(cores[10], ancoras[length(ancoras)])
  # luminancia crescente: do escuro para o claro
  lum <- colSums(grDevices::col2rgb(cores) * c(0.2126, 0.7152, 0.0722))
  expect_true(all(diff(lum) > 0))
  expect_equal(ipea_colors("td", 1, type = "sequential"), ancoras[1])
  expect_equal(ipea_colors("td", 0, type = "sequential"), character(0))
})

test_that("ipea_pal() returns a palette function", {
  pal <- ipea_pal("nt")
  expect_type(pal, "closure")
  expect_equal(pal(2), ipea_colors("nt", 2))
  expect_equal(ipea_pal("td", type = "sequential")(5), ipea_colors("td", 5, type = "sequential"))
  expect_equal(ipea_pal("td", reverse = TRUE)(3), rev(ipea_colors("td", 3)))
})

# ---- escalas -----------------------------------------------------------------

camada <- function(p, i = 1) ggplot2::layer_data(p, i)

test_that("discrete colour scale applies the palette in order", {
  df <- data.frame(x = 1:3, y = 1:3, g = c("a", "b", "c"))
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y, colour = g)) + ggplot2::geom_point() +
    scale_colour_ipea_d("td")
  expect_equal(camada(p)$colour, c("#02377C", "#0073AE", "#00B0DE"))
})

test_that("discrete fill scale applies the palette of the chosen style", {
  df <- data.frame(x = c("a", "b"), y = 1:2)
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y, fill = x)) + ggplot2::geom_col() +
    scale_fill_ipea_d("nt")
  expect_equal(camada(p)$fill, c("#4A001F", "#782368"))
})

test_that("sequential type works for ordered categories beyond the fixed palette", {
  df <- data.frame(x = 1:10, y = 1, g = factor(1:10))
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y, fill = g)) + ggplot2::geom_col() +
    scale_fill_ipea_d("td", type = "sequential")
  expect_equal(camada(p)$fill, ipea_colors("td", 10, type = "sequential"))
})

test_that("continuous scales run from light (low) to dark (high)", {
  df <- data.frame(x = 1:3, y = 1:3, z = c(0, 5, 10))
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y, colour = z)) + ggplot2::geom_point() +
    scale_colour_ipea_c("td")
  cores <- toupper(camada(p)$colour)
  ancoras <- ipea_colors("td", type = "sequential")
  expect_equal(cores[1], ancoras[length(ancoras)])
  expect_equal(cores[3], ancoras[1])

  p_fill <- ggplot2::ggplot(df, ggplot2::aes(x, y, fill = z)) + ggplot2::geom_tile() +
    scale_fill_ipea_c("td", reverse = TRUE)
  expect_equal(toupper(camada(p_fill)$fill)[1], ancoras[1])
})

test_that("aliases point to the same functions", {
  expect_identical(scale_color_ipea_d, scale_colour_ipea_d)
  expect_identical(scale_color_ipea_c, scale_colour_ipea_c)
  expect_identical(scale_colour_ipea, scale_colour_ipea_d)
  expect_identical(scale_color_ipea, scale_colour_ipea_d)
  expect_identical(scale_fill_ipea, scale_fill_ipea_d)
})

test_that("scales pass arguments on to ggplot2", {
  sc <- scale_fill_ipea_d("td", name = "Regiao")
  expect_equal(sc$name, "Regiao")
  expect_error(scale_fill_ipea_d("td", type = "divergente"))
})
