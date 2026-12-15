#' @rdname geom_text_ipea
#' @format NULL
#' @usage NULL
#' @export
GeomTextIpea <- ggplot2::ggproto(
  "GeomTextIpea", ggplot2::GeomText,
  optional_aes = c("fill"),
  extra_params = c("na.rm", "accuracy", "decimal.mark"),

  # rotulos numericos sao escritos no formato do Ipea
  setup_data = function(data, params) {
    if (is.numeric(data$label)) {
      formatar <- label_ipea(decimal.mark = params$decimal.mark,
                             accuracy = params$accuracy, year = FALSE)
      data$label <- formatar(data$label)
    }
    data
  },

  # dentro das barras, a cor do texto contrasta com o preenchimento
  draw_panel = function(data, panel_params, coord, parse = FALSE, na.rm = FALSE,
                        check_overlap = FALSE, size.unit = "mm", contrast = FALSE) {
    if (isTRUE(contrast)) {
      data$colour <- if (is.null(data$fill)) "white" else ipea_contrast_color(data$fill)
    }
    texto <- ggplot2::GeomText$draw_panel(data, panel_params, coord, parse = parse, na.rm = na.rm,
                                          check_overlap = check_overlap, size.unit = size.unit)
    # Os rotulos nao sao cortados pela area de plotagem: o da barra mais alta
    # (ou mais longa) costuma passar um pouco do limite, como em parte das
    # publicacoes, e cortado ficaria ilegivel.
    grid::gTree(children = grid::gList(texto), vp = grid::viewport(clip = "off"),
                name = "ipea_text")
  }
)

#' Data labels in the Ipea standard
#'
#' @description
#' `geom_text_ipea()` writes the values of the data on the plot, as in many of
#' the bar charts published by Ipea. It works as
#' [ggplot2::geom_text()], with the following differences:
#'
#' * a numeric `label` is formatted with [label_ipea()]: a dot for thousands
#'   and a comma for decimals;
#' * `where` places the label above the bar or point, to its right (horizontal
#'   bars) or inside the bar;
#' * inside the bars, the text is white on dark fills and black on light ones.
#'
#' The size (6 pt), the font and the colour of the text come from
#' [theme_ipea()].
#'
#' @details
#' The label of the tallest (or longest) bar needs about 2.5 mm above the bar,
#' or the width of the text to its right. `flush = TRUE` in
#' [scale_y_ipea_continuous()] and [scale_x_ipea_continuous()] leaves 10% of
#' room at the upper end of the axis, which is enough in most charts. When the
#' upper limit is given in `limits`, the axis ends at the limit: choose a limit
#' that leaves room for the label.
#'
#' The labels are not clipped by the plotting area. If the room is not enough,
#' the label runs over the frame instead of being cut.
#'
#' With grouped or stacked bars the labels need the same `position` as the
#' bars: `position_dodge(width = 0.9)` for bars side by side,
#' `position_stack(vjust = 0.5)` for the middle of stacked bars.
#'
#' The colour of the labels inside the bars follows the `fill` aesthetic of
#' the plot. When `fill` is not mapped, the bars are drawn in the first colour
#' of the palette, which is dark in every style, and the labels are white. A
#' `colour` given in the call always wins.
#'
#' @inheritParams ggplot2::geom_text
#' @param where Position of the label: `"above"` (default), `"right"` or
#'   `"inside"`. It sets `vjust` and `hjust`; values given in `...` win.
#' @param accuracy Number to round numeric labels to: `1` for whole numbers,
#'   `0.1` for one decimal place. See [label_ipea()].
#' @param decimal.mark Decimal separator of numeric labels: `","` or `"."`.
#'   The default, `NULL`, follows the language.
#' @param lang Language of the number format: `"pt"`, `"en"` or `"es"`. The
#'   default, `NULL`, uses the language of the session, set with
#'   [ipea_lang()].
#' @param ... Other arguments passed on to the layer, such as `colour`,
#'   `size`, `vjust`, `hjust` or `angle`.
#'
#' @return A 'ggplot2' layer.
#' @export
#' @examples
#' library(ggplot2)
#'
#' df <- data.frame(uf = c("AC", "BA", "CE"), valor = c(12500, 33100, 21700))
#'
#' ggplot(df, aes(uf, valor)) +
#'   geom_col() +
#'   geom_text_ipea(aes(label = valor)) +
#'   scale_x_ipea_discrete() +
#'   scale_y_ipea_continuous(flush = TRUE) +
#'   theme_ipea()
#'
#' # inside the bars, with one decimal place
#' ggplot(df, aes(uf, valor / 1000)) +
#'   geom_col() +
#'   geom_text_ipea(aes(label = valor / 1000), where = "inside", accuracy = 0.1) +
#'   theme_ipea("nt")
geom_text_ipea <- function(mapping = NULL, data = NULL, stat = "identity",
                           position = "identity", ...,
                           where = c("above", "right", "inside"),
                           accuracy = NULL, decimal.mark = NULL, lang = NULL,
                           na.rm = FALSE, show.legend = FALSE, inherit.aes = TRUE) {
  where <- match.arg(where)
  # o separador fica decidido aqui, na criacao da camada
  decimal.mark <- ipea_resolve_decimal(decimal.mark, lang)
  extras <- list(...)
  # alinhamento conforme a posicao; o que o usuario informar prevalece
  alinhamento <- switch(
    where,
    above = list(vjust = -0.6, hjust = 0.5),
    right = list(vjust = 0.5, hjust = -0.25),
    inside = list(vjust = 0.5, hjust = 0.5)
  )
  for (nome in names(alinhamento)) {
    if (is.null(extras[[nome]]) && !nome %in% names(mapping)) extras[[nome]] <- alinhamento[[nome]]
  }
  # cor de contraste so dentro das barras, e so se o usuario nao escolheu a cor
  cor_informada <- any(c("colour", "color") %in% c(names(extras), names(mapping)))
  contraste <- where == "inside" && !cor_informada

  ggplot2::layer(
    data = data, mapping = mapping, stat = stat, geom = GeomTextIpea,
    position = position, show.legend = show.legend, inherit.aes = inherit.aes,
    params = c(list(na.rm = na.rm, accuracy = accuracy, decimal.mark = decimal.mark,
                    contrast = contraste), extras)
  )
}
