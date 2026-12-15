test_that("the footer follows the order of the publications", {
  rodape <- ipea_caption(source = "IBGE (2024)", elaboration = TRUE,
                         notes = "Dados preliminares", obs = "Valores em reais de 2022")
  expect_equal(strsplit(rodape, "\n")[[1]],
               c("Fonte: IBGE (2024).", "Elaboração dos autores.",
                 "Nota: Dados preliminares.", "Obs.: Valores em reais de 2022."))
})

test_that("prefixes and final periods are added only when missing", {
  expect_equal(ipea_caption(source = "Fonte: IBGE."), "Fonte: IBGE.")
  expect_equal(ipea_caption(source = "Fontes: IBGE e Ipea"), "Fontes: IBGE e Ipea.")
  expect_equal(ipea_caption(elaboration = "Elaboração do autor."), "Elaboração do autor.")
  expect_equal(ipea_caption(elaboration = "Diest/Ipea"), "Elaboração: Diest/Ipea.")
  expect_null(ipea_caption())
  expect_null(ipea_caption(elaboration = FALSE))
})

test_that("several notes are numbered", {
  rodape <- ipea_caption(notes = c("Primeira", "Segunda."))
  expect_equal(strsplit(rodape, "\n")[[1]], c("Notas: 1. Primeira.", "2. Segunda."))
})

test_that("labs_ipea() with only a footer needs no extra package", {
  partes <- labs_ipea(source = "IBGE", elaboration = TRUE, x = NULL)
  expect_length(partes, 2)
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(hp, mpg)) + ggplot2::geom_point() + theme_ipea() + partes
  expect_equal(p$labels$caption, "Fonte: IBGE.\nElaboração dos autores.")
  expect_null(p$labels$title)
  expect_equal(ggplot2::calc_element("plot.caption", p$theme)$size, 7)
})

test_that("labs_ipea() builds the title block with numbering, title and unit", {
  skip_if_not_installed("marquee")
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(hp, mpg)) + ggplot2::geom_point() + theme_ipea() +
    labs_ipea(number = 2, title = "Consumo e potência", unit = "Em milhas por galão")
  linhas <- strsplit(p$labels$title, "  \n", fixed = TRUE)[[1]]
  expect_equal(linhas, c("{.ipea_label GRÁFICO 2}", "Consumo e potência",
                         "{.ipea_unit (Em milhas por galão)}"))
  expect_true(inherits(p$theme$plot.title, "marquee::element_marquee") ||
                inherits(p$theme$plot.title, "element_marquee"))
  expect_no_error(ggplot2::ggplotGrob(p))
})

test_that("unit keeps existing parentheses and type changes the numbering", {
  skip_if_not_installed("marquee")
  texto <- function(...) labs_ipea(...)[[1]]$title
  expect_match(texto(unit = "(Em %)"), "{.ipea_unit (Em %)}", fixed = TRUE)
  expect_match(texto(number = "A.1", type = "Figura"), "{.ipea_label FIGURA A.1}", fixed = TRUE)
  expect_equal(texto(title = "Só o título"), "Só o título")
})

test_that("title sizes follow the style", {
  skip_if_not_installed("marquee")
  tamanho <- function(estilo) {
    el <- labs_ipea(title = "T", style = estilo)[[2]]$plot.title
    as.numeric(unclass(el$style)[[1]]$base$size)
  }
  expect_equal(tamanho("ipea"), 9)
  expect_equal(tamanho("td"), 12)
  expect_equal(tamanho("nt"), 11)
})

test_that("labs_ipea() passes other labels on and validates its input", {
  partes <- labs_ipea(source = "IBGE", x = "Eixo x", y = NULL)
  expect_equal(partes[[1]]$x, "Eixo x")
  expect_error(labs_ipea(title = c("a", "b")), "single string")
  expect_error(labs_ipea(number = NA), "single string")
  expect_error(labs_ipea(title = "T", style = "revista"), "Unknown style")
})
