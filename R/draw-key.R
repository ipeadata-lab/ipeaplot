#' Legend key for lines in the Ipea standard
#'
#' @description
#' The Ipea Editorial Manual asks for a line sample 4 mm wide in the legend,
#' while the keys of bars and points are 2 mm squares. `draw_key_ipea_line()`
#' draws the line sample with that width. Use it in the `key_glyph` argument of
#' the line layer.
#'
#' @param data,params,size Arguments supplied by 'ggplot2' to key drawing
#'   functions. See [ggplot2::draw_key].
#'
#' @return A grid grob.
#' @export
#' @examples
#' library(ggplot2)
#'
#' ggplot(economics_long[economics_long$variable %in% c("psavert", "uempmed"), ],
#'        aes(date, value, colour = variable)) +
#'   geom_line(key_glyph = draw_key_ipea_line) +
#'   theme_ipea()
draw_key_ipea_line <- function(data, params, size) {
  # draw_key_path() desenha o traco em 80% da largura da chave; aqui ele
  # ocupa a largura inteira, para a amostra ter os 4 mm do Manual
  grob <- grid::segmentsGrob(
    x0 = 0, y0 = 0.5, x1 = 1, y1 = 0.5,
    gp = grid::gpar(
      col = scales::alpha(data$colour %||% .ipea_base$ink, data$alpha %||% NA),
      lwd = (data$linewidth %||% ipea_linewidth(.ipea_base$linewidth)) * ggplot2::.pt,
      lty = data$linetype %||% 1,
      lineend = "butt"
    )
  )
  attr(grob, "width") <- .ipea_base$legend_line / 10   # em cm
  attr(grob, "height") <- .ipea_base$legend_key / 10
  grob
}
