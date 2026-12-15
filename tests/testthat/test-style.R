test_that("ipea_styles() lists the five styles, generic first", {
  expect_equal(ipea_styles(), c("ipea", "td", "nt", "livro", "relatorio"))
})

test_that("ipea_style() defaults to the generic style", {
  s <- ipea_style()
  expect_s3_class(s, "ipea_style")
  expect_equal(s$name, "ipea")
})

test_that("ipea_style() is case-insensitive and accepts a style object", {
  expect_equal(ipea_style("TD")$name, "td")
  expect_identical(ipea_style(ipea_style("nt")), ipea_style("nt"))
})

test_that("ipea_style() rejects unknown styles and bad input", {
  expect_error(ipea_style("revista"), "Unknown style")
  expect_error(ipea_style(c("td", "nt")), "single string")
  expect_error(ipea_style(NA_character_), "single string")
  expect_error(ipea_style(1), "single string")
})

test_that("every style carries the specification of the Editorial Manual", {
  for (nome in ipea_styles()) {
    s <- ipea_style(nome)
    expect_equal(s$text_size, 7)          # eixos e legendas
    expect_equal(s$label_size, 6)         # dados internos
    expect_equal(s$axis_linewidth, 0.5)   # eixos, fechamento e hastes
    expect_equal(s$grid_linewidth, 0.5)   # grade
    expect_equal(s$tick_length, 2)        # hastes, em mm
    expect_equal(s$linewidth, 1.5)        # linhas das series
    expect_equal(s$dash, c(2, 2))         # tracejado
    expect_equal(s$legend_key, 2)         # amostra da legenda, em mm
    expect_equal(s$legend_line, 4)        # amostra de linha, em mm
    expect_equal(s$point_shape, 16)       # circulo
  }
})

test_that("figure widths follow the measured publications", {
  expect_equal(ipea_style("ipea")$width, 164)
  expect_equal(ipea_style("td")$width, 164)
  expect_equal(ipea_style("nt")$width, 164)
  expect_equal(ipea_style("livro")$width, 124)
  expect_equal(ipea_style("relatorio")$width, 144)
})

test_that("print method shows the style name and returns it invisibly", {
  expect_output(print(ipea_style("td")), "td")
  utils::capture.output(res <- withVisible(print(ipea_style("td"))))
  expect_false(res$visible)
})

test_that("the report style has the palette of the books on a wider page", {
  l <- ipea_style("livro"); r <- ipea_style("relatorio")
  expect_equal(r$palette, l$palette)
  expect_equal(r$sequential, l$sequential)
  expect_equal(r$highlight, "#0097C1")
  expect_gt(r$width, l$width)
  expect_equal(r$title$label_size, 9)
  expect_equal(r$title$caption_size, 7)
})

test_that("the report style works in the theme, the scales and the file", {
  df <- data.frame(x = c("a", "b", "c"), y = c(3, 5, 2))
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y, fill = x)) + ggplot2::geom_col() +
    scale_fill_ipea_highlight("b", style = "relatorio") + theme_ipea("relatorio")
  expect_equal(ggplot2::layer_data(p)$fill, c("#005B7F", "#0097C1", "#005B7F"))
  expect_equal(ipea_colors("relatorio", 2), c("#005B7F", "#0097C1"))
  arq <- withr::local_tempfile(fileext = ".svg")
  save_ipea(arq, p, style = "relatorio")
  txt <- paste(readLines(arq, n = 3, warn = FALSE), collapse = "")
  largura <- as.numeric(sub(".*<svg[^>]*width='([0-9.]+)pt'.*", "\\1", txt)) / 72 * 25.4
  expect_equal(largura, 144, tolerance = 0.01)
})
