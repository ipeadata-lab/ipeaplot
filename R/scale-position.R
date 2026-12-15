#' Continuous axes in the Ipea standard
#'
#' @description
#' `scale_x_ipea_continuous()` and `scale_y_ipea_continuous()` are
#' [ggplot2::scale_x_continuous()] and [ggplot2::scale_y_continuous()] with the
#' number format of Ipea publications: a dot separates thousands and a comma
#' separates decimals (the opposite in English, see [ipea_lang()]). Every other
#' argument works as in 'ggplot2', including `limits`, `breaks`, `transform`
#' and `sec.axis`.
#'
#' @details
#' In bar, area and histogram charts the shapes must sit on the axis line. Use
#' `flush = TRUE` on the axis of the values: the lower end of the axis is not
#' expanded and the upper end gets 10% of room, or none when the upper limit is
#' given in `limits`. Do not use it when the data have
#' negative values.
#'
#' @param ... Arguments passed on to [ggplot2::scale_x_continuous()] or
#'   [ggplot2::scale_y_continuous()].
#' @param flush If `TRUE`, removes the gap between the lower end of the axis and
#'   the data, for bars and other filled shapes. The upper end gets 10% of
#'   room, unless the upper limit is given in `limits`: then the axis ends
#'   exactly at the limit, as in the publications. Ignored when `expand` is
#'   given.
#' @param decimal.mark Decimal separator: `","` or `"."`. The default, `NULL`,
#'   follows the language. Ignored when `labels` is given.
#' @inheritParams label_ipea
#' @param labels Labels of the axis. The default, `NULL`, uses
#'   [label_ipea()].
#' @param expand Expansion of the axis, as in 'ggplot2'. The default, `NULL`,
#'   uses the 'ggplot2' default, or the value set by `flush`.
#'
#' @return A 'ggplot2' scale.
#' @export
#' @examples
#' library(ggplot2)
#'
#' df <- data.frame(uf = c("AC", "BA", "CE"), valor = c(12500, 33100, 21700))
#'
#' ggplot(df, aes(uf, valor)) +
#'   geom_col() +
#'   scale_y_ipea_continuous(flush = TRUE) +
#'   theme_ipea()
scale_x_ipea_continuous <- function(..., flush = FALSE, decimal.mark = NULL,
                                    labels = NULL, expand = NULL, lang = NULL) {
  limites <- list(...)$limits
  ggplot2::scale_x_continuous(
    ...,
    labels = labels %||% label_ipea(decimal.mark = decimal.mark, lang = lang),
    expand = expand %||% ipea_expand(flush, limites)
  )
}

#' @rdname scale_x_ipea_continuous
#' @export
scale_y_ipea_continuous <- function(..., flush = FALSE, decimal.mark = NULL,
                                    labels = NULL, expand = NULL, lang = NULL) {
  limites <- list(...)$limits
  ggplot2::scale_y_continuous(
    ...,
    labels = labels %||% label_ipea(decimal.mark = decimal.mark, lang = lang),
    expand = expand %||% ipea_expand(flush, limites)
  )
}

# Expansao do eixo. Com `flush`, a base encosta no eixo. A ponta superior ganha
# 10% de folga (espaco para o rotulo de dados da barra mais alta ou mais
# longa), salvo quando o usuario informou o limite superior: nas
# publicacoes, a moldura termina exatamente no limite.
ipea_expand <- function(flush, limits = NULL) {
  if (!isTRUE(flush) && !isFALSE(flush)) {
    stop("`flush` must be TRUE or FALSE.", call. = FALSE)
  }
  if (!flush) return(ggplot2::waiver())
  tem_limite <- is.numeric(limits) && length(limits) == 2L && !is.na(limits[2])
  ggplot2::expansion(mult = c(0, if (tem_limite) 0 else 0.10))
}

#' Category axes in the Ipea standard
#'
#' @description
#' `scale_x_ipea_discrete()` and `scale_y_ipea_discrete()` are
#' [ggplot2::scale_x_discrete()] and [ggplot2::scale_y_discrete()] with the
#' ticks placed as the Ipea Editorial Manual asks.
#'
#' * `ticks = "between"` (default): the ticks are drawn between the categories
#'   and each label is centred between two ticks. This is the standard for bar
#'   charts.
#' * `ticks = "center"`: one tick points to each category, with the label
#'   centred on it. This is the standard for lines and points.
#'
#' @param ... Arguments passed on to [ggplot2::scale_x_discrete()] or
#'   [ggplot2::scale_y_discrete()], such as `labels` or `limits`.
#' @param ticks `"between"` (default) or `"center"`.
#' @param angle Angle of the labels, in degrees. The default, `NULL`, keeps
#'   them horizontal. Ipea publications use `90` for long labels.
#'
#' @return A 'ggplot2' scale.
#' @export
#' @examples
#' library(ggplot2)
#'
#' df <- data.frame(uf = c("AC", "BA", "CE"), valor = c(12500, 33100, 21700))
#'
#' ggplot(df, aes(uf, valor)) +
#'   geom_col() +
#'   scale_x_ipea_discrete() +
#'   scale_y_ipea_continuous(flush = TRUE) +
#'   theme_ipea()
scale_x_ipea_discrete <- function(..., ticks = c("between", "center"), angle = NULL) {
  ticks <- match.arg(ticks)
  if (ticks == "center") {
    return(ggplot2::scale_x_discrete(..., guide = ggplot2::guide_axis(angle = angle)))
  }
  ggplot2::scale_x_discrete(..., minor_breaks = ipea_between_breaks,
                            guide = ipea_guide_between(angle))
}

#' @rdname scale_x_ipea_discrete
#' @export
scale_y_ipea_discrete <- function(..., ticks = c("between", "center"), angle = NULL) {
  ticks <- match.arg(ticks)
  if (ticks == "center") {
    return(ggplot2::scale_y_discrete(..., guide = ggplot2::guide_axis(angle = angle)))
  }
  ggplot2::scale_y_discrete(..., minor_breaks = ipea_between_breaks,
                            guide = ipea_guide_between(angle))
}

# Posicoes das hastes entre as categorias: 0,5; 1,5; ...; n + 0,5.
# Recebe os limites continuos do eixo (por exemplo 0,4 e 3,6 para tres categorias).
ipea_between_breaks <- function(limits) {
  if (length(limits) < 2 || anyNA(limits)) return(numeric(0))
  seq(ceiling(limits[1]) - 0.5, floor(limits[2]) + 0.5, by = 1)
}

# Guia de eixo que esconde as hastes do centro das categorias e desenha as
# hastes "menores", posicionadas entre elas, com a espessura e o comprimento
# do padrao (0,5 pt e 2 mm, iguais em todos os estilos).
ipea_guide_between <- function(angle = NULL) {
  haste <- ggplot2::element_line(colour = .ipea_base$ink,
                                 linewidth = ipea_linewidth(.ipea_base$axis_linewidth),
                                 linetype = "solid", lineend = "butt")
  ggplot2::guide_axis(
    angle = angle,
    minor.ticks = TRUE,
    theme = ggplot2::theme(
      axis.ticks = ggplot2::element_blank(),
      axis.minor.ticks.x.bottom = haste, axis.minor.ticks.x.top = haste,
      axis.minor.ticks.y.left = haste, axis.minor.ticks.y.right = haste,
      axis.minor.ticks.length = grid::unit(.ipea_base$tick_length, "mm")
    )
  )
}
