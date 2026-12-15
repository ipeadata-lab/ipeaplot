# Monta o grafico sem abrir um arquivo Rplots.pdf
monta <- function(p) {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  ggplot2::ggplotGrob(p)
}

rotulos <- function(p, eixo = "y") {
  b <- ggplot2::ggplot_build(p)
  labs <- b$layout$panel_params[[1]][[eixo]]$get_labels()
  labs[!is.na(labs)]
}

test_that("continuous axes use the Ipea number format", {
  df <- data.frame(x = 2015:2017, y = c(10000, 20000, 30000))
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y)) + ggplot2::geom_point() +
    scale_y_ipea_continuous() + scale_x_ipea_continuous(breaks = 2015:2017)
  expect_true("20.000" %in% rotulos(p, "y"))
  expect_equal(rotulos(p, "x"), c("2015", "2016", "2017"))

  p_en <- ggplot2::ggplot(df, ggplot2::aes(x, y)) + ggplot2::geom_point() +
    scale_y_ipea_continuous(decimal.mark = ".")
  expect_true("20,000" %in% rotulos(p_en, "y"))
})

test_that("labels given by the user are kept", {
  df <- data.frame(x = 1:3, y = c(.25, .5, .75))
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y)) + ggplot2::geom_point() +
    scale_y_ipea_continuous(labels = scales::label_percent())
  expect_true(all(grepl("%", rotulos(p, "y"))))
})

test_that("flush removes the expansion at the base of the axis", {
  expect_equal(as.numeric(scale_y_ipea_continuous(flush = TRUE)$expand), c(0, 0, 0.10, 0))
  expect_equal(as.numeric(scale_x_ipea_continuous(flush = TRUE)$expand), c(0, 0, 0.10, 0))
  expect_s3_class(scale_y_ipea_continuous()$expand, "waiver")
  # expand informado pelo usuario prevalece
  e <- ggplot2::expansion(mult = c(0, 0.2))
  expect_equal(as.numeric(scale_y_ipea_continuous(flush = TRUE, expand = e)$expand), as.numeric(e))
  expect_error(scale_y_ipea_continuous(flush = NA), "TRUE or FALSE")
})

test_that("with flush and an upper limit, the axis ends at the limit", {
  expect_equal(as.numeric(scale_y_ipea_continuous(flush = TRUE, limits = c(0, 20))$expand), c(0, 0, 0, 0))
  expect_equal(as.numeric(scale_x_ipea_continuous(flush = TRUE, limits = c(0, 35))$expand), c(0, 0, 0, 0))
  # sem limite superior, a folga de 10% continua
  expect_equal(as.numeric(scale_y_ipea_continuous(flush = TRUE, limits = c(0, NA))$expand), c(0, 0, 0.10, 0))
  # sem flush, o limite nao muda a expansao padrao
  expect_s3_class(scale_y_ipea_continuous(limits = c(0, 20))$expand, "waiver")
  # expand informado continua prevalecendo
  e <- ggplot2::expansion(mult = c(0, 0.3))
  expect_equal(as.numeric(scale_y_ipea_continuous(flush = TRUE, limits = c(0, 20), expand = e)$expand), as.numeric(e))
  df <- data.frame(x = c("a", "b"), y = c(5, 18))
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y)) + ggplot2::geom_col() +
    scale_y_ipea_continuous(flush = TRUE, limits = c(0, 20))
  expect_equal(ggplot2::ggplot_build(p)$layout$panel_params[[1]]$y.range, c(0, 20))
})

test_that("bars sit on the axis with flush = TRUE", {
  df <- data.frame(x = c("a", "b"), y = c(5, 10))
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y)) + ggplot2::geom_col() + scale_y_ipea_continuous(flush = TRUE)
  faixa <- ggplot2::ggplot_build(p)$layout$panel_params[[1]]$y.range
  expect_equal(faixa[1], 0)
  expect_equal(faixa[2], 11)
})

test_that("other ggplot2 arguments are passed on, including a secondary axis", {
  sc <- scale_y_ipea_continuous(name = "Valor", limits = c(0, 10),
                                sec.axis = ggplot2::sec_axis(~ . / 10, name = "Taxa"))
  expect_equal(sc$name, "Valor")
  expect_equal(sc$limits, c(0, 10))
  expect_s3_class(sc$secondary.axis, "AxisSecondary")
})

test_that("ticks between categories fall at the boundaries", {
  expect_equal(ipea_between_breaks(c(0.4, 3.6)), c(0.5, 1.5, 2.5, 3.5))
  expect_equal(ipea_between_breaks(c(0.4, 1.6)), c(0.5, 1.5))
  expect_equal(ipea_between_breaks(numeric(0)), numeric(0))
})

test_that("discrete scales build with ticks between or centred on the categories", {
  df <- data.frame(x = c("a", "b", "c"), y = c(3, 10, 5))
  entre <- ggplot2::ggplot(df, ggplot2::aes(x, y)) + ggplot2::geom_col() + scale_x_ipea_discrete() + theme_ipea()
  expect_no_error(monta(entre))
  sc <- entre$scales$get_scales("x")
  expect_true(is.function(sc$minor_breaks))
  expect_true(isTRUE(sc$guide$params$minor.ticks))

  centro <- ggplot2::ggplot(df, ggplot2::aes(x, y)) + ggplot2::geom_point() +
    scale_x_ipea_discrete(ticks = "center") + theme_ipea()
  expect_no_error(monta(centro))
  expect_false(isTRUE(centro$scales$get_scales("x")$guide$params$minor.ticks))

  horizontal <- ggplot2::ggplot(df, ggplot2::aes(y, x)) + ggplot2::geom_col() +
    scale_y_ipea_discrete(angle = 0) + theme_ipea(grid = "vertical")
  expect_no_error(monta(horizontal))
  expect_error(scale_x_ipea_discrete(ticks = "fora"))
})

test_that("discrete scales pass labels and limits on to ggplot2", {
  sc <- scale_x_ipea_discrete(labels = c(a = "Alfa"), limits = c("a", "b"))
  expect_equal(sc$limits, c("a", "b"))
})

test_that("draw_key_ipea_line() asks for a 4 mm wide key", {
  dados <- data.frame(colour = "black", linewidth = 0.5, linetype = 1, alpha = NA)
  g <- draw_key_ipea_line(dados, list(), c(2, 2))
  expect_equal(attr(g, "width"), 0.4)
  expect_equal(attr(g, "height"), 0.2)
})

test_that("continuous colour scales format the legend in the Ipea standard", {
  sc <- scale_fill_ipea_c("td")
  expect_equal(sc$labels(c(0.5, 1.5)), c("0,5", "1,5"))
  expect_equal(scale_colour_ipea_c(decimal.mark = ".")$labels(c(0.5, 1.5)), c("0.5", "1.5"))
})
