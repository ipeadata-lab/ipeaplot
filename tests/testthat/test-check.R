df <- data.frame(uf = c("AC", "BA", "CE"), valor = c(12500, 33100, 21700))
serie <- data.frame(ano = rep(2015:2020, 2), g = rep(c("a", "b"), each = 6), v = c(1:6 / 10, 6:1 / 10))

situacao <- function(res, item) res$status[res$item == item]
barras_padrao <- function(estilo = "ipea") {
  ggplot2::ggplot(df, ggplot2::aes(uf, valor)) + ggplot2::geom_col() +
    scale_x_ipea_discrete() + scale_y_ipea_continuous(flush = TRUE) +
    ggplot2::labs(x = NULL, y = NULL) + theme_ipea(estilo)
}

test_that("check_ipea() returns a data frame with one row per check", {
  res <- check_ipea(barras_padrao())
  expect_s3_class(res, c("ipea_check", "data.frame"))
  expect_named(res, c("item", "status", "message"))
  expect_true(all(res$status %in% c("ok", "warning", "note")))
  expect_false(anyDuplicated(res$item) > 0)
  expect_true(all(res$message[res$status == "ok"] == ""))
  expect_true(all(nzchar(res$message[res$status != "ok"])))
  expect_error(check_ipea("grafico"), "must be a ggplot2 plot")
  expect_error(check_ipea(barras_padrao(), style = "revista"), "Unknown style")
  expect_error(check_ipea(barras_padrao(), lang = "fr"), "must be one of")
})

test_that("a plot built with the package has no warnings, in every style", {
  for (estilo in ipea_styles()) {
    res <- check_ipea(barras_padrao(estilo))
    expect_equal(sum(res$status == "warning"), 0, info = estilo)
    # estilos de mesma paleta sao lidos como o primeiro deles
    lido <- switch(estilo, td = "ipea", relatorio = "livro", estilo)
    expect_equal(attr(res, "style"), lido)
  }
  linhas <- ggplot2::ggplot(serie, ggplot2::aes(ano, v, colour = g)) + geom_line_ipea() + geom_point_ipea() +
    scale_x_ipea_continuous() + scale_y_ipea_continuous() + theme_ipea("nt")
  expect_equal(sum(check_ipea(linhas)$status == "warning"), 0)
})

test_that("the style can be given, and td is told apart from the generic style only then", {
  expect_equal(attr(check_ipea(barras_padrao("td"), style = "td"), "style"), "td")
  res <- check_ipea(barras_padrao("nt"), style = "td")
  expect_equal(situacao(res, "colours"), "warning")
})

test_that("a plot with the ggplot2 defaults is flagged", {
  res <- check_ipea(ggplot2::ggplot(df, ggplot2::aes(uf, valor)) + ggplot2::geom_col())
  for (item in c("text_size", "text_colour", "frame", "grid", "background", "colours",
                 "bar_flush", "bar_ticks", "number_format")) {
    expect_equal(situacao(res, item), "warning", info = item)
  }
  expect_match(res$message[res$item == "text_size"], "8.8 pt")
  expect_match(res$message[res$item == "number_format"], '"10000"', fixed = TRUE)
  expect_match(res$message[res$item == "bar_flush"], "scale_y_ipea_continuous(flush = TRUE)", fixed = TRUE)
})

test_that("items that do not apply are left out", {
  res <- check_ipea(barras_padrao())
  expect_false(any(c("line_width", "point_size", "label_size", "legend", "n_series", "bar_grid") %in% res$item))
  linhas <- ggplot2::ggplot(serie, ggplot2::aes(ano, v, colour = g)) + geom_line_ipea() + theme_ipea()
  res <- check_ipea(linhas)
  expect_false(any(c("bar_outline", "bar_flush", "bar_ticks") %in% res$item))
  expect_true(all(c("line_width", "legend", "n_series") %in% res$item))
})

test_that("bar checks: outline, colours, flush and ticks", {
  p <- ggplot2::ggplot(df, ggplot2::aes(uf, valor)) + ggplot2::geom_col(colour = "black", fill = "red") + theme_ipea()
  res <- check_ipea(p)
  expect_equal(situacao(res, "bar_outline"), "warning")
  expect_equal(situacao(res, "colours"), "warning")
  expect_match(res$message[res$item == "colours"], "#FF0000")
  expect_equal(situacao(res, "bar_flush"), "warning")
  expect_equal(situacao(res, "bar_ticks"), "warning")
  # valores negativos: a barra nao tem como encostar no eixo
  neg <- data.frame(uf = c("AC", "BA"), valor = c(-5, 8))
  res <- check_ipea(ggplot2::ggplot(neg, ggplot2::aes(uf, valor)) + ggplot2::geom_col() + theme_ipea())
  expect_false("bar_flush" %in% res$item)
})

test_that("horizontal bars are recognised with and without coord_flip()", {
  deitada <- ggplot2::ggplot(df, ggplot2::aes(valor, uf)) + ggplot2::geom_col() +
    scale_y_ipea_discrete() + scale_x_ipea_continuous(flush = TRUE)
  res <- check_ipea(deitada + theme_ipea())
  expect_equal(situacao(res, "bar_grid"), "note")
  expect_equal(situacao(res, "bar_flush"), "ok")
  expect_equal(situacao(res, "bar_ticks"), "ok")
  expect_equal(situacao(check_ipea(deitada + theme_ipea(grid = "vertical")), "bar_grid"), "ok")

  virada <- ggplot2::ggplot(df, ggplot2::aes(uf, valor)) + ggplot2::geom_col() + ggplot2::coord_flip() + theme_ipea()
  res <- check_ipea(virada)
  expect_true("bar_grid" %in% res$item)
  expect_match(res$message[res$item == "bar_flush"], "scale_y_ipea_continuous")
  # barras em pe nao recebem a nota da grade
  expect_false("bar_grid" %in% check_ipea(barras_padrao())$item)
})

test_that("line, marker and data label sizes are checked", {
  p <- ggplot2::ggplot(serie, ggplot2::aes(ano, v, colour = g)) + ggplot2::geom_line(linewidth = 1) +
    ggplot2::geom_point(size = 3, shape = 8) + ggplot2::geom_text(ggplot2::aes(label = v), size = 4) + theme_ipea()
  res <- check_ipea(p)
  expect_equal(situacao(res, "line_width"), "warning")
  expect_match(res$message[res$item == "line_width"], "2.13 pt")
  expect_equal(situacao(res, "point_size"), "warning")
  expect_match(res$message[res$item == "point_size"], "shapes outside")
  expect_equal(situacao(res, "label_size"), "warning")

  ok <- ggplot2::ggplot(serie, ggplot2::aes(ano, v, colour = g)) + ggplot2::geom_line() + ggplot2::geom_point() +
    geom_text_ipea(ggplot2::aes(label = v)) + theme_ipea()
  res <- check_ipea(ok)
  expect_equal(c(situacao(res, "line_width"), situacao(res, "point_size"), situacao(res, "label_size")),
               c("ok", "ok", "ok"))
})

test_that("the legend is checked for position and title", {
  base <- ggplot2::ggplot(serie, ggplot2::aes(ano, v, colour = g)) + geom_line_ipea()
  expect_equal(situacao(check_ipea(base + theme_ipea()), "legend"), "ok")
  res <- check_ipea(base + theme_ipea(legend_position = "right"))
  expect_equal(situacao(res, "legend"), "warning")
  res <- check_ipea(base + theme_ipea() + ggplot2::theme(legend.title = ggplot2::element_text()))
  expect_match(res$message[res$item == "legend"], "has a title")
  expect_false("legend" %in% check_ipea(base + theme_ipea(legend_position = "none"))$item)
})

test_that("too many series are flagged", {
  muitas <- data.frame(x = 1, y = 1:9, g = letters[1:9])
  p <- ggplot2::ggplot(muitas, ggplot2::aes(x, y, colour = g)) + ggplot2::geom_point() +
    ggplot2::scale_colour_manual(values = rep(ipea_colors("td"), 2)[1:9]) + theme_ipea()
  res <- check_ipea(p)
  expect_equal(situacao(res, "n_series"), "warning")
  expect_match(res$message[res$item == "n_series"], "9 series")
})

test_that("number format follows the language", {
  withr::local_options(ipeaplot.lang = NULL)
  cru <- ggplot2::ggplot(serie, ggplot2::aes(ano, v)) + geom_point_ipea() + theme_ipea()
  expect_equal(situacao(check_ipea(cru), "number_format"), "warning")
  expect_equal(situacao(check_ipea(cru, lang = "en"), "number_format"), "ok")
  pt <- cru + scale_y_ipea_continuous()
  expect_equal(situacao(check_ipea(pt), "number_format"), "ok")
  expect_equal(situacao(check_ipea(pt, lang = "en"), "number_format"), "warning")
  withr::local_options(ipeaplot.lang = "en")
  expect_equal(situacao(check_ipea(cru + scale_y_ipea_continuous()), "number_format"), "ok")
})

test_that("ipea_bad_numbers() separates the formats", {
  expect_equal(ipea_bad_numbers(c("0,5", "1.500", "20.000,5", "2015", "10%"), ","), character(0))
  expect_equal(ipea_bad_numbers(c("0.5", "10000", "1.5", "1,500.25"), ","), c("0.5", "10000", "1.5", "1,500.25"))
  expect_equal(ipea_bad_numbers(c("0.5", "1,500", "20,000.5", "2015"), "."), character(0))
  expect_equal(ipea_bad_numbers(c("0,5", "1.500,2"), "."), c("0,5", "1.500,2"))
  expect_equal(ipea_bad_numbers(NULL, ","), character(0))
})

test_that("continuous legends are checked for the number format", {
  p <- ggplot2::ggplot(serie, ggplot2::aes(ano, g, fill = v)) + ggplot2::geom_tile() + theme_ipea()
  res <- check_ipea(p)
  expect_equal(situacao(res, "number_format"), "warning")
  expect_match(res$message[res$item == "number_format"], "scale_fill_ipea_c()", fixed = TRUE)
  expect_equal(situacao(check_ipea(p + scale_fill_ipea_c()), "number_format"), "ok")
})

test_that("titles inside the image and other fonts are notes, not warnings", {
  res <- check_ipea(barras_padrao() + ggplot2::labs(title = "T", caption = "Fonte: IBGE."))
  expect_equal(situacao(res, "labels_in_image"), "note")
  expect_match(res$message[res$item == "labels_in_image"], "title, caption")
  expect_equal(situacao(check_ipea(barras_padrao()), "labels_in_image"), "ok")

  res <- check_ipea(barras_padrao() + theme_ipea(family = "Frutiger LT Pro"))
  expect_equal(situacao(res, "font"), "ok")
  res <- check_ipea(barras_padrao() + theme_ipea(family = "Arial"))
  expect_equal(situacao(res, "font"), "note")
  expect_match(res$message[res$item == "font"], "Arial")
})

test_that("check_ipea() does not change the plot and prints a summary", {
  p <- barras_padrao()
  antes <- ggplot2::ggplot_build(p)$data
  res <- check_ipea(p)
  expect_equal(ggplot2::ggplot_build(p)$data, antes)
  saida <- capture.output(r <- withVisible(print(res)))
  expect_false(r$visible)
  expect_match(saida[1], "<ipea_check> style \"ipea\"")
  expect_match(saida[1], "0 warning\\(s\\)")
  ruim <- capture.output(print(check_ipea(ggplot2::ggplot(df, ggplot2::aes(uf, valor)) + ggplot2::geom_col())))
  expect_true(any(grepl("^Warnings", ruim)))
  expect_true(any(grepl("^  bar_flush: ", ruim)))
})

test_that("check_ipea() works with facets and with the last plot", {
  p <- ggplot2::ggplot(serie, ggplot2::aes(ano, v)) + geom_line_ipea() + ggplot2::facet_wrap(~g) +
    scale_y_ipea_continuous() + theme_ipea()
  expect_s3_class(check_ipea(p), "ipea_check")
  ggplot2::set_last_plot(barras_padrao())
  expect_s3_class(check_ipea(), "ipea_check")
})

test_that("the highlight scale is not counted as many series", {
  muitas <- data.frame(uf = sprintf("UF%02d", 1:28), valor = 28:1)
  p <- ggplot2::ggplot(muitas, ggplot2::aes(uf, valor, fill = uf)) + ggplot2::geom_col() +
    scale_fill_ipea_highlight("UF04") + scale_x_ipea_discrete(angle = 90) +
    scale_y_ipea_continuous(flush = TRUE) + theme_ipea()
  res <- check_ipea(p)
  expect_false("n_series" %in% res$item)
  expect_equal(situacao(res, "colours"), "ok")
})

test_that("the cross marker used in the publications is accepted", {
  p <- ggplot2::ggplot(serie, ggplot2::aes(ano, v, colour = g)) + geom_point_ipea(shape = 3) + theme_ipea()
  expect_equal(situacao(check_ipea(p), "point_size"), "ok")
  p8 <- ggplot2::ggplot(serie, ggplot2::aes(ano, v, colour = g)) + geom_point_ipea(shape = 8) + theme_ipea()
  expect_equal(situacao(check_ipea(p8), "point_size"), "warning")
})

test_that("hollow bars are a note; an outline on filled bars is a warning", {
  d <- data.frame(ano = rep(2020:2022, 2), g = rep(c("a", "b"), each = 3), v = c(1, 2, 3, -1, -2, -1))
  vazada <- ggplot2::ggplot(d, ggplot2::aes(factor(ano), v, fill = g)) +
    ggplot2::geom_col(position = "dodge", colour = ipea_colors("ipea")[1]) +
    ggplot2::scale_fill_manual(values = c(a = ipea_colors("ipea")[1], b = "white")) + theme_ipea()
  res <- check_ipea(vazada)
  # a serie cheia tem contorno da propria cor, que nao aparece: nota
  expect_equal(res$status[res$item == "bar_outline"], "note")
  expect_equal(res$status[res$item == "colours"], "ok")
  # contorno de outra cor na serie cheia: aviso
  res <- check_ipea(vazada + ggplot2::geom_col(position = "dodge", colour = "black"))
  expect_equal(res$status[res$item == "bar_outline"], "warning")
  so_vazada <- ggplot2::ggplot(d[d$g == "b", ], ggplot2::aes(factor(ano), v)) +
    ggplot2::geom_col(fill = "white", colour = ipea_colors("ipea")[1]) + theme_ipea()
  res <- check_ipea(so_vazada)
  expect_equal(res$status[res$item == "bar_outline"], "note")
  expect_match(res$message[res$item == "bar_outline"], "hollow")
  expect_equal(res$status[res$item == "colours"], "ok")
  # branco sem contorno continua fora da paleta
  branca <- ggplot2::ggplot(d[d$g == "b", ], ggplot2::aes(factor(ano), v)) + ggplot2::geom_col(fill = "white") + theme_ipea()
  expect_equal(check_ipea(branca)$status[check_ipea(branca)$item == "colours"], "warning")
})

test_that("a short colour bar is reported; the bar of the package is not", {
  base <- ggplot2::ggplot(ggplot2::mpg, ggplot2::aes(displ, hwy, colour = cty)) + geom_point_ipea()
  curta <- check_ipea(base + theme_ipea())
  expect_equal(curta$status[curta$item == "colourbar"], "warning")
  expect_match(curta$message[curta$item == "colourbar"], "scale_colour_ipea_c")
  boa <- check_ipea(base + scale_colour_ipea_c() + theme_ipea())
  expect_equal(boa$status[boa$item == "colourbar"], "ok")
  ao_lado <- check_ipea(base + scale_colour_ipea_c() + theme_ipea(legend_position = "right"))
  expect_equal(ao_lado$status[ao_lado$item == "colourbar"], "ok")
  # uma barra de outra escala, alongada pelo usuario, tambem passa
  alongada <- check_ipea(base + theme_ipea() + ggplot2::theme(legend.key.width = grid::unit(8, "mm")))
  expect_equal(alongada$status[alongada$item == "colourbar"], "ok")
  # sem barra de cores, o item nao aparece
  discreta <- ggplot2::ggplot(ggplot2::mpg, ggplot2::aes(displ, hwy, colour = drv)) + geom_point_ipea() + theme_ipea()
  expect_false("colourbar" %in% check_ipea(discreta)$item)
  sem_legenda <- check_ipea(base + theme_ipea(legend_position = "none"))
  expect_false("colourbar" %in% sem_legenda$item)
})

test_that("check_ipea() opens no window or file and gives back the current device", {
  base <- ggplot2::ggplot(ggplot2::mpg, ggplot2::aes(displ, hwy, colour = cty)) + geom_point_ipea()
  antes <- grDevices::dev.list()
  check_ipea(base + theme_ipea())
  expect_identical(grDevices::dev.list(), antes)
  # com um dispositivo em uso, ele continua sendo o atual
  arq <- tempfile(fileext = ".pdf"); grDevices::pdf(arq)
  meu <- grDevices::dev.cur()
  check_ipea(base + scale_colour_ipea_c() + theme_ipea())
  expect_identical(grDevices::dev.cur(), meu)
  grDevices::dev.off(); unlink(arq)
  # sem dispositivo aberto, nao cria Rplots.pdf na pasta de trabalho
  pasta <- tempfile(); dir.create(pasta)
  withr::with_dir(pasta, {
    while (!is.null(grDevices::dev.list())) grDevices::dev.off()
    check_ipea(base + theme_ipea())
    expect_false(file.exists("Rplots.pdf"))
  })
})
