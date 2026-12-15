utils::globalVariables("accent")

# Cor padrao: a primeira cor da paleta do estilo, que o tema guarda como `accent`.
.ipea_accent <- ggplot2::aes(colour = from_theme(accent))$colour

ipea_default_aes <- function(geom) {
  padrao <- geom$default_aes
  padrao$colour <- .ipea_accent
  padrao
}

#' @rdname geom_line_ipea
#' @format NULL
#' @usage NULL
#' @export
GeomLineIpea <- ggplot2::ggproto(
  "GeomLineIpea", ggplot2::GeomLine,
  default_aes = ipea_default_aes(ggplot2::GeomLine),
  draw_key = draw_key_ipea_line
)

#' @rdname geom_line_ipea
#' @format NULL
#' @usage NULL
#' @export
GeomPointIpea <- ggplot2::ggproto(
  "GeomPointIpea", ggplot2::GeomPoint,
  default_aes = ipea_default_aes(ggplot2::GeomPoint)
)

#' Lines and points in the Ipea standard
#'
#' @description
#' `geom_line_ipea()` and `geom_point_ipea()` work as [ggplot2::geom_line()]
#' and [ggplot2::geom_point()], with two differences that a theme cannot
#' provide:
#'
#' * without a mapped colour, the line or the points are drawn in the first
#'   colour of the palette of the style, instead of black;
#' * the legend of `geom_line_ipea()` shows a line sample 4 mm wide, as the
#'   Ipea Editorial Manual asks.
#'
#' The line width (1.5 pt), the marker (a 2 mm circle) and the palette come
#' from [theme_ipea()].
#'
#' @inheritParams ggplot2::geom_line
#' @param ... Other arguments passed on to the layer, such as `colour`,
#'   `linewidth`, `linetype`, `size` or `shape`.
#'
#' @return A 'ggplot2' layer.
#' @importFrom ggplot2 from_theme
#' @export
#' @examples
#' library(ggplot2)
#'
#' # one series: first colour of the palette
#' ggplot(economics, aes(date, unemploy)) +
#'   geom_line_ipea() +
#'   scale_y_ipea_continuous() +
#'   theme_ipea()
#'
#' # several series, with markers
#' df <- data.frame(
#'   ano    = rep(2019:2023, 2),
#'   regiao = rep(c("Norte", "Sul"), each = 5),
#'   valor  = c(12, 13, 15, 14, 17, 20, 22, 21, 25, 27)
#' )
#' ggplot(df, aes(ano, valor, colour = regiao)) +
#'   geom_line_ipea() +
#'   geom_point_ipea() +
#'   theme_ipea("nt")
geom_line_ipea <- function(mapping = NULL, data = NULL, stat = "identity",
                           position = "identity", ..., na.rm = FALSE,
                           orientation = NA, show.legend = NA, inherit.aes = TRUE) {
  ggplot2::layer(
    data = data, mapping = mapping, stat = stat, geom = GeomLineIpea,
    position = position, show.legend = show.legend, inherit.aes = inherit.aes,
    params = list(na.rm = na.rm, orientation = orientation, ...)
  )
}

#' @rdname geom_line_ipea
#' @export
geom_point_ipea <- function(mapping = NULL, data = NULL, stat = "identity",
                            position = "identity", ..., na.rm = FALSE,
                            show.legend = NA, inherit.aes = TRUE) {
  ggplot2::layer(
    data = data, mapping = mapping, stat = stat, geom = GeomPointIpea,
    position = position, show.legend = show.legend, inherit.aes = inherit.aes,
    params = list(na.rm = na.rm, ...)
  )
}
