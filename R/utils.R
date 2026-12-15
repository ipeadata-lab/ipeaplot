#' Convert the units of the Editorial Manual to 'ggplot2' units
#'
#' @description
#' The Ipea Editorial Manual gives line widths and text sizes in points and the
#' diameter of the markers in millimetres. 'ggplot2' uses other units: a
#' `linewidth` of 1 draws a line of about 2.13 pt, the `size` of a text layer is
#' in millimetres, and the `size` of a point is not its diameter. These
#' functions do the conversion, so that layers that are not part of the package
#' (a reference line, an annotation, an error bar) can be written in the units
#' of the Manual.
#'
#' * `ipea_linewidth()`: width in points to the `linewidth` of lines, segments
#'   and outlines.
#' * `ipea_fontsize()`: size in points to the `size` of [ggplot2::geom_text()],
#'   [ggplot2::geom_label()] and `annotate("text")`.
#' * `ipea_pointsize()`: diameter in millimetres to the `size` of
#'   [ggplot2::geom_point()].
#'
#' The layers of the package ([geom_line_ipea()], [geom_point_ipea()],
#' [geom_text_ipea()]) and [theme_ipea()] already use the sizes of the style;
#' these functions are only needed for other layers or other sizes.
#'
#' @param pt Size in points. A numeric vector.
#' @param mm Diameter in millimetres. A numeric vector.
#' @param stroke Width of the outline of the marker, in `linewidth` units.
#'   The default is the 0.5 pt outline that [theme_ipea()] sets.
#'
#' @details
#' `ipea_pointsize()` gives the diameter of the filled circle (shape 16, the
#' marker of the styles) and of the other filled shapes without a separate
#' outline. Text sizes in `theme()` are already in points and need no
#' conversion.
#'
#' @return A numeric vector, to be used as `linewidth` or `size`.
#'
#' @examples
#' library(ggplot2)
#'
#' ipea_linewidth(0.75)
#' ipea_fontsize(7)
#' ipea_pointsize(2)
#'
#' # a 0.75 pt reference line and a 7 pt annotation
#' ggplot(mtcars, aes(wt, mpg)) +
#'   geom_point_ipea() +
#'   geom_vline(xintercept = 3.2, linewidth = ipea_linewidth(0.75)) +
#'   annotate("text", x = 3.3, y = 32, label = "Mean", hjust = 0,
#'            size = ipea_fontsize(7)) +
#'   theme_ipea()
#' @name ipea_units
NULL

# O motor grafico do R trata 1 unidade de `lwd` como 1/96 de polegada, e o
# ggplot2 multiplica `linewidth` por `.pt`. Logo: pt = linewidth * .pt * 72 / 96.
# Conferido no SVG gerado pelo svglite (ver tests/testthat/test-theme.R).
#' @rdname ipea_units
#' @export
ipea_linewidth <- function(pt) {
  ipea_check_number(pt, "pt")
  pt / (ggplot2::.pt * 72 / 96)
}

#' @rdname ipea_units
#' @export
ipea_fontsize <- function(pt) {
  ipea_check_number(pt, "pt")
  pt / ggplot2::.pt
}

# O ggplot2 calcula o corpo do simbolo como size * .pt + stroke * .stroke / 2, e o
# R desenha o circulo cheio com diametro igual a 0,75 desse corpo. O contorno
# (`stroke`) vem da espessura de borda do tema (0,5 pt).
# Conferido no SVG gerado pelo svglite (ver tests/testthat/test-theme.R).
#' @rdname ipea_units
#' @export
ipea_pointsize <- function(mm, stroke = ipea_linewidth(0.5)) {
  ipea_check_number(mm, "mm")
  ipea_check_number(stroke, "stroke")
  corpo <- (mm * 72 / 25.4) / 0.75
  (corpo - stroke * ggplot2::.stroke / 2) / ggplot2::.pt
}

ipea_check_number <- function(x, nome) {
  if (!is.numeric(x) || any(x < 0, na.rm = TRUE)) {
    stop("`", nome, "` must be a numeric vector of non-negative values.", call. = FALSE)
  }
  invisible(x)
}

`%||%` <- function(a, b) if (is.null(a)) b else a
