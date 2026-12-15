# Especificacoes dos estilos editoriais do Ipea.
#
# Origem dos valores:
#  - "manual":  Manual Editorial do Ipea, secao Ilustracoes
#    (https://www.ipea.gov.br/manualeditorial/padroes/padroes-grafico-visuais/ilustracoes-pi.html)
#  - "medido":  medicao de 2.830 graficos publicados pelo Ipea em 2024-2026
#    (Textos para Discussao, Notas Tecnicas, livros e relatorios).

# O que e igual em todas as publicacoes.
.ipea_base <- list(
  ink              = "#231F20",  # preto dos textos e eixos (medido; manual: preto 100%)
  grid             = "#C7C8CA",  # grade (medido; manual: preto 25%)
  axis_linewidth   = 0.5,        # pt - eixos, fechamento e hastes (manual)
  grid_linewidth   = 0.5,        # pt - linhas de grade (manual)
  tick_length      = 2,          # mm - hastes (manual)
  tick_gap         = 1,          # mm - entre a haste e o dado (manual)
  axis_title_gap   = 4,          # mm - entre o dado e o titulo do eixo (manual)
  text_size        = 7,          # pt - eixos, legendas e textos externos (manual)
  label_size       = 6,          # pt - dados internos (manual)
  linewidth        = 1.5,        # pt - linhas das series (manual)
  dash             = c(2, 2),    # pt - traco e espaco da linha tracejada (manual)
  point_size       = 2,          # mm - diametro do marcador (manual: amostra de 2 mm)
  point_shape      = 16,         # circulo cheio (medido; decisao de 14/12/2026)
  legend_key       = 2,          # mm - amostra quadrada da legenda (manual)
  legend_line      = 4,          # mm - largura da amostra de linha (manual)
  legend_text_gap  = 1,          # mm - entre a amostra e o texto (manual)
  legend_gap_h     = 4,          # mm - entre itens, na horizontal (manual)
  legend_gap_v     = 2           # mm - entre itens, na vertical (manual)
)

# O que muda de uma publicacao para outra (tudo medido).
# `palette`: cores na ordem em que aparecem nas legendas.
# `sequential`: ancoras de uma rampa do escuro para o claro.
# `highlight`: cor da categoria em destaque. Escolha do pacote, dentro da paleta do
#   estilo, com contraste suficiente em relacao a primeira cor (nao e medida).
# `width`: largura da ilustracao, em mm.
# `height`: altura padrao da imagem, em mm = mediana da altura da area do grafico
#   nas publicacoes (55, 48 e 47 mm) + 15 mm para rotulos do eixo e legenda.
# `title`: corpos (pt) e cores do bloco de titulo e do rodape.
.ipea_styles <- list(
  ipea = list(
    name  = "ipea",
    label = "Generic Ipea style (what is common to all publications)",
    palette    = c("#02377C", "#0073AE", "#00B0DE", "#ADCDEC", "#231F20", "#717375", "#BABCBE"),
    sequential = c("#02377C", "#0073AE", "#00B0DE", "#87CDEC", "#C9E3F0"),
    highlight = "#00B0DE",
    width = 164, height = 70,
    title = list(label_size = 10, label_colour = "#231F20", title_size = 9,
                 title_colour = "#231F20", unit_size = 9, caption_size = 7)
  ),
  td = list(
    name  = "td",
    label = "Texto para Discussao",
    palette    = c("#02377C", "#0073AE", "#00B0DE", "#ADCDEC", "#231F20", "#717375", "#BABCBE"),
    sequential = c("#02377C", "#0073AE", "#00B0DE", "#87CDEC", "#C9E3F0"),
    highlight = "#00B0DE",
    width = 164, height = 70,
    title = list(label_size = 12, label_colour = "#2C55AE", title_size = 12,
                 title_colour = "#404041", unit_size = 12, caption_size = 10)
  ),
  nt = list(
    name  = "nt",
    label = "Nota Tecnica",
    palette    = c("#4A001F", "#782368", "#A54A8C", "#FAD5E5", "#5C56A5", "#868AC3"),
    sequential = c("#4A001F", "#782368", "#A54A8C", "#FAD5E5"),
    highlight = "#A54A8C",
    width = 164, height = 65,
    title = list(label_size = 13, label_colour = "#740A43", title_size = 11,
                 title_colour = "#231F20", unit_size = 11, caption_size = 8)
  ),
  livro = list(
    name  = "livro",
    label = "Livros e relatorios",
    palette    = c("#005B7F", "#0097C1", "#ABD3E2", "#224B21", "#71BF44", "#B7CD2C", "#F5822A", "#FFC20D"),
    sequential = c("#005B7F", "#0097C1", "#ABD3E2"),
    highlight = "#0097C1",
    width = 124, height = 60,
    title = list(label_size = 10, label_colour = "#231F20", title_size = 9,
                 title_colour = "#231F20", unit_size = 9, caption_size = 7)
  ),
  # Relatorios: mesma paleta dos livros, em pagina mais larga. Das 259 figuras de
  # relatorios do levantamento, 146 (29 publicacoes) tem entre 143 e 145 mm;
  # outras 88 seguem um projeto grafico proprio, de 164 mm e outra paleta.
  relatorio = list(
    name  = "relatorio",
    label = "Relatorios",
    palette    = c("#005B7F", "#0097C1", "#ABD3E2", "#224B21", "#71BF44", "#B7CD2C", "#F5822A", "#FFC20D"),
    sequential = c("#005B7F", "#0097C1", "#ABD3E2"),
    highlight = "#0097C1",
    width = 144, height = 70,
    title = list(label_size = 9, label_colour = "#231F20", title_size = 9,
                 title_colour = "#231F20", unit_size = 9, caption_size = 7)
  )
)

#' Ipea editorial styles
#'
#' @description
#' `ipea_style()` returns the full specification of an Ipea editorial style:
#' colours, line widths, text sizes and the size of the figure. The other
#' functions of the package (`theme_ipea()`, the colour scales, `save_ipea()`)
#' read their defaults from it.
#'
#' `ipea_styles()` lists the names of the available styles.
#'
#' @details
#' Almost everything is the same in every Ipea publication and comes from the
#' Ipea Editorial Manual: 7 pt text on axes and legends, 6 pt data labels,
#' 0.5 pt axes and grid lines, 2 mm ticks, 1.5 pt lines, 2 mm legend keys.
#' What changes from one publication to another was identified in 2,830 charts
#' published between 2024 and 2026: the colour palette, the width of the figure
#' and the fonts of the title block.
#'
#' \describe{
#'   \item{`"ipea"`}{The default. A generic style with what is common to all
#'     publications, the blue palette and a width of 164 mm.}
#'   \item{`"td"`}{*Texto para Discussao*: blue palette, 164 mm.}
#'   \item{`"nt"`}{*Nota Tecnica*: wine and purple palette, 164 mm.}
#'   \item{`"livro"`}{Books: blue and green palette, 124 mm. Books vary more
#'     than the other series, since each graphic project may bring its own
#'     palette; this is the most frequent one.}
#'   \item{`"relatorio"`}{Reports: the palette of the books, 144 mm. Some
#'     reports follow a graphic project of their own, 164 mm wide and with
#'     another palette; for those, use `"ipea"` and choose the colours.}
#' }
#'
#' @param style Name of the style: `"ipea"` (default), `"td"`, `"nt"`,
#'   `"livro"` or `"relatorio"`. An object returned by `ipea_style()` is also
#'   accepted.
#'
#' @return `ipea_style()` returns a list of class `ipea_style`.
#'   `ipea_styles()` returns a character vector.
#' @export
#' @examples
#' ipea_styles()
#'
#' ipea_style("td")
#'
#' # width and default height of the figure, in mm
#' ipea_style("livro")$width
#' ipea_style("livro")$height
ipea_style <- function(style = "ipea") {
  if (inherits(style, "ipea_style")) {
    return(style)
  }
  if (!is.character(style) || length(style) != 1L || is.na(style)) {
    stop("`style` must be a single string. Available styles: ",
         paste0('"', names(.ipea_styles), '"', collapse = ", "), ".", call. = FALSE)
  }
  key <- tolower(style)
  if (!key %in% names(.ipea_styles)) {
    stop('Unknown style "', style, '". Available styles: ',
         paste0('"', names(.ipea_styles), '"', collapse = ", "), ".", call. = FALSE)
  }
  structure(c(.ipea_styles[[key]], .ipea_base), class = "ipea_style")
}

#' @rdname ipea_style
#' @export
ipea_styles <- function() {
  names(.ipea_styles)
}

#' @export
print.ipea_style <- function(x, ...) {
  cat("<ipea_style> ", x$name, " - ", x$label, "\n", sep = "")
  cat("  palette:    ", paste(x$palette, collapse = " "), "\n", sep = "")
  cat("  sequential: ", paste(x$sequential, collapse = " "), "\n", sep = "")
  cat("  size:       ", x$width, " x ", x$height, " mm (width x default height)\n", sep = "")
  cat("  text:       ", x$text_size, " pt (axes and legend), ", x$label_size, " pt (data labels)\n", sep = "")
  cat("  lines:      ", x$linewidth, " pt (series), ", x$axis_linewidth, " pt (axes and grid)\n", sep = "")
  cat("  markers:    ", x$point_size, " mm circles\n", sep = "")
  invisible(x)
}
