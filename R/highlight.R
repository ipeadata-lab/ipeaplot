# Escala discreta que pinta as categorias em destaque de uma cor e todas as
# outras de outra. O mapeamento e feito pelo valor da categoria, e nao pela
# posicao na paleta.
ScaleIpeaHighlight <- ggplot2::ggproto(
  "ScaleIpeaHighlight", ggplot2::ScaleDiscrete,
  highlight = "TRUE",
  cores = c("#02377C", "#00B0DE"),
  map = function(self, x, limits = self$get_limits()) {
    saida <- ifelse(as.character(x) %in% self$highlight, self$cores[2], self$cores[1])
    saida[is.na(x)] <- self$na.value
    saida
  }
)

ipea_highlight_scale <- function(aesthetics, highlight, style, base, colour, ...) {
  s <- ipea_style(style)
  if (!is.atomic(highlight) || length(highlight) == 0 || anyNA(highlight)) {
    stop("`highlight` must be a vector with the categories to highlight.", call. = FALSE)
  }
  cores <- c(base %||% s$palette[1], colour %||% s$highlight)
  escala <- ggplot2::discrete_scale(
    aesthetics = aesthetics, palette = function(n) rep(cores[1], n),
    ..., super = ScaleIpeaHighlight
  )
  escala$highlight <- as.character(highlight)
  escala$cores <- cores
  escala
}

#' Highlight one or more categories
#'
#' @description
#' `scale_fill_ipea_highlight()` and `scale_colour_ipea_highlight()` draw the
#' highlighted categories in one colour and all the others in another. It is
#' the way Ipea publications call attention to one bar, such as Brazil among
#' other countries.
#'
#' There are two ways to say what is highlighted:
#'
#' * map the category and name the highlighted ones:
#'   `aes(fill = pais)` with `highlight = "Brasil"`;
#' * map a logical expression and keep the default `highlight = TRUE`:
#'   `aes(fill = pais == "Brasil")`.
#'
#' @details
#' The base colour is the first colour of the palette of the style. The
#' highlight colour comes from the same palette: light blue for `"ipea"` and
#' `"td"`, pink for `"nt"`, and the second blue of the palette for `"livro"`
#' and `"relatorio"`, as in the reports with a highlighted bar. Both can be
#' changed with `base` and `colour`.
#'
#' The legend is hidden by default, since the highlighted category is already
#' identified on the axis. Use `guide = "legend"` to show it.
#'
#' @inheritParams ipea_style
#' @param highlight Categories to highlight. The default, `TRUE`, is meant for
#'   a logical mapping.
#' @param base Colour of the categories that are not highlighted. The default,
#'   `NULL`, uses the first colour of the palette.
#' @param colour,color Colour of the highlighted categories. The default,
#'   `NULL`, uses the highlight colour of the style.
#' @param guide Legend of the scale. The default is `"none"`.
#' @param ... Other arguments passed on to [ggplot2::discrete_scale()].
#'
#' @return A 'ggplot2' scale.
#' @export
#' @examples
#' library(ggplot2)
#'
#' df <- data.frame(
#'   pais  = c("Chile", "Brasil", "Peru", "Uruguai"),
#'   valor = c(31, 24, 18, 35)
#' )
#'
#' ggplot(df, aes(reorder(pais, -valor), valor, fill = pais)) +
#'   geom_col() +
#'   scale_fill_ipea_highlight("Brasil") +
#'   scale_x_ipea_discrete() +
#'   scale_y_ipea_continuous(flush = TRUE) +
#'   labs(x = NULL, y = NULL) +
#'   theme_ipea()
#'
#' # the same with a logical mapping
#' ggplot(df, aes(pais, valor, fill = pais == "Brasil")) +
#'   geom_col() +
#'   scale_fill_ipea_highlight() +
#'   theme_ipea("nt")
scale_fill_ipea_highlight <- function(highlight = TRUE, style = "ipea", base = NULL,
                                      colour = NULL, color = NULL, guide = "none", ...) {
  ipea_highlight_scale("fill", highlight, style, base, colour %||% color, guide = guide, ...)
}

#' @rdname scale_fill_ipea_highlight
#' @export
scale_colour_ipea_highlight <- function(highlight = TRUE, style = "ipea", base = NULL,
                                        colour = NULL, color = NULL, guide = "none", ...) {
  ipea_highlight_scale("colour", highlight, style, base, colour %||% color, guide = guide, ...)
}

#' @rdname scale_fill_ipea_highlight
#' @usage NULL
#' @export
scale_color_ipea_highlight <- scale_colour_ipea_highlight
