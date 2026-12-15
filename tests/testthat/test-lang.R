test_that("the default language is Portuguese", {
  withr::local_options(ipeaplot.lang = NULL)
  expect_equal(ipea_lang(), "pt")
  expect_equal(label_ipea(accuracy = 0.1)(c(1500.5, 20000)), c("1.500,5", "20.000,0"))
})

test_that("ipea_lang() sets the language and returns the previous one", {
  withr::local_options(ipeaplot.lang = NULL)
  r <- withVisible(ipea_lang("en"))
  expect_false(r$visible)
  expect_equal(r$value, "pt")
  expect_equal(ipea_lang(), "en")
  expect_equal(getOption("ipeaplot.lang"), "en")
  expect_equal(ipea_lang(r$value), "en")
  expect_equal(ipea_lang(), "pt")
})

test_that("invalid languages are refused", {
  withr::local_options(ipeaplot.lang = NULL)
  expect_error(ipea_lang("fr"), 'must be one of "pt", "en", "es"')
  expect_error(ipea_lang(c("pt", "en")), "must be one of")
  expect_error(label_ipea(lang = "fr"), "must be one of")
  expect_error(labs_ipea(source = "IBGE", lang = "fr"), "must be one of")
  expect_equal(ipea_lang(), "pt")
  withr::local_options(ipeaplot.lang = "de")
  expect_error(label_ipea(), "must be one of")
})

test_that("the language decides the number format", {
  withr::local_options(ipeaplot.lang = NULL)
  expect_equal(label_ipea(accuracy = 0.1, lang = "en")(c(1500.5, 20000)), c("1,500.5", "20,000.0"))
  expect_equal(label_ipea(accuracy = 0.1, lang = "es")(c(1500.5, 20000)), c("1.500,5", "20.000,0"))
  withr::local_options(ipeaplot.lang = "en")
  expect_equal(label_ipea(accuracy = 0.1)(c(1500.5, 20000)), c("1,500.5", "20,000.0"))
  expect_equal(label_ipea()(2015:2017), c("2015", "2016", "2017"))
})

test_that("decimal.mark wins over the language", {
  withr::local_options(ipeaplot.lang = "en")
  expect_equal(label_ipea(decimal.mark = ",", accuracy = 0.1)(1500.5), "1.500,5")
  expect_equal(label_ipea(decimal.mark = ".", accuracy = 0.1, lang = "pt")(1500.5), "1,500.5")
  expect_equal(label_ipea(accuracy = 0.1, lang = "pt")(1500.5), "1.500,5")
})

test_that("axis and colour scales follow the language", {
  withr::local_options(ipeaplot.lang = NULL)
  df <- data.frame(x = c(0.5, 1.5), y = c(1500, 20000))
  eixo <- function(...) {
    p <- ggplot2::ggplot(df, ggplot2::aes(x, y)) + ggplot2::geom_point() +
      scale_y_ipea_continuous(breaks = c(1500, 20000), ...)
    ggplot2::get_guide_data(p, "y")$.label
  }
  expect_equal(eixo(), c("1.500", "20.000"))
  expect_equal(eixo(lang = "en"), c("1,500", "20,000"))
  expect_equal(eixo(lang = "en", decimal.mark = ","), c("1.500", "20.000"))
  expect_equal(scale_x_ipea_continuous(lang = "en")$labels(c(0.5, 1.5)), c("0.5", "1.5"))
  expect_equal(scale_fill_ipea_c(lang = "en")$labels(c(0.5, 1.5)), c("0.5", "1.5"))
  expect_equal(scale_colour_ipea_c()$labels(c(0.5, 1.5)), c("0,5", "1,5"))
  withr::local_options(ipeaplot.lang = "en")
  expect_equal(eixo(), c("1,500", "20,000"))
  expect_equal(scale_colour_ipea_c()$labels(c(0.5, 1.5)), c("0.5", "1.5"))
})

test_that("data labels follow the language", {
  withr::local_options(ipeaplot.lang = NULL)
  df <- data.frame(x = c("a", "b"), y = c(1500.5, 20000))
  rotulos <- function(...) {
    p <- ggplot2::ggplot(df, ggplot2::aes(x, y)) + geom_text_ipea(ggplot2::aes(label = y), accuracy = 0.1, ...)
    ggplot2::layer_data(p, 1)$label
  }
  expect_equal(rotulos(), c("1.500,5", "20.000,0"))
  expect_equal(rotulos(lang = "en"), c("1,500.5", "20,000.0"))
  expect_equal(rotulos(lang = "en", decimal.mark = ","), c("1.500,5", "20.000,0"))
  withr::local_options(ipeaplot.lang = "en")
  expect_equal(rotulos(), c("1,500.5", "20,000.0"))
})

test_that("a layer keeps the language in use when it was created", {
  withr::local_options(ipeaplot.lang = "en")
  df <- data.frame(x = "a", y = 1500.5)
  camada <- geom_text_ipea(ggplot2::aes(label = y), accuracy = 0.1)
  options(ipeaplot.lang = "pt")
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y)) + camada
  expect_equal(ggplot2::layer_data(p, 1)$label, "1,500.5")
})

test_that("the footer is written in the language", {
  withr::local_options(ipeaplot.lang = NULL)
  linhas <- function(...) strsplit(ipea_caption(...), "\n")[[1]]
  expect_equal(
    linhas(source = "IBGE (2024)", elaboration = TRUE, notes = "Preliminary data", obs = "2022 prices", lang = "en"),
    c("Source: IBGE (2024).", "Authors' elaboration.", "Note: Preliminary data.", "Obs.: 2022 prices.")
  )
  expect_equal(
    linhas(source = "IBGE (2024)", elaboration = TRUE, notes = c("Uno", "Dos"), lang = "es"),
    c("Fuente: IBGE (2024).", "Elaboración de los autores.", "Notas: 1. Uno.", "2. Dos.")
  )
  expect_equal(linhas(notes = c("One", "Two"), lang = "en"), c("Notes: 1. One.", "2. Two."))
  expect_equal(linhas(elaboration = "Diest/Ipea", lang = "en"), "Elaboration: Diest/Ipea.")
  expect_equal(linhas(elaboration = "Diest/Ipea", lang = "es"), "Elaboración: Diest/Ipea.")
})

test_that("a prefix already written is not repeated, whatever the language", {
  withr::local_options(ipeaplot.lang = NULL)
  expect_equal(ipea_caption(source = "Source: IBGE"), "Source: IBGE.")
  expect_equal(ipea_caption(source = "Fonte: IBGE", lang = "en"), "Fonte: IBGE.")
  expect_equal(ipea_caption(source = "Fuentes: IBGE y Cepal", lang = "es"), "Fuentes: IBGE y Cepal.")
  expect_equal(ipea_caption(elaboration = "Author's elaboration", lang = "en"), "Author's elaboration.")
  expect_equal(ipea_caption(elaboration = "Elaboración propia", lang = "es"), "Elaboración propia.")
})

test_that("labs_ipea() follows the language of the session and of the call", {
  withr::local_options(ipeaplot.lang = "en")
  expect_equal(labs_ipea(source = "IBGE", elaboration = TRUE)[[1]]$caption,
               "Source: IBGE.\nAuthors' elaboration.")
  expect_equal(labs_ipea(source = "IBGE", lang = "pt")[[1]]$caption, "Fonte: IBGE.")
})

test_that("the numbering word follows the language unless type is given", {
  skip_if_not_installed("marquee")
  withr::local_options(ipeaplot.lang = NULL)
  texto <- function(...) labs_ipea(...)[[1]]$title
  expect_equal(texto(number = 1), "{.ipea_label GRÁFICO 1}")
  expect_equal(texto(number = 1, lang = "en"), "{.ipea_label FIGURE 1}")
  expect_equal(texto(number = 1, lang = "es"), "{.ipea_label GRÁFICO 1}")
  expect_equal(texto(number = 2, type = "Chart", lang = "en"), "{.ipea_label CHART 2}")
  expect_equal(texto(number = 2, type = "Tabela", lang = "en"), "{.ipea_label TABELA 2}")
})

test_that("every language has the same set of words", {
  nomes <- lapply(.ipea_langs, names)
  expect_true(all(vapply(nomes, identical, logical(1), nomes[[1]])))
  expect_true(all(vapply(.ipea_langs, function(p) p$decimal.mark %in% c(",", "."), logical(1))))
})
