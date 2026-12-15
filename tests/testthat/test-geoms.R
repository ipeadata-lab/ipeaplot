serie <- data.frame(x = 1:3, y = c(2, 5, 3))
grupos <- data.frame(x = rep(1:3, 2), y = c(2, 5, 3, 4, 6, 7), g = rep(c("a", "b"), each = 3))

# ---- linhas e pontos ---------------------------------------------------------

test_that("a single line or set of points uses the first colour of the style", {
  p <- ggplot2::ggplot(serie, ggplot2::aes(x, y)) + geom_line_ipea() + geom_point_ipea() + theme_ipea("td")
  expect_equal(unique(ggplot2::layer_data(p, 1)$colour), "#02377C")
  expect_equal(unique(ggplot2::layer_data(p, 2)$colour), "#02377C")

  p_nt <- ggplot2::ggplot(serie, ggplot2::aes(x, y)) + geom_line_ipea() + theme_ipea("nt")
  expect_equal(unique(ggplot2::layer_data(p_nt, 1)$colour), "#4A001F")
})

test_that("mapped colours use the palette and a colour given by the user wins", {
  p <- ggplot2::ggplot(grupos, ggplot2::aes(x, y, colour = g)) + geom_line_ipea() + geom_point_ipea() + theme_ipea("td")
  expect_equal(unique(ggplot2::layer_data(p, 1)$colour), c("#02377C", "#0073AE"))
  expect_equal(unique(ggplot2::layer_data(p, 2)$colour), c("#02377C", "#0073AE"))

  p2 <- ggplot2::ggplot(serie, ggplot2::aes(x, y)) + geom_line_ipea(colour = "red") + theme_ipea()
  expect_equal(unique(ggplot2::layer_data(p2, 1)$colour), "red")
})

test_that("line width and marker still come from the theme", {
  p <- ggplot2::ggplot(serie, ggplot2::aes(x, y)) + geom_line_ipea() + geom_point_ipea() + theme_ipea()
  expect_equal(unique(ggplot2::layer_data(p, 1)$linewidth), ipea_linewidth(1.5))
  expect_equal(unique(ggplot2::layer_data(p, 2)$shape), 16)
  expect_equal(unique(ggplot2::layer_data(p, 2)$size), ipea_pointsize(2))
})

test_that("geom_line_ipea() draws the 4 mm line sample in the legend", {
  chave <- GeomLineIpea$draw_key(
    data.frame(colour = "black", linewidth = 1, linetype = 1, alpha = NA), list(), c(5, 5)
  )
  expect_equal(attr(chave, "width"), 0.4)
  camada <- geom_line_ipea()
  expect_s3_class(camada$geom, "GeomLineIpea")
  expect_s3_class(geom_point_ipea()$geom, "GeomPointIpea")
})

test_that("the layers work without theme_ipea()", {
  p <- ggplot2::ggplot(serie, ggplot2::aes(x, y)) + geom_line_ipea() + geom_point_ipea()
  expect_no_error(ggplot2::ggplotGrob(p))
})

# ---- rotulos de dados --------------------------------------------------------

barras <- data.frame(x = c("a", "b", "c"), y = c(1500, 20000, 310.5))

test_that("numeric labels are written in the Ipea format", {
  p <- ggplot2::ggplot(barras, ggplot2::aes(x, y)) + ggplot2::geom_col() +
    geom_text_ipea(ggplot2::aes(label = y), accuracy = 1) + theme_ipea()
  expect_equal(ggplot2::layer_data(p, 2)$label, c("1.500", "20.000", "310"))

  p2 <- ggplot2::ggplot(barras, ggplot2::aes(x, y)) + geom_text_ipea(ggplot2::aes(label = y), accuracy = 0.1)
  expect_equal(ggplot2::layer_data(p2, 1)$label, c("1.500,0", "20.000,0", "310,5"))

  p3 <- ggplot2::ggplot(barras, ggplot2::aes(x, y)) +
    geom_text_ipea(ggplot2::aes(label = y), accuracy = 0.1, decimal.mark = ".")
  expect_equal(ggplot2::layer_data(p3, 1)$label, c("1,500.0", "20,000.0", "310.5"))
})

test_that("values that look like years still get the thousands separator", {
  df <- data.frame(x = c("a", "b"), y = c(1900, 2100))
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y)) + geom_text_ipea(ggplot2::aes(label = y))
  expect_equal(ggplot2::layer_data(p, 1)$label, c("1.900", "2.100"))
})

test_that("text labels are left as they are", {
  df <- data.frame(x = c("a", "b"), y = 1:2, r = c("BRA", "CHL"))
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y)) + geom_text_ipea(ggplot2::aes(label = r))
  expect_equal(ggplot2::layer_data(p, 1)$label, c("BRA", "CHL"))
})

test_that("where sets the alignment and values from the user win", {
  alinhamento <- function(camada) c(camada$aes_params$vjust, camada$aes_params$hjust)
  expect_equal(alinhamento(geom_text_ipea()), c(-0.6, 0.5))
  expect_equal(alinhamento(geom_text_ipea(where = "right")), c(0.5, -0.25))
  expect_equal(alinhamento(geom_text_ipea(where = "inside")), c(0.5, 0.5))
  expect_equal(alinhamento(geom_text_ipea(vjust = 2)), c(2, 0.5))
  expect_error(geom_text_ipea(where = "embaixo"))
  expect_error(geom_text_ipea(decimal.mark = ";"), 'must be "," or "."')
})

test_that("contrast is used only inside the bars and never over a colour from the user", {
  expect_false(geom_text_ipea()$geom_params$contrast)
  expect_true(geom_text_ipea(where = "inside")$geom_params$contrast)
  expect_false(geom_text_ipea(where = "inside", colour = "red")$geom_params$contrast)
  expect_false(geom_text_ipea(ggplot2::aes(colour = x), where = "inside")$geom_params$contrast)
})

# cores do texto desenhado, em hexadecimal, para comparar "white" com "#FFFFFF"
cores_do_texto <- function(p, camada) {
  g <- ggplot2::layer_grob(p, camada)[[1]]$children[[1]]
  m <- grDevices::col2rgb(g$gp$col)
  grDevices::rgb(m[1, ], m[2, ], m[3, ], maxColorValue = 255)
}

test_that("labels inside the bars contrast with the fill", {
  df <- data.frame(x = c("a", "b"), y = c(5, 8), g = c("escuro", "claro"))
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y, fill = g)) + ggplot2::geom_col() +
    geom_text_ipea(ggplot2::aes(label = y), where = "inside") +
    ggplot2::scale_fill_manual(values = c(escuro = "#02377C", claro = "#ADCDEC")) + theme_ipea()
  expect_equal(cores_do_texto(p, 2), c("#FFFFFF", "#231F20"))

  # sem fill mapeado, as barras saem na primeira cor da paleta: texto branco
  p2 <- ggplot2::ggplot(df, ggplot2::aes(x, y)) + ggplot2::geom_col() +
    geom_text_ipea(ggplot2::aes(label = y), where = "inside") + theme_ipea()
  expect_true(all(cores_do_texto(p2, 2) == "#FFFFFF"))

  # acima das barras o texto fica na cor de tinta do tema
  p3 <- ggplot2::ggplot(df, ggplot2::aes(x, y, fill = g)) + ggplot2::geom_col() +
    geom_text_ipea(ggplot2::aes(label = y)) + theme_ipea()
  expect_true(all(cores_do_texto(p3, 2) == "#231F20"))
})

test_that("data labels are 6 pt and do not create a legend", {
  p <- ggplot2::ggplot(barras, ggplot2::aes(x, y)) + geom_text_ipea(ggplot2::aes(label = y)) + theme_ipea()
  expect_equal(unique(ggplot2::layer_data(p, 1)$size), ipea_fontsize(6))
  expect_false(geom_text_ipea()$show.legend)
})

# ---- destaque ----------------------------------------------------------------

paises <- data.frame(pais = c("Chile", "Brasil", "Peru"), v = c(3, 2, 1))

test_that("highlight by name paints one category differently", {
  p <- ggplot2::ggplot(paises, ggplot2::aes(pais, v, fill = pais)) + ggplot2::geom_col() +
    scale_fill_ipea_highlight("Brasil")
  # layer_data() devolve as linhas na ordem dos dados: Chile, Brasil, Peru
  expect_equal(ggplot2::layer_data(p)$fill, c("#02377C", "#00B0DE", "#02377C"))
})

test_that("highlight works with a logical mapping", {
  p <- ggplot2::ggplot(paises, ggplot2::aes(pais, v, fill = pais == "Brasil")) + ggplot2::geom_col() +
    scale_fill_ipea_highlight()
  expect_equal(ggplot2::layer_data(p)$fill, c("#02377C", "#00B0DE", "#02377C"))
})

test_that("highlight colours follow the style and can be changed", {
  cores <- function(...) {
    p <- ggplot2::ggplot(paises, ggplot2::aes(pais, v, fill = pais)) + ggplot2::geom_col() +
      scale_fill_ipea_highlight("Brasil", ...)
    # ordem dos dados: Chile (base), Brasil (destaque)
    ggplot2::layer_data(p)$fill[2:1]
  }
  expect_equal(cores(style = "nt"), c("#A54A8C", "#4A001F"))
  expect_equal(cores(style = "livro"), c("#0097C1", "#005B7F"))
  expect_equal(cores(base = "grey80", colour = "red"), c("red", "grey80"))
  expect_equal(cores(color = "red"), c("red", "#02377C"))
})

test_that("several categories can be highlighted, and the colour version works", {
  p <- ggplot2::ggplot(paises, ggplot2::aes(pais, v, colour = pais)) + ggplot2::geom_point() +
    scale_colour_ipea_highlight(c("Brasil", "Peru"))
  expect_equal(ggplot2::layer_data(p)$colour, c("#02377C", "#00B0DE", "#00B0DE"))
  expect_identical(scale_color_ipea_highlight, scale_colour_ipea_highlight)
})

test_that("the highlight scale hides its legend by default and validates input", {
  expect_equal(scale_fill_ipea_highlight("Brasil")$guide, "none")
  expect_equal(scale_fill_ipea_highlight("Brasil", guide = "legend")$guide, "legend")
  expect_error(scale_fill_ipea_highlight(NULL), "categories to highlight")
  expect_error(scale_fill_ipea_highlight(NA), "categories to highlight")
  expect_error(scale_fill_ipea_highlight("Brasil", style = "revista"), "Unknown style")
})

test_that("each style has a highlight colour that belongs to its palette", {
  for (nome in ipea_styles()) {
    s <- ipea_style(nome)
    expect_true(s$highlight %in% s$palette)
    expect_false(s$highlight == s$palette[1])
  }
})


test_that("data labels are not clipped by the plotting area", {
  df <- data.frame(x = c("a", "b"), y = c(5, 8))
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y)) + ggplot2::geom_col() +
    geom_text_ipea(ggplot2::aes(label = y)) + scale_y_ipea_continuous(flush = TRUE, limits = c(0, 8)) +
    theme_ipea()
  g <- ggplot2::layer_grob(p, 2)[[1]]
  expect_s3_class(g, "gTree")
  # o grid guarda clip = "off" como NA (TRUE e "on", FALSE e "inherit")
  expect_true(is.na(g$vp$clip))
  expect_s3_class(g$children[[1]], "text")
  # o painel continua cortando as demais camadas
  expect_null(ggplot2::layer_grob(p, 1)[[1]]$vp)
  expect_no_error(ggplot2::ggplotGrob(p))
})
