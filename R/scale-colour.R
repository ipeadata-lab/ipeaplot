#' Ipea colour and fill scales
#'
#' @description
#' Colour and fill scales with the palettes of the Ipea editorial styles.
#'
#' * `scale_colour_ipea_d()` and `scale_fill_ipea_d()`: discrete data. With
#'   `type = "qualitative"` (default) they use the fixed colours of the style,
#'   in the order of the publications; with `type = "sequential"` they use a
#'   ramp from dark to light, for ordered categories.
#' * `scale_colour_ipea_c()` and `scale_fill_ipea_c()`: continuous data, with a
#'   gradient from the lightest (low values) to the darkest tone (high values).
#' * `scale_colour_ipea()` and `scale_fill_ipea()` are the discrete versions.
#'
#' `theme_ipea()` already makes the palettes of the style the default of the
#' plot, so these scales are only needed to change the style, the type or the
#' direction of the palette, or to format the numbers of a continuous legend.
#'
#' @inheritParams ipea_colors
#' @param ... Other arguments passed on to [ggplot2::discrete_scale()] (discrete
#'   scales) or [ggplot2::scale_colour_gradientn()] (continuous scales), such as
#'   `name`, `labels`, `breaks` or `limits`.
#' @param decimal.mark Decimal separator of the legend of continuous scales:
#'   `","` or `"."`. The default, `NULL`, follows the language. Ignored when
#'   `labels` is given.
#' @param lang Language of the number format of continuous scales: `"pt"`,
#'   `"en"` or `"es"`. The default, `NULL`, uses the language of the session,
#'   set with [ipea_lang()].
#' @param labels Labels of the legend of continuous scales. The default,
#'   `NULL`, uses [label_ipea()].
#' @param aesthetics The aesthetics the scale applies to.
#'
#' @return A 'ggplot2' scale.
#' @export
#' @examples
#' library(ggplot2)
#'
#' ggplot(mpg, aes(displ, hwy, colour = drv)) +
#'   geom_point() +
#'   scale_colour_ipea_d("nt")
#'
#' ggplot(mpg, aes(class, fill = drv)) +
#'   geom_bar() +
#'   scale_fill_ipea_d("livro")
#'
#' ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
#'   geom_raster() +
#'   scale_fill_ipea_c()
scale_colour_ipea_d <- function(style = "ipea", type = c("qualitative", "sequential"),
                                reverse = FALSE, ..., aesthetics = "colour") {
  type <- match.arg(type)
  ggplot2::discrete_scale(aesthetics = aesthetics,
                          palette = ipea_pal(style, type = type, reverse = reverse), ...)
}

#' @rdname scale_colour_ipea_d
#' @export
scale_fill_ipea_d <- function(style = "ipea", type = c("qualitative", "sequential"),
                              reverse = FALSE, ..., aesthetics = "fill") {
  type <- match.arg(type)
  ggplot2::discrete_scale(aesthetics = aesthetics,
                          palette = ipea_pal(style, type = type, reverse = reverse), ...)
}

#' @rdname scale_colour_ipea_d
#' @export
scale_colour_ipea_c <- function(style = "ipea", reverse = FALSE, ..., decimal.mark = NULL,
                                labels = NULL, aesthetics = "colour", lang = NULL) {
  # valores baixos em tom claro, valores altos em tom escuro
  cores <- ipea_colors(style, type = "sequential", reverse = !reverse)
  ggplot2::scale_colour_gradientn(colours = cores, ...,
                                  labels = labels %||% label_ipea(decimal.mark = decimal.mark, lang = lang),
                                  aesthetics = aesthetics)
}

#' @rdname scale_colour_ipea_d
#' @export
scale_fill_ipea_c <- function(style = "ipea", reverse = FALSE, ..., decimal.mark = NULL,
                              labels = NULL, aesthetics = "fill", lang = NULL) {
  cores <- ipea_colors(style, type = "sequential", reverse = !reverse)
  ggplot2::scale_fill_gradientn(colours = cores, ...,
                                labels = labels %||% label_ipea(decimal.mark = decimal.mark, lang = lang),
                                aesthetics = aesthetics)
}

#' @rdname scale_colour_ipea_d
#' @export
scale_colour_ipea <- scale_colour_ipea_d

#' @rdname scale_colour_ipea_d
#' @export
scale_fill_ipea <- scale_fill_ipea_d

#' @rdname scale_colour_ipea_d
#' @usage NULL
#' @export
scale_color_ipea <- scale_colour_ipea_d

#' @rdname scale_colour_ipea_d
#' @usage NULL
#' @export
scale_color_ipea_d <- scale_colour_ipea_d

#' @rdname scale_colour_ipea_d
#' @usage NULL
#' @export
scale_color_ipea_c <- scale_colour_ipea_c
