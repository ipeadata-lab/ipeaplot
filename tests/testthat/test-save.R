grafico <- function() {
  df <- data.frame(x = c("A", "B", "C"), y = c(3, 10, 5))
  ggplot2::ggplot(df, ggplot2::aes(x, y)) + ggplot2::geom_col() +
    ggplot2::labs(x = "Categoria", y = "Valor") + theme_ipea(family = "sans")
}

# largura e altura de um SVG, em mm (o svglite escreve em pontos)
tamanho_svg <- function(arq) {
  txt <- paste(readLines(arq, warn = FALSE), collapse = " ")
  w <- as.numeric(sub(".*<svg[^>]*width='([0-9.]+)pt'.*", "\\1", txt))
  h <- as.numeric(sub(".*<svg[^>]*height='([0-9.]+)pt'.*", "\\1", txt))
  c(w, h) * 25.4 / 72
}

test_that("save_ipea() writes an SVG with the size of the style by default", {
  pasta <- withr::local_tempdir()
  arq <- save_ipea(file.path(pasta, "g1"), grafico())
  expect_equal(basename(arq), "g1.svg")
  expect_true(file.exists(arq))
  expect_equal(tamanho_svg(arq), c(164, 70), tolerance = 0.01)

  livro <- save_ipea(file.path(pasta, "g2"), grafico(), style = "livro")
  expect_equal(tamanho_svg(livro), c(124, 60), tolerance = 0.01)

  proprio <- save_ipea(file.path(pasta, "g3"), grafico(), width = 100, height = 50)
  expect_equal(tamanho_svg(proprio), c(100, 50), tolerance = 0.01)
})

test_that("the SVG keeps the text editable", {
  pasta <- withr::local_tempdir()
  arq <- save_ipea(file.path(pasta, "g"), grafico())
  txt <- paste(readLines(arq, warn = FALSE), collapse = " ")
  expect_match(txt, "<text[^>]*>Categoria</text>")
  expect_false(grepl("textLength", txt))
})

test_that("the format comes from the argument or from the file extension", {
  pasta <- withr::local_tempdir()
  expect_equal(basename(save_ipea(file.path(pasta, "a.png"), grafico())), "a.png")
  expect_equal(basename(save_ipea(file.path(pasta, "b.jpeg"), grafico())), "b.jpg")
  expect_equal(basename(save_ipea(file.path(pasta, "c"), grafico(), format = "tiff")), "c.tiff")
  # o argumento prevalece sobre a extensao
  expect_equal(basename(save_ipea(file.path(pasta, "d.png"), grafico(), format = "svg")), "d.svg")
  # um nome com ponto que nao e extensao conhecida e mantido
  expect_equal(basename(save_ipea(file.path(pasta, "grafico_1.2"), grafico())), "grafico_1.2.svg")
})

test_that("several formats write one file each", {
  pasta <- withr::local_tempdir()
  arqs <- save_ipea(file.path(pasta, "g"), grafico(), format = c("svg", "png"))
  expect_equal(basename(arqs), c("g.svg", "g.png"))
  expect_true(all(file.exists(arqs)))
  expect_true(all(file.size(arqs) > 0))
})

test_that("raster files have the size and resolution requested", {
  skip_if_not_installed("png")
  pasta <- withr::local_tempdir()
  arq <- save_ipea(file.path(pasta, "g.png"), grafico(), width = 100, height = 50, dpi = 100)
  dims <- dim(png::readPNG(arq))
  expect_equal(dims[2], round(100 / 25.4 * 100), tolerance = 1)   # largura em pixels
  expect_equal(dims[1], round(50 / 25.4 * 100), tolerance = 1)
})

le_cabecalho <- function(arq) rawToChar(readBin(arq, "raw", 4))

test_that("PDF is written with Cairo or, on macOS without it, with Quartz", {
  skip_if_not(ipea_cairo_works() || (ipea_is_macos() && isTRUE(capabilities("aqua"))))
  pasta <- withr::local_tempdir()
  arq <- save_ipea(file.path(pasta, "g.pdf"), grafico())
  expect_true(file.exists(arq))
  expect_equal(le_cabecalho(arq), "%PDF")
})

test_that("EPS is written with Cairo or, without it, with the PostScript device", {
  pasta <- withr::local_tempdir()
  arq <- save_ipea(file.path(pasta, "g.eps"), grafico())
  expect_true(file.exists(arq))
  expect_equal(le_cabecalho(arq), "%!PS")
})

test_that("without Cairo, EPS falls back to PostScript and explains its limit", {
  local_mocked_bindings(ipea_cairo_works = function() FALSE)
  pasta <- withr::local_tempdir()
  arq <- save_ipea(file.path(pasta, "g.eps"), grafico())
  expect_equal(le_cabecalho(arq), "%!PS")
  antes <- grDevices::dev.list()
  outra_fonte <- grafico() + ggplot2::theme(text = ggplot2::element_text(family = "Fonte Que Nao Existe"),
                                            axis.text = ggplot2::element_text(family = "Fonte Que Nao Existe"))
  expect_no_warning(expect_error(save_ipea(file.path(pasta, "h.eps"), outra_fonte), "XQuartz"))
  expect_false(file.exists(file.path(pasta, "h.eps")))
  expect_identical(grDevices::dev.list(), antes)
})

test_that("without Cairo, the EPS declares only the fonts of the plot", {
  local_mocked_bindings(ipea_cairo_works = function() FALSE)
  pasta <- withr::local_tempdir()
  arq <- save_ipea(file.path(pasta, "g.eps"), grafico() + theme_ipea(family = "Helvetica"))
  cabecalho <- readLines(arq, n = 40, warn = FALSE)
  recursos <- grep("^%%(DocumentNeededResources|\\+) font", cabecalho, value = TRUE)
  expect_true(any(grepl("Helvetica", recursos)))
  expect_false(any(grepl("Times|Courier", recursos)))
})

test_that("ipea_plot_families() lists the families of the theme and of the layers", {
  p <- grafico() + theme_ipea(family = "Helvetica")
  expect_equal(ipea_plot_families(p), "Helvetica")
  p2 <- p + ggplot2::geom_text(ggplot2::aes(label = y), family = "Times")
  expect_equal(ipea_plot_families(p2), c("Helvetica", "Times"))
  expect_true("sans" %in% ipea_plot_families(grafico()))
})

test_that("without Cairo, PDF needs Quartz and says so elsewhere", {
  local_mocked_bindings(ipea_cairo_works = function() FALSE, ipea_is_macos = function() FALSE)
  pasta <- withr::local_tempdir()
  antes <- grDevices::dev.list()
  expect_error(save_ipea(file.path(pasta, "g.pdf"), grafico()), "PDF files cannot be written")
  expect_identical(grDevices::dev.list(), antes)
  # os demais formatos nao dependem do Cairo
  expect_true(file.exists(save_ipea(file.path(pasta, "g.svg"), grafico())))
  expect_true(file.exists(save_ipea(file.path(pasta, "g.png"), grafico())))
})

test_that("ipea_cairo_works() answers TRUE or FALSE and leaves no device open", {
  antes <- grDevices::dev.list()
  r <- ipea_cairo_works()
  expect_true(isTRUE(r) || isFALSE(r))
  expect_identical(grDevices::dev.list(), antes)
})

test_that("save_ipea() creates the folder and respects overwrite = FALSE", {
  pasta <- withr::local_tempdir()
  arq <- save_ipea(file.path(pasta, "nova", "pasta", "g"), grafico())
  expect_true(file.exists(arq))
  expect_error(save_ipea(file.path(pasta, "nova", "pasta", "g"), grafico(), overwrite = FALSE),
               "already exists")
  expect_no_error(save_ipea(file.path(pasta, "nova", "pasta", "g"), grafico()))
})

test_that("save_ipea() leaves no graphics device open", {
  pasta <- withr::local_tempdir()
  antes <- grDevices::dev.list()
  save_ipea(file.path(pasta, "g"), grafico(), format = c("svg", "png"))
  expect_identical(grDevices::dev.list(), antes)
  # mesmo quando o desenho falha
  ruim <- ggplot2::ggplot(data.frame(x = 1), ggplot2::aes(x, coluna_que_nao_existe)) + ggplot2::geom_point()
  expect_error(save_ipea(file.path(pasta, "ruim"), ruim))
  expect_identical(grDevices::dev.list(), antes)
})

test_that("save_ipea() validates its arguments", {
  pasta <- withr::local_tempdir()
  expect_error(save_ipea(file.path(pasta, "g"), "nao e grafico"), "ggplot object")
  expect_error(save_ipea("", grafico()), "non-empty string")
  expect_error(save_ipea(file.path(pasta, "g"), grafico(), format = "bmp"), "Unknown format")
  expect_error(save_ipea(file.path(pasta, "g"), grafico(), width = -1), "positive")
  expect_error(save_ipea(file.path(pasta, "g"), grafico(), style = "revista"), "Unknown style")
  expect_error(save_ipea(file.path(pasta, "g"), grafico(), overwrite = NA), "TRUE or FALSE")
})

test_that("default heights are part of the styles", {
  expect_equal(ipea_style("ipea")$height, 70)
  expect_equal(ipea_style("td")$height, 70)
  expect_equal(ipea_style("nt")$height, 65)
  expect_equal(ipea_style("livro")$height, 60)
})
