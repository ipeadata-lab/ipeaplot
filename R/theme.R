#' 'ggplot2' theme with the Ipea editorial standard
#'
#' @description
#' `theme_ipea()` is a complete 'ggplot2' theme. It sets everything that the
#' Ipea editorial standard defines for a chart, without changing the scales or
#' the layers of the plot:
#'
#' * **Text:** 7 pt on axes and legends, 6 pt in data labels, in the font
#'   family returned by [ipea_font()].
#' * **Lines:** 0.5 pt axes, closing lines and ticks; 0.5 pt grey grid lines;
#'   2 mm ticks.
#' * **Legend:** at the bottom, without title, with 2 mm keys.
#' * **Colours:** the palette of the style becomes the default palette of the
#'   plot, so no colour scale is needed.
#' * **Layers:** lines are drawn with 1.5 pt, points are 2 mm circles, bars
#'   are filled with the first colour of the palette and have no outline.
#'
#' @details
#' Because it only describes appearance, `theme_ipea()` can be added at any
#' point of the plot, and it never replaces a scale defined by the user.
#'
#' Three things that the standard asks for depend on the data and are therefore
#' set with scales, not with the theme:
#'
#' * number format of the axes: [scale_y_ipea_continuous()];
#' * bars sitting on the axis line: `scale_y_ipea_continuous(flush = TRUE)`;
#' * ticks between the categories of a bar chart: [scale_x_ipea_discrete()].
#'
#' In horizontal bar charts use `grid = "vertical"`.
#'
#' The defaults of the layers follow the theme: a line or a point without a
#' mapped colour is drawn in the ink colour (black), and bars, areas and other
#' filled shapes use the first colour of the palette. To draw a single line in
#' the first colour of the palette, use
#' `geom_line(colour = ipea_colors(n = 1))`.
#'
#' Line legends: the Editorial Manual asks for a 4 mm wide line sample. Use
#' `geom_line(key_glyph = draw_key_ipea_line)` to get it.
#'
#' @inheritParams ipea_style
#' @param frame Lines around the plotting area: `"full"` (default) draws the
#'   two axes and the closing lines, forming a complete frame; `"axes"` draws
#'   only the left and bottom axes; `"none"` draws no axis lines and no ticks.
#' @param grid Grid lines: `"horizontal"` (default), `"vertical"`, `"both"` or
#'   `"none"`.
#' @param legend_position Position of the legend: `"bottom"` (default),
#'   `"top"`, `"left"`, `"right"`, `"inside"` or `"none"`.
#' @param family Font family. The default, `NULL`, uses [ipea_font()].
#'
#' @return A complete 'ggplot2' theme.
#' @export
#' @examples
#' library(ggplot2)
#'
#' # the palette, the line width and the markers come from the theme
#' ggplot(economics_long[economics_long$variable %in% c("psavert", "uempmed"), ],
#'        aes(date, value, colour = variable)) +
#'   geom_line() +
#'   theme_ipea()
#'
#' # another style, without closing lines
#' ggplot(mpg, aes(class, fill = drv)) +
#'   geom_bar() +
#'   theme_ipea("nt", frame = "axes")
theme_ipea <- function(style = "ipea",
                       frame = c("full", "axes", "none"),
                       grid = c("horizontal", "vertical", "both", "none"),
                       legend_position = "bottom",
                       family = NULL) {
  s <- ipea_style(style)
  frame <- match.arg(frame)
  grid <- match.arg(grid)
  posicoes <- c("bottom", "top", "left", "right", "inside", "none")
  if (!is.character(legend_position) || length(legend_position) != 1L ||
      !legend_position %in% posicoes) {
    stop("`legend_position` must be one of: ",
         paste0('"', posicoes, '"', collapse = ", "), ".", call. = FALSE)
  }
  family <- family %||% ipea_font()
  if (!is.character(family) || length(family) != 1L || is.na(family)) {
    stop("`family` must be a single string.", call. = FALSE)
  }

  mm <- function(x) grid::unit(x, "mm")
  nada <- ggplot2::element_blank()
  linha_eixo <- ggplot2::element_line(colour = s$ink, linewidth = ipea_linewidth(s$axis_linewidth),
                                      linetype = "solid", lineend = "butt")
  linha_grade <- ggplot2::element_line(colour = s$grid, linewidth = ipea_linewidth(s$grid_linewidth),
                                       linetype = "solid", lineend = "butt")

  ggplot2::theme_bw(base_size = s$text_size, base_family = family,
                    ink = s$ink, paper = "white") +
    ggplot2::theme(
      text = ggplot2::element_text(family = family, size = s$text_size, colour = s$ink),

      # ---- eixos: textos de 7 pt, hastes de 2 mm, 1 mm entre haste e dado,
      #      4 mm entre o dado e o titulo do eixo
      axis.text = ggplot2::element_text(size = s$text_size, colour = s$ink),
      axis.text.x = ggplot2::element_text(margin = ggplot2::margin(t = s$tick_gap, unit = "mm")),
      axis.text.x.top = ggplot2::element_text(margin = ggplot2::margin(b = s$tick_gap, unit = "mm")),
      axis.text.y = ggplot2::element_text(margin = ggplot2::margin(r = s$tick_gap, unit = "mm")),
      axis.text.y.right = ggplot2::element_text(margin = ggplot2::margin(l = s$tick_gap, unit = "mm")),
      axis.title = ggplot2::element_text(size = s$text_size, colour = s$ink),
      axis.title.x = ggplot2::element_text(margin = ggplot2::margin(t = s$axis_title_gap, unit = "mm")),
      axis.title.x.top = ggplot2::element_text(margin = ggplot2::margin(b = s$axis_title_gap, unit = "mm")),
      axis.title.y = ggplot2::element_text(margin = ggplot2::margin(r = s$axis_title_gap, unit = "mm")),
      axis.title.y.right = ggplot2::element_text(margin = ggplot2::margin(l = s$axis_title_gap, unit = "mm")),
      axis.ticks = if (frame == "none") nada else linha_eixo,
      axis.ticks.length = mm(s$tick_length),
      axis.minor.ticks.length = mm(s$tick_length),
      axis.line = if (frame == "axes") linha_eixo else nada,

      # ---- area do grafico
      panel.border = if (frame == "full") {
        ggplot2::element_rect(fill = NA, colour = s$ink, linewidth = ipea_linewidth(s$axis_linewidth))
      } else {
        nada
      },
      panel.background = ggplot2::element_rect(fill = "white", colour = NA),
      plot.background = ggplot2::element_rect(fill = "white", colour = NA),
      panel.grid.minor = nada,
      panel.grid.major.x = if (grid %in% c("vertical", "both")) linha_grade else nada,
      panel.grid.major.y = if (grid %in% c("horizontal", "both")) linha_grade else nada,
      panel.spacing = mm(4),
      # 3 mm a direita: o ultimo rotulo do eixo x ultrapassa a area do grafico
      # topo de 1,5 mm: quando o eixo termina no limite, o ultimo rotulo fica na
      # altura da moldura e precisa de meia altura de texto (1,25 mm) para caber
      plot.margin = ggplot2::margin(1.5, 5, 1, 1, unit = "mm"),

      # ---- legenda: embaixo, sem titulo, amostra de 2 mm, 1 mm entre amostra
      #      e texto, 4 mm entre itens na horizontal e 2 mm na vertical
      legend.position = legend_position,
      legend.title = nada,
      legend.text = ggplot2::element_text(size = s$text_size, colour = s$ink,
                                          margin = ggplot2::margin(l = s$legend_text_gap, unit = "mm")),
      legend.key = nada,
      # A chave de barras e areas e desenhada com um recuo igual a espessura do
      # contorno, mesmo sem contorno; a soma devolve os 2 mm ao quadrado.
      legend.key.size = mm(s$legend_key + ipea_linewidth(s$axis_linewidth)),
      # sem isto, a chave estica ate a altura do texto e deixa de ser quadrada
      legend.key.justification = "center",
      legend.key.spacing.x = mm(s$legend_gap_h),
      legend.key.spacing.y = mm(s$legend_gap_v),
      legend.background = nada,
      legend.margin = ggplot2::margin(0, 0, 0, 0),
      legend.box.margin = ggplot2::margin(0, 0, 0, 0),
      legend.box.spacing = mm(s$axis_title_gap),
      legend.justification = "center",

      # ---- facetas
      strip.background = nada,
      strip.text = ggplot2::element_text(size = s$text_size, colour = s$ink, hjust = 0,
                                         margin = ggplot2::margin(b = 1, unit = "mm")),

      # ---- titulo, unidade e rodape (quando o autor os coloca na imagem)
      plot.title = ggplot2::element_text(size = s$title$title_size, colour = s$title$title_colour,
                                         face = "bold", hjust = 0,
                                         margin = ggplot2::margin(b = 1, unit = "mm")),
      plot.subtitle = ggplot2::element_text(size = s$title$unit_size, colour = s$ink, hjust = 0,
                                            margin = ggplot2::margin(b = 2, unit = "mm")),
      plot.caption = ggplot2::element_text(size = s$title$caption_size, colour = s$ink, hjust = 0,
                                           margin = ggplot2::margin(t = 2, unit = "mm")),
      plot.title.position = "plot",
      plot.caption.position = "plot",

      # ---- paletas padrao do grafico
      palette.colour.discrete = ipea_pal(s, type = "qualitative"),
      palette.fill.discrete = ipea_pal(s, type = "qualitative"),
      palette.colour.continuous = rev(s$sequential),
      palette.fill.continuous = rev(s$sequential),
      # "22": traco e intervalo de duas espessuras (3 pt com linha de 1,5 pt),
      # como nas publicacoes; "11" lia-se como pontilhado
      palette.linetype.discrete = c("solid", "22", "42", "4222"),
      palette.shape.discrete = c(16, 15, 17, 18, 1, 0),

      # ---- padroes das camadas: linha de 1,5 pt, ponto circular de 2 mm,
      #      formas preenchidas na primeira cor e sem contorno, texto de 6 pt
      geom = ggplot2::element_geom(
        ink = s$ink, paper = "white", accent = s$palette[1],
        linewidth = ipea_linewidth(s$linewidth), borderwidth = ipea_linewidth(s$axis_linewidth),
        linetype = "solid", bordertype = "solid",
        family = family, fontsize = s$label_size,
        pointsize = ipea_pointsize(s$point_size), pointshape = s$point_shape,
        fill = s$palette[1]
      )
    )
}
