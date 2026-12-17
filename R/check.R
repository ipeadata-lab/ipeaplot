# ---- auxiliares --------------------------------------------------------------

# Cor em hexadecimal maiusculo, para comparar "white" com "#FFFFFF". NA fica NA.
ipea_hex <- function(x) {
  x <- as.character(x)
  out <- rep(NA_character_, length(x))
  ok <- !is.na(x) & !x %in% c("transparent", "NA")
  if (any(ok)) {
    m <- grDevices::col2rgb(x[ok])
    out[ok] <- grDevices::rgb(m[1, ], m[2, ], m[3, ], maxColorValue = 255)
  }
  out
}

# `linewidth` do ggplot2 -> pontos (inverso de ipea_linewidth()).
ipea_lw_pt <- function(linewidth) linewidth / ipea_linewidth(1)

ipea_is_blank <- function(el) is.null(el) || inherits(el, "element_blank")

# Estilo do grafico, lido da cor de destaque do tema. Sem theme_ipea(), "ipea".
ipea_guess_style <- function(theme) {
  cor <- tryCatch(ipea_hex(ggplot2::calc_element("geom", theme)@accent), error = function(e) NA)
  if (length(cor) != 1L || is.na(cor)) return("ipea")
  for (nome in names(.ipea_styles)) {
    if (identical(cor, .ipea_styles[[nome]]$palette[1])) return(nome)
  }
  "ipea"
}

# Rotulos numericos fora do formato do idioma. Devolve os rotulos com problema.
# Em portugues e espanhol: ponto seguido de um numero de digitos diferente de
# tres (ponto decimal) ou cinco digitos seguidos (falta o separador de milhar;
# quatro digitos podem ser um ano). Em ingles, o mesmo com a virgula.
ipea_bad_numbers <- function(labels, decimal.mark) {
  labels <- as.character(unlist(labels))
  labels <- labels[!is.na(labels)]
  errado <- if (decimal.mark == ",") "\\." else ","
  fora <- grepl(paste0("[0-9]", errado, "[0-9]{1,2}([^0-9]|$)"), labels) |
    grepl(paste0("[0-9]", errado, "[0-9]{4,}"), labels) |
    grepl("(^|[^0-9.,])[0-9]{5,}", labels)
  labels[fora]
}

ipea_exemplos <- function(x, n = 3) {
  x <- unique(x)
  paste0(paste0('"', utils::head(x, n), '"', collapse = ", "), if (length(x) > n) ", ..." else "")
}

# Comprimento, em mm, de cada barra de cores do grafico (legenda de escala
# continua). Mede a barra no grafico montado, que e onde o comprimento fica
# definido: depende da guia, do tema e da posicao da legenda. Sem barra de
# cores, ou se o grafico nao puder ser montado, devolve numeric(0).
ipea_colourbar_lengths <- function(plot) {
  aberto <- grDevices::dev.cur()
  grDevices::pdf(NULL)
  on.exit({
    grDevices::dev.off()
    if (aberto > 1) grDevices::dev.set(aberto)
  })
  tryCatch({
    tabela <- ggplot2::ggplotGrob(plot)
    caixas <- tabela$grobs[grepl("^guide-box", tabela$layout$name)]
    unlist(lapply(caixas, function(caixa) {
      if (!inherits(caixa, "gtable")) return(numeric(0))
      unlist(lapply(caixa$grobs, function(guia) {
        if (!inherits(guia, "gtable")) return(numeric(0))
        k <- which(guia$layout$name == "bar")
        vapply(k, function(i) {
          max(grid::convertWidth(guia$widths[guia$layout$l[i]], "mm", valueOnly = TRUE),
              grid::convertHeight(guia$heights[guia$layout$t[i]], "mm", valueOnly = TRUE))
        }, numeric(1))
      }))
    }))
  }, error = function(e) numeric(0))
}

# ---- verificacao -------------------------------------------------------------

#' Check a plot against the Ipea standard
#'
#' @description
#' `check_ipea()` examines a finished plot and lists what departs from the
#' standard of Ipea publications. It does not change the plot.
#'
#' The checks are of two kinds:
#'
#' * `"warning"`: the plot departs from a standard identified in the publications or from the Ipea
#'   Editorial Manual, such as text that is not 7 pt, colours outside the
#'   palette of the style, bars that do not sit on the axis or numbers written
#'   with the wrong separators;
#' * `"note"`: something worth a look, but that may be right, such as a title
#'   inside the image or a font other than Frutiger.
#'
#' @details
#' What is checked:
#'
#' | Item | Standard |
#' |---|---|
#' | `text_size` | axis and legend text of 7 pt |
#' | `text_colour` | axis text in the ink colour (`#231F20`) |
#' | `font` | Frutiger (note when another font is in use) |
#' | `frame` | axes, frame and ticks of 0.5 pt, in the ink colour; ticks of 2 mm |
#' | `grid` | grid of 0.5 pt in `#C7C8CA`, no minor grid |
#' | `background` | white background |
#' | `legend` | legend at the bottom, without title |
#' | `colourbar` | colour bar of continuous legends at least 20 mm long |
#' | `colours` | colours of the layers within the palette of the style |
#' | `n_series` | no more series than colours in the palette |
#' | `bar_outline` | bars without outline (note for hollow bars) |
#' | `bar_flush` | bars sitting on the axis line |
#' | `bar_ticks` | ticks between the categories of bar charts |
#' | `bar_grid` | grid along the values in horizontal bars (note) |
#' | `line_width` | lines of 1.5 pt |
#' | `point_size` | markers of 2 mm, in one of the shapes of the package |
#' | `label_size` | data labels of 6 pt |
#' | `number_format` | numbers of axes and legends in the format of the language |
#' | `labels_in_image` | title, subtitle or caption inside the image (note) |
#'
#' Items that do not apply to the plot, such as the bar checks in a line chart,
#' are left out of the result.
#'
#' The function cannot see what depends on the saved file: the width and the
#' height of the figure and the file format. Use [save_ipea()] for those.
#' Charts with facets are checked on the first panel only.
#'
#' @param plot A 'ggplot2' plot. The default is the last plot displayed.
#' @param style Name of the style to check against. The default, `NULL`, reads
#'   it from the theme of the plot (`"ipea"` when [theme_ipea()] was not used).
#' @inheritParams label_ipea
#'
#' @return A data frame of class `ipea_check`, with one row per check and the
#'   columns `item`, `status` (`"ok"`, `"warning"` or `"note"`) and `message`.
#'   Printing it lists the warnings and the notes.
#' @export
#' @examples
#' library(ggplot2)
#'
#' df <- data.frame(uf = c("AC", "BA", "CE"), valor = c(12500, 33100, 21700))
#'
#' # a plot with the defaults of 'ggplot2'
#' p <- ggplot(df, aes(uf, valor)) + geom_col()
#' check_ipea(p)
#'
#' # the same plot in the Ipea standard
#' p_ipea <- p +
#'   scale_x_ipea_discrete() +
#'   scale_y_ipea_continuous(flush = TRUE) +
#'   labs(x = NULL, y = NULL) +
#'   theme_ipea()
#' check_ipea(p_ipea)
#'
#' # the result is a data frame
#' res <- check_ipea(p)
#' res[res$status == "warning", c("item", "message")]
check_ipea <- function(plot = ggplot2::last_plot(), style = NULL, lang = NULL) {
  if (!ggplot2::is_ggplot(plot)) {
    stop("`plot` must be a ggplot2 plot.", call. = FALSE)
  }
  lang <- ipea_resolve_lang(lang)
  decimal.mark <- .ipea_langs[[lang]]$decimal.mark
  # Montar o grafico pede medidas ao dispositivo grafico. Sem um dispositivo
  # aberto, o R abriria o padrao: uma janela, ou o arquivo Rplots.pdf fora de
  # sessao interativa. A verificacao usa um dispositivo sem saida e devolve o
  # que estava em uso.
  aberto <- grDevices::dev.cur()
  grDevices::pdf(NULL)
  on.exit({
    grDevices::dev.off()
    if (aberto > 1) grDevices::dev.set(aberto)
  }, add = TRUE)
  constr <- ggplot2::ggplot_build(plot)
  tema <- ggplot2::complete_theme(plot$theme)
  nome_estilo <- if (is.null(style)) ipea_guess_style(tema) else ipea_style(style)$name
  s <- ipea_style(nome_estilo)
  tol <- 0.05

  itens <- character(0); situacoes <- character(0); mensagens <- character(0)
  registrar <- function(item, problemas = character(0), status = "warning") {
    itens <<- c(itens, item)
    situacoes <<- c(situacoes, if (length(problemas) == 0) "ok" else status)
    mensagens <<- c(mensagens, paste(problemas, collapse = " "))
  }
  el <- function(nome) tryCatch(ggplot2::calc_element(nome, tema), error = function(e) NULL)
  pt <- function(x) format(round(x, 2), decimal.mark = ".", nsmall = 0)

  # ---- camadas: que tipo de grafico e este
  geoms <- lapply(plot$layers, function(l) l$geom)
  e_tipo <- function(g, classes) inherits(g, classes)
  barras <- which(vapply(geoms, e_tipo, logical(1), classes = c("GeomBar", "GeomCol")))
  linhas <- which(vapply(geoms, function(g) {
    inherits(g, c("GeomLine", "GeomPath", "GeomStep")) && !inherits(g, "GeomSmooth")
  }, logical(1)))
  pontos <- which(vapply(geoms, e_tipo, logical(1), classes = "GeomPoint"))
  textos <- which(vapply(geoms, e_tipo, logical(1), classes = c("GeomText", "GeomLabel")))
  invertido <- inherits(constr$layout$coord, "CoordFlip")
  dado <- function(i, coluna) {
    d <- constr$data[[i]]
    if (coluna %in% names(d)) d[[coluna]] else NULL
  }

  # ---- textos do tema: 7 pt, na cor de tinta
  problemas <- character(0)
  for (nome in c("axis.text.x", "axis.text.y", "axis.title.x", "axis.title.y", "legend.text")) {
    e <- el(nome)
    if (!ipea_is_blank(e) && !is.null(e$size) && abs(e$size - s$text_size) > tol) {
      problemas <- c(problemas, paste0("`", nome, "` is ", pt(e$size), " pt."))
    }
  }
  if (length(problemas) > 0) {
    problemas <- c(problemas, paste0("The standard is ", s$text_size, " pt: use theme_ipea()."))
  }
  registrar("text_size", problemas)

  problemas <- character(0)
  for (nome in c("axis.text.x", "axis.text.y")) {
    e <- el(nome)
    if (!ipea_is_blank(e) && !identical(ipea_hex(e$colour), s$ink)) {
      problemas <- c(problemas, paste0("`", nome, "` is ", ipea_hex(e$colour), "; the standard is ", s$ink, "."))
    }
  }
  registrar("text_colour", problemas)

  e <- el("axis.text.x")
  familia <- if (ipea_is_blank(e) || is.null(e$family) || identical(e$family, "")) "the default font of the device" else e$family
  registrar("font", if (grepl("^Frutiger", familia)) character(0) else {
    paste0("The text uses ", familia, "; Ipea publications use Frutiger. ",
           "This is expected when Frutiger is not installed (see ipea_font()).")
  }, status = "note")

  # ---- eixos, moldura e hastes: 0,5 pt na cor de tinta; hastes de 2 mm
  problemas <- character(0)
  for (nome in c("panel.border", "axis.line.x", "axis.line.y", "axis.ticks.x", "axis.ticks.y")) {
    e <- el(nome)
    if (ipea_is_blank(e)) next
    if (!is.null(e$linewidth) && abs(ipea_lw_pt(e$linewidth) - s$axis_linewidth) > tol) {
      problemas <- c(problemas, paste0("`", nome, "` is ", pt(ipea_lw_pt(e$linewidth)), " pt (standard: ", s$axis_linewidth, " pt)."))
    }
    if (!is.na(ipea_hex(e$colour)) && !identical(ipea_hex(e$colour), s$ink)) {
      problemas <- c(problemas, paste0("`", nome, "` is ", ipea_hex(e$colour), " (standard: ", s$ink, ")."))
    }
  }
  haste <- el("axis.ticks.length.x.bottom") %||% el("axis.ticks.length")
  if (!ipea_is_blank(el("axis.ticks.x")) && !is.null(haste)) {
    mm <- tryCatch(as.numeric(grid::convertUnit(haste, "mm")), error = function(e) NA_real_)
    if (!is.na(mm) && abs(mm - s$tick_length) > 0.05) {
      problemas <- c(problemas, paste0("The ticks are ", pt(mm), " mm long (standard: ", s$tick_length, " mm)."))
    }
  }
  registrar("frame", problemas)

  # ---- grade
  problemas <- character(0)
  for (nome in c("panel.grid.major.x", "panel.grid.major.y")) {
    e <- el(nome)
    if (ipea_is_blank(e)) next
    if (!is.null(e$linewidth) && abs(ipea_lw_pt(e$linewidth) - s$grid_linewidth) > tol) {
      problemas <- c(problemas, paste0("`", nome, "` is ", pt(ipea_lw_pt(e$linewidth)), " pt (standard: ", s$grid_linewidth, " pt)."))
    }
    if (!identical(ipea_hex(e$colour), s$grid)) {
      problemas <- c(problemas, paste0("`", nome, "` is ", ipea_hex(e$colour), " (standard: ", s$grid, ")."))
    }
  }
  if (!ipea_is_blank(el("panel.grid.minor.x")) || !ipea_is_blank(el("panel.grid.minor.y"))) {
    problemas <- c(problemas, "The plot has a minor grid; the publications have none.")
  }
  registrar("grid", problemas)

  # ---- fundo
  problemas <- character(0)
  for (nome in c("panel.background", "plot.background")) {
    e <- el(nome)
    if (!ipea_is_blank(e) && !is.na(ipea_hex(e$fill)) && !identical(ipea_hex(e$fill), "#FFFFFF")) {
      problemas <- c(problemas, paste0("`", nome, "` is ", ipea_hex(e$fill), "; the standard is white."))
    }
  }
  registrar("background", problemas)

  # ---- legenda: so quando o grafico tem uma
  # rotulos depois da construcao: incluem os nomes vindos do mapeamento
  rotulos_constr <- tryCatch(ggplot2::get_labs(plot), error = function(e) constr$plot$labels)
  escalas <- constr$plot$scales$scales
  posicao <- c("x", "y", "xmin", "xmax", "ymin", "ymax", "xend", "yend")
  de_legenda <- Filter(function(sc) {
    !any(sc$aesthetics %in% posicao) && !identical(sc$guide, "none") && !isFALSE(sc$guide)
  }, escalas)
  onde <- el("legend.position")
  if (length(de_legenda) > 0 && !identical(onde, "none")) {
    problemas <- character(0)
    if (!identical(onde, "bottom")) {
      problemas <- c(problemas, paste0('The legend is at "', paste(onde, collapse = ","), '"; the standard is "bottom".'))
    }
    # com nome NULL na escala (ou em labs()), a legenda nao tem titulo
    tem_titulo <- !ipea_is_blank(el("legend.title")) && any(vapply(de_legenda, function(sc) {
      nome <- if (inherits(sc$name, "waiver")) rotulos_constr[[sc$aesthetics[1]]] else sc$name
      !is.null(nome)
    }, logical(1)))
    if (tem_titulo) problemas <- c(problemas, "The legend has a title; the standard is no title.")
    registrar("legend", problemas)

    # barra de cores: a do ggplot2 tira o comprimento da chave da legenda, que
    # theme_ipea() fixa em 2 mm; fica com cerca de 1 cm e os numeros se sobrepoem
    comprimentos <- ipea_colourbar_lengths(plot)
    if (length(comprimentos) > 0) {
      curtas <- comprimentos[comprimentos < 20]
      registrar("colourbar", if (length(curtas) > 0) {
        paste0("The colour bar of the legend is ", pt(min(curtas)), " mm long and its labels may overlap. ",
               "Use scale_colour_ipea_c() or scale_fill_ipea_c(), which draw a bar of 40 mm.")
      } else character(0))
    }
  }

  # ---- cores das camadas
  continua <- function(aes) {
    sc <- constr$plot$scales$get_scales(aes)
    !is.null(sc) && !sc$is_discrete()
  }
  usadas <- character(0)
  for (i in barras) if (!continua("fill")) {
    preench <- dado(i, "fill")
    # barra vazada: preenchimento branco com contorno; o branco nao conta como cor de serie
    vazada <- !is.na(ipea_hex(dado(i, "colour") %||% NA)) & ipea_hex(preench) %in% "#FFFFFF"
    usadas <- c(usadas, preench[!vazada])
  }
  for (i in c(linhas, pontos)) if (!continua("colour")) usadas <- c(usadas, dado(i, "colour"))
  usadas <- unique(stats::na.omit(ipea_hex(usadas)))
  if (length(c(barras, linhas, pontos)) > 0) {
    fora <- setdiff(usadas, c(s$palette, s$ink))
    registrar("colours", if (length(fora) > 0) {
      paste0("Colours outside the palette of the \"", nome_estilo, "\" style: ",
             paste(utils::head(fora, 5), collapse = ", "), if (length(fora) > 5) ", ..." else "",
             ". Use theme_ipea() or scale_colour_ipea()/scale_fill_ipea().")
    } else character(0))
  }
  n_series <- max(c(0, vapply(c("colour", "fill"), function(aes) {
    sc <- constr$plot$scales$get_scales(aes)
    # a escala de destaque tem uma categoria por barra, nao uma serie por categoria
    if (is.null(sc) || !sc$is_discrete() || inherits(sc, "ScaleIpeaHighlight")) 0L else length(sc$get_limits())
  }, integer(1))))
  if (n_series > 0) {
    registrar("n_series", if (n_series > length(s$palette)) {
      paste0("The plot has ", n_series, " series and the palette of the \"", nome_estilo, "\" style has ",
             length(s$palette), " colours. Group categories or use small multiples.")
    } else character(0))
  }

  # ---- barras
  if (length(barras) > 0) {
    # contorno em barra cheia contraria o padrao; barra vazada (branca, com contorno)
    # e usada nas publicacoes para separar duas series e fica como nota
    borda <- do.call(rbind, lapply(barras, function(i) {
      cor <- ipea_hex(dado(i, "colour") %||% NA)
      fundo <- ipea_hex(dado(i, "fill") %||% NA)
      data.frame(cor = cor, vazada = is.na(fundo) | fundo == "#FFFFFF",
                 igual = !is.na(fundo) & !is.na(cor) & fundo == cor, stringsAsFactors = FALSE)
    }))
    borda <- borda[!is.na(borda$cor), , drop = FALSE]
    # contorno da cor do preenchimento nao aparece: acompanha as barras vazadas do mesmo grafico
    cheias <- unique(borda$cor[!borda$vazada & !(borda$igual & any(borda$vazada))])
    if (length(cheias) > 0 || nrow(borda) == 0) {
      registrar("bar_outline", if (length(cheias) > 0) {
        paste0("The bars have an outline (", paste(utils::head(cheias, 3), collapse = ", "), "); the standard is no outline.")
      } else character(0))
    } else {
      registrar("bar_outline", paste0("The plot has hollow bars (white, with an outline). The publications use them to tell ",
                                      "two series apart; check that this is the case."), status = "note")
    }

    deitada <- vapply(barras, function(i) isTRUE(any(dado(i, "flipped_aes"))), logical(1))
    # eixo dos valores e eixo das categorias, antes de coord_flip()
    eixo_valor <- if (all(deitada)) "x" else "y"
    eixo_categ <- if (all(deitada)) "y" else "x"
    esc_valor <- if (eixo_valor == "x") constr$layout$panel_scales_x[[1]] else constr$layout$panel_scales_y[[1]]
    esc_categ <- if (eixo_categ == "x") constr$layout$panel_scales_x[[1]] else constr$layout$panel_scales_y[[1]]

    base <- unlist(lapply(barras, dado, coluna = if (eixo_valor == "x") "xmin" else "ymin"))
    if (!esc_valor$is_discrete() && length(base) > 0 && all(base >= 0, na.rm = TRUE)) {
      ex <- esc_valor$expand
      encostada <- !inherits(ex, "waiver") && length(ex) >= 2 && ex[1] == 0 && ex[2] == 0
      registrar("bar_flush", if (!encostada) {
        paste0("The bars do not sit on the axis line. Use scale_", eixo_valor, "_ipea_continuous(flush = TRUE).")
      } else character(0))
    }
    if (esc_categ$is_discrete()) {
      guia <- esc_categ$guide
      entre <- inherits(guia, "Guide") && isTRUE(guia$params$minor.ticks)
      registrar("bar_ticks", if (!entre) {
        paste0("The ticks point to the centre of the categories; in bar charts the Editorial Manual ",
               "places them between the categories. Use scale_", eixo_categ, "_ipea_discrete().")
      } else character(0))
    }
    # barras horizontais na tela: deitadas sem coord_flip(), ou em pe com coord_flip()
    horizontal <- xor(all(deitada), invertido)
    if (horizontal) {
      # elemento da grade que cruza o eixo dos valores, como aparece na tela
      ao_longo <- !ipea_is_blank(el("panel.grid.major.x"))
      atraves <- !ipea_is_blank(el("panel.grid.major.y"))
      registrar("bar_grid", if (atraves && !ao_longo) {
        'Horizontal bars with a horizontal grid: the grid does not help to read the values. Consider theme_ipea(grid = "vertical").'
      } else character(0), status = "note")
    }
  }

  # ---- linhas, pontos e rotulos de dados
  if (length(linhas) > 0) {
    lw <- unique(round(ipea_lw_pt(unlist(lapply(linhas, dado, coluna = "linewidth"))), 2))
    lw <- lw[!is.na(lw) & abs(lw - s$linewidth) > tol]
    registrar("line_width", if (length(lw) > 0) {
      paste0("Lines of ", paste(pt(lw), collapse = ", "), " pt; the standard is ", s$linewidth, " pt.")
    } else character(0))
  }
  if (length(pontos) > 0) {
    problemas <- character(0)
    tam <- unique(round(unlist(lapply(pontos, dado, coluna = "size")), 3))
    tam <- tam[!is.na(tam) & abs(tam - ipea_pointsize(s$point_size)) > 0.05]
    if (length(tam) > 0) {
      problemas <- c(problemas, paste0("Markers with `size` ", paste(pt(tam), collapse = ", "),
                                       "; the 2 mm marker of the standard is `size` ", pt(ipea_pointsize(s$point_size)), "."))
    }
    forma <- unique(unlist(lapply(pontos, dado, coluna = "shape")))
    forma <- forma[!forma %in% c(16, 15, 17, 18, 1, 0, 3)]   # 3: cruz, usada nas publicacoes
    if (length(forma) > 0) {
      problemas <- c(problemas, paste0("Marker shapes outside the set of the package: ", paste(forma, collapse = ", "), "."))
    }
    registrar("point_size", problemas)
  }
  if (length(textos) > 0) {
    tam <- unique(round(unlist(lapply(textos, dado, coluna = "size")) * ggplot2::.pt, 2))
    tam <- tam[!is.na(tam) & abs(tam - s$label_size) > tol]
    registrar("label_size", if (length(tam) > 0) {
      paste0("Data labels of ", paste(pt(tam), collapse = ", "), " pt; the standard is ", s$label_size, " pt. Use geom_text_ipea().")
    } else character(0))
  }

  # ---- formato dos numeros nos eixos e nas legendas
  problemas <- character(0)
  for (eixo in c("x", "y")) {
    esc <- if (eixo == "x") constr$layout$panel_scales_x[[1]] else constr$layout$panel_scales_y[[1]]
    if (is.null(esc) || esc$is_discrete()) next
    rot <- tryCatch(ggplot2::get_guide_data(plot, eixo)$.label, error = function(e) NULL)
    ruins <- ipea_bad_numbers(rot, decimal.mark)
    if (length(ruins) > 0) {
      problemas <- c(problemas, paste0("Axis ", eixo, ": ", ipea_exemplos(ruins), ". Use scale_", eixo, "_ipea_continuous()."))
    }
  }
  for (sc in de_legenda) {
    if (sc$is_discrete()) next
    ruins <- ipea_bad_numbers(tryCatch(sc$get_labels(), error = function(e) NULL), decimal.mark)
    if (length(ruins) > 0) {
      aes <- sc$aesthetics[1]
      problemas <- c(problemas, paste0("Legend of ", aes, ": ", ipea_exemplos(ruins), ". Use scale_", aes, "_ipea_c()."))
    }
  }
  if (length(problemas) > 0) {
    formato <- if (decimal.mark == ",") "10.000,5" else "10,000.5"
    problemas <- c(paste0('Numbers outside the format of the language "', lang, '" (', formato, ")."), problemas)
  }
  registrar("number_format", problemas)

  # ---- titulo e rodape dentro da imagem
  dentro <- c(title = "title", subtitle = "subtitle", caption = "caption")
  dentro <- names(dentro)[vapply(dentro, function(n) !is.null(plot$labels[[n]]), logical(1))]
  registrar("labels_in_image", if (length(dentro) > 0) {
    paste0("The image has ", paste(dentro, collapse = ", "), ". For the Ipea Editorial, title, source and notes ",
           "go in the text of the document, not in the image.")
  } else character(0), status = "note")

  structure(
    data.frame(item = itens, status = situacoes, message = mensagens, stringsAsFactors = FALSE),
    class = c("ipea_check", "data.frame"), style = nome_estilo
  )
}

#' @export
print.ipea_check <- function(x, ...) {
  avisos <- x[x$status == "warning", , drop = FALSE]
  notas <- x[x$status == "note", , drop = FALSE]
  cat("<ipea_check> style \"", attr(x, "style"), "\": ", sum(x$status == "ok"), " ok, ",
      nrow(avisos), " warning(s), ", nrow(notas), " note(s)\n", sep = "")
  escrever <- function(linhas, titulo) {
    if (nrow(linhas) == 0) return(invisible())
    cat("\n", titulo, "\n", sep = "")
    for (i in seq_len(nrow(linhas))) {
      texto <- strwrap(linhas$message[i], width = 0.9 * getOption("width", 80), exdent = 4,
                       initial = paste0("  ", linhas$item[i], ": "))
      cat(texto, sep = "\n")
    }
  }
  escrever(avisos, "Warnings (outside the standard)")
  escrever(notas, "Notes (worth a look)")
  if (nrow(avisos) == 0 && nrow(notas) == 0) cat("Nothing to report.\n")
  invisible(x)
}
