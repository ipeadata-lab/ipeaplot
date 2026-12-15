base_plot <- function() {
  ggplot2::ggplot(mtcars, ggplot2::aes(hp, mpg)) + ggplot2::geom_point()
}
el <- function(th, nome) ggplot2::calc_element(nome, th)
mm <- function(u) as.numeric(grid::convertUnit(u, "mm"))

test_that("theme_ipea() is a complete theme", {
  th <- theme_ipea()
  expect_true(ggplot2::is_theme(th))
  expect_true(isTRUE(attr(th, "complete")))
})

test_that("text sizes follow the Editorial Manual", {
  th <- theme_ipea()
  expect_equal(el(th, "axis.text.x")$size, 7)
  expect_equal(el(th, "axis.text.y")$size, 7)
  expect_equal(el(th, "axis.title.x")$size, 7)
  expect_equal(el(th, "legend.text")$size, 7)
  expect_equal(el(th, "axis.text.x")$colour, "#231F20")
})

test_that("ticks are 2 mm long, 1 mm from the data, and axis titles 4 mm away", {
  th <- theme_ipea()
  expect_equal(mm(el(th, "axis.ticks.length")), 2)
  expect_equal(mm(el(th, "axis.text.x")$margin[1]), 1)    # topo
  expect_equal(mm(el(th, "axis.text.y")$margin[2]), 1)    # direita
  expect_equal(mm(el(th, "axis.title.x")$margin[1]), 4)
  expect_equal(mm(el(th, "axis.title.y")$margin[2]), 4)
})

test_that("axes and grid are 0.5 pt wide, grid in grey", {
  th <- theme_ipea()
  expect_equal(el(th, "axis.ticks")$linewidth, ipea_linewidth(0.5))
  expect_equal(el(th, "panel.grid.major.y")$linewidth, ipea_linewidth(0.5))
  expect_equal(el(th, "panel.grid.major.y")$colour, "#C7C8CA")
  expect_equal(el(th, "panel.border")$linewidth, ipea_linewidth(0.5))
})

test_that("frame controls the closing lines", {
  cheio <- theme_ipea(frame = "full")
  expect_s3_class(el(cheio, "panel.border"), "element_rect")
  expect_s3_class(el(cheio, "axis.line"), "element_blank")

  eixos <- theme_ipea(frame = "axes")
  expect_s3_class(el(eixos, "panel.border"), "element_blank")
  expect_s3_class(el(eixos, "axis.line.x"), "element_line")
  expect_s3_class(el(eixos, "axis.ticks"), "element_line")

  nenhum <- theme_ipea(frame = "none")
  expect_s3_class(el(nenhum, "panel.border"), "element_blank")
  expect_s3_class(el(nenhum, "axis.line"), "element_blank")
  expect_s3_class(el(nenhum, "axis.ticks"), "element_blank")
  expect_error(theme_ipea(frame = "metade"))
})

test_that("grid controls the direction of the grid lines", {
  eh_linha <- function(th, nome) inherits(el(th, nome), "element_line")
  expect_true(eh_linha(theme_ipea(), "panel.grid.major.y"))
  expect_false(eh_linha(theme_ipea(), "panel.grid.major.x"))
  expect_true(eh_linha(theme_ipea(grid = "vertical"), "panel.grid.major.x"))
  expect_false(eh_linha(theme_ipea(grid = "vertical"), "panel.grid.major.y"))
  expect_true(eh_linha(theme_ipea(grid = "both"), "panel.grid.major.x"))
  expect_true(eh_linha(theme_ipea(grid = "both"), "panel.grid.major.y"))
  expect_false(eh_linha(theme_ipea(grid = "none"), "panel.grid.major.y"))
  expect_false(eh_linha(theme_ipea(), "panel.grid.minor.y"))
})

test_that("legend sits at the bottom, without title, with 2 mm keys and the manual spacing", {
  th <- theme_ipea()
  expect_equal(th$legend.position, "bottom")
  expect_s3_class(el(th, "legend.title"), "element_blank")
  # 2 mm mais o recuo com que o ggplot2 desenha a chave de barras (ver test adiante)
  expect_equal(mm(el(th, "legend.key.size")), 2 + ipea_linewidth(0.5))
  expect_equal(el(th, "legend.key.justification"), "center")
  expect_equal(mm(el(th, "legend.key.spacing.x")), 4)
  expect_equal(mm(el(th, "legend.key.spacing.y")), 2)
  expect_equal(mm(el(th, "legend.text")$margin[4]), 1)   # esquerda
  expect_equal(theme_ipea(legend_position = "right")$legend.position, "right")
  expect_error(theme_ipea(legend_position = "embaixo"), "legend_position")
})

test_that("the palette of the style is the default of the plot, with no scale", {
  df <- data.frame(x = 1:3, y = 1:3, g = c("a", "b", "c"))
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y, colour = g)) + ggplot2::geom_point() + theme_ipea("td")
  expect_equal(ggplot2::layer_data(p)$colour, c("#02377C", "#0073AE", "#00B0DE"))

  p_nt <- ggplot2::ggplot(df, ggplot2::aes(g, y, fill = g)) + ggplot2::geom_col() + theme_ipea("nt")
  expect_equal(ggplot2::layer_data(p_nt)$fill, c("#4A001F", "#782368", "#A54A8C"))
})

test_that("a colour scale added by the user wins over the theme palette", {
  df <- data.frame(x = 1:2, y = 1:2, g = c("a", "b"))
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y, colour = g)) + ggplot2::geom_point() +
    scale_colour_ipea_d("livro") + theme_ipea("td")
  expect_equal(ggplot2::layer_data(p)$colour, c("#005B7F", "#0097C1"))
})

test_that("layer defaults come from the theme", {
  df <- data.frame(x = c("a", "b"), y = c(1, 2))
  barras <- ggplot2::ggplot(df, ggplot2::aes(x, y)) + ggplot2::geom_col() + theme_ipea("td")
  expect_equal(unique(ggplot2::layer_data(barras)$fill), "#02377C")
  expect_true(all(is.na(ggplot2::layer_data(barras)$colour)))      # sem contorno

  linhas <- ggplot2::ggplot(df, ggplot2::aes(x, y, group = 1)) + ggplot2::geom_line() +
    ggplot2::geom_point() + ggplot2::geom_text(ggplot2::aes(label = y)) + theme_ipea()
  expect_equal(unique(ggplot2::layer_data(linhas, 1)$linewidth), ipea_linewidth(1.5))
  expect_equal(unique(ggplot2::layer_data(linhas, 2)$shape), 16)
  expect_equal(unique(ggplot2::layer_data(linhas, 2)$size), ipea_pointsize(2))
  expect_equal(unique(ggplot2::layer_data(linhas, 3)$size), ipea_fontsize(6))
  expect_equal(unique(ggplot2::layer_data(linhas, 3)$colour), "#231F20")
})

test_that("theme_ipea() does not touch scales or layers of the plot", {
  p <- base_plot() + ggplot2::scale_y_continuous(labels = scales::label_percent())
  antes <- length(p$layers)
  p2 <- p + theme_ipea()
  expect_length(p2$layers, antes)
  expect_equal(p2$scales$get_scales("y")$labels(0.5), "50%")
  expect_null(p2$scales$get_scales("x"))
  # a ordem nao importa
  p3 <- base_plot() + theme_ipea() + ggplot2::scale_y_continuous(labels = scales::label_percent())
  expect_no_message(ggplot2::ggplot_build(p3))
})

test_that("family is passed on to text and to data labels", {
  th <- theme_ipea(family = "serif")
  expect_equal(el(th, "axis.text.x")$family, "serif")
  expect_equal(th$geom$family, "serif")
  expect_error(theme_ipea(family = c("a", "b")), "single string")
})

test_that("rendered line widths and marker size match the standard (SVG)", {
  skip_if_not_installed("svglite")
  df <- data.frame(x = 1:3, y = c(1, 3, 2))
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y)) + ggplot2::geom_line() + ggplot2::geom_point() +
    theme_ipea(family = "sans")
  arq <- tempfile(fileext = ".svg")
  svglite::svglite(arq, width = 4, height = 3)
  print(p)
  grDevices::dev.off()
  svg <- paste(readLines(arq, warn = FALSE), collapse = "\n")
  larguras <- as.numeric(sub("stroke-width: ", "", unique(regmatches(svg, gregexpr("stroke-width: [0-9.]+", svg))[[1]])))
  expect_true(any(abs(larguras - 1.5) < 0.02))    # linha da serie
  expect_true(any(abs(larguras - 0.5) < 0.02))    # eixos e grade
  raios <- as.numeric(sub("r='", "", regmatches(svg, gregexpr("r='[0-9.]+", svg))[[1]]))
  diametro_mm <- 2 * raios * 25.4 / 72
  expect_true(all(abs(diametro_mm - 2) < 0.05))   # marcador de 2 mm
})

# ---- legenda: tamanho real das chaves, lido no SVG ----------------------------

le_svg <- function(p) {
  arq <- withr::local_tempfile(fileext = ".svg")
  save_ipea(arq, p, height = 60)
  paste(readLines(arq, warn = FALSE), collapse = "\n")
}

test_that("the legend key of bars is a 2 mm square", {
  df <- data.frame(x = rep(c("a", "b"), 2), g = rep(c("Grupo um", "Grupo dois"), each = 2), y = 1:4)
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y, fill = g)) + ggplot2::geom_col() + theme_ipea("td")
  svg <- le_svg(p)
  # as chaves sao os unicos retangulos pequenos e cheios do arquivo
  m <- regmatches(svg, gregexpr("width='([0-9.]+)' height='([0-9.]+)'[^>]*fill: #0[0-9A-F]{5};", svg))[[1]]
  dims <- do.call(rbind, lapply(m, function(x) as.numeric(regmatches(x, gregexpr("[0-9]+\\.[0-9]+", x))[[1]][1:2])))
  chaves <- dims[dims[, 1] < 8 & dims[, 2] < 8, , drop = FALSE]
  expect_equal(nrow(chaves), 2)
  lado <- 2 / 25.4 * 72   # 2 mm em pontos
  expect_true(all(abs(chaves - lado) < 0.05))
})

test_that("the line sample in the legend is 4 mm wide", {
  df <- data.frame(x = rep(1:3, 2), g = rep(c("a", "b"), each = 3), y = c(1, 2, 3, 3, 2, 1))
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y, colour = g)) + geom_line_ipea() + theme_ipea("td")
  chave <- draw_key_ipea_line(data.frame(colour = "#02377C", linewidth = ipea_linewidth(1.5), linetype = 1, alpha = NA),
                              list(), c(5, 5))
  expect_equal(attr(chave, "width"), 0.4)
  expect_equal(as.numeric(chave$x0), 0)
  expect_equal(as.numeric(chave$x1), 1)
  expect_equal(chave$gp$lineend, "butt")
  svg <- le_svg(p)
  # amostras: tracos horizontais curtos, fora da area do grafico
  m <- regmatches(svg, gregexpr("<line x1='([0-9.]+)' y1='([0-9.]+)' x2='([0-9.]+)' y2='([0-9.]+)'[^>]*stroke: #0[0-9A-F]{5}", svg))[[1]]
  n <- lapply(m, function(x) as.numeric(regmatches(x, gregexpr("[0-9]+\\.[0-9]+", x))[[1]][1:4]))
  comp <- vapply(n, function(v) abs(v[3] - v[1]), numeric(1))
  expect_true(length(comp) >= 2)
  expect_true(all(abs(comp - 4 / 25.4 * 72) < 0.05))
})

test_that("the dashed line has dashes and gaps of two line widths", {
  tema <- theme_ipea()
  expect_equal(tema$palette.linetype.discrete[1:2], c("solid", "22"))
})

test_that("the top margin leaves room for a label at the top of the frame", {
  topo <- as.numeric(grid::convertUnit(theme_ipea()$plot.margin, "mm"))[1]
  meia_altura <- ipea_style()$text_size / 2 / 72 * 25.4
  expect_gt(topo, meia_altura)
})

test_that("the right margin holds half of a long label at the end of the axis", {
  direita <- as.numeric(grid::convertUnit(theme_ipea()$plot.margin, "mm"))[2]
  expect_equal(direita, 5)
  arq <- tempfile(fileext = ".pdf"); grDevices::pdf(arq); on.exit({grDevices::dev.off(); unlink(arq)})
  meia <- grid::convertWidth(grid::stringWidth("100.000"), "mm", valueOnly = TRUE) * 7 / 12 / 2
  expect_lt(meia, direita)
})

test_that("the last axis label stays inside the figure when the axis ends at the limit", {
  d <- data.frame(x = c(20000, 90000), y = c(40, 70))
  p <- ggplot2::ggplot(d, ggplot2::aes(x, y)) + geom_point_ipea() +
    scale_x_ipea_continuous(limits = c(0, 100000), flush = TRUE) + theme_ipea()
  arq <- tempfile(fileext = ".svg"); on.exit(unlink(arq), add = TRUE)
  save_ipea(arq, p)
  svg <- paste(readLines(arq, warn = FALSE), collapse = "")
  largura <- as.numeric(sub(".*<svg[^>]* width='([0-9.]+)pt'.*", "\\1", svg))
  x <- as.numeric(sub(".*<text x='([0-9.]+)'[^>]*text-anchor='middle'[^>]*>100\\.000<.*", "\\1", svg))
  # a ponta do eixo fica a 5 mm da borda da figura. Que meio rotulo de 7 pt cabe
  # nesse espaco e conferido no teste anterior, com as medidas de fonte do
  # dispositivo PDF, que sao as mesmas em qualquer sistema.
  expect_equal(largura - x, 5 / 25.4 * 72, tolerance = 0.01)
})

test_that("the unit conversions are exported and check their input", {
  expect_true(all(c("ipea_linewidth", "ipea_fontsize", "ipea_pointsize") %in% getNamespaceExports("ipeaplot")))
  expect_equal(ipea_linewidth(1.5) * ggplot2::.pt * 72 / 96, 1.5)
  expect_equal(ipea_fontsize(7) * ggplot2::.pt, 7)
  expect_equal(ipea_fontsize(c(6, 7)), c(6, 7) / ggplot2::.pt)
  expect_gt(ipea_pointsize(3), ipea_pointsize(2))
  expect_error(ipea_linewidth("1"), "numeric")
  expect_error(ipea_fontsize(-1), "non-negative")
  expect_error(ipea_pointsize("a"), "numeric")
})
