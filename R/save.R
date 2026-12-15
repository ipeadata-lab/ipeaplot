#' Save a plot in the size and format of the Ipea standard
#'
#' @description
#' `save_ipea()` saves a 'ggplot2' plot with the width of an Ipea editorial
#' style: 164 mm for *Texto para Discussao* and *Nota Tecnica*, 124 mm for
#' books and 144 mm for reports. The default format is SVG, an editable vector
#' format.
#'
#' @details
#' The Ipea Editorial asks for charts in editable vector files (EPS, AI or
#' SVG), with the text kept as text. Charts delivered as images (PNG, JPG,
#' TIFF) cannot be standardised and are published with the notice
#' "Ilustracao reproduzida conforme o original". PDF is accepted only after a
#' technical evaluation. For that reason:
#'
#' * `"svg"` (default) and `"eps"` are the formats for publication. The SVG
#'   file is written with 'svglite', keeping every text editable.
#' * `"pdf"` keeps the text as text and embeds the font.
#' * `"png"`, `"jpg"` and `"tiff"` are for slides, web pages and previews.
#'
#' The size must be the final size of the figure. Text, line widths and
#' markers are defined in points and millimetres; enlarging or reducing the
#' image afterwards takes them out of the standard. The title, the source and
#' the notes of the figure are not part of the image: the Editorial asks for
#' them in the text of the document.
#'
#' PDF and EPS files are written with the Cairo graphics of R, and the font
#' returned by [ipea_font()] must be installed in the operating system. On
#' macOS, Cairo only works when XQuartz (<https://www.xquartz.org>) is
#' installed. Without it:
#'
#' * PDF files are written with the Quartz device of macOS, with the same
#'   result;
#' * EPS files are written with [grDevices::postscript()], which only knows
#'   the standard PostScript fonts, such as Helvetica. With another font,
#'   such as Frutiger, `save_ipea()` stops and asks for XQuartz or for SVG.
#'
#' SVG and the raster formats do not depend on Cairo.
#'
#' @param filename Name of the file, with or without extension. Without
#'   extension, `format` decides it.
#' @param plot Plot to save. The default is the last plot displayed.
#' @inheritParams ipea_style
#' @param format One or more of `"svg"`, `"eps"`, `"pdf"`, `"png"`, `"jpg"` and
#'   `"tiff"`. The default, `NULL`, uses the extension of `filename`, or
#'   `"svg"` when there is none. With more than one format, one file is
#'   written for each.
#' @param width,height Size of the figure, in millimetres. The defaults,
#'   `NULL`, use the width and the default height of the style.
#' @param dpi Resolution of the raster formats, in dots per inch.
#' @param overwrite If `FALSE`, stops instead of replacing an existing file.
#'
#' @return The paths of the files written, invisibly.
#' @export
#' @examples
#' library(ggplot2)
#'
#' p <- ggplot(mpg, aes(class, fill = drv)) +
#'   geom_bar() +
#'   scale_x_ipea_discrete() +
#'   scale_y_ipea_continuous(flush = TRUE) +
#'   theme_ipea("td")
#'
#' arquivo <- file.path(tempdir(), "grafico_1")
#' save_ipea(arquivo, p, style = "td")
#'
#' # a preview in PNG, a little taller
#' save_ipea(arquivo, p, style = "td", format = "png", height = 90)
save_ipea <- function(filename, plot = ggplot2::last_plot(), style = "ipea",
                      format = NULL, width = NULL, height = NULL, dpi = 300,
                      overwrite = TRUE) {
  if (!is.character(filename) || length(filename) != 1L || is.na(filename) || !nzchar(filename)) {
    stop("`filename` must be a non-empty string.", call. = FALSE)
  }
  if (!ggplot2::is_ggplot(plot)) {
    stop("`plot` must be a ggplot object.", call. = FALSE)
  }
  s <- ipea_style(style)
  width <- width %||% s$width
  height <- height %||% s$height
  for (medida in list(width = width, height = height, dpi = dpi)) {
    if (!is.numeric(medida) || length(medida) != 1L || is.na(medida) || medida <= 0) {
      stop("`width`, `height` and `dpi` must be single positive numbers.", call. = FALSE)
    }
  }
  if (!isTRUE(overwrite) && !isFALSE(overwrite)) {
    stop("`overwrite` must be TRUE or FALSE.", call. = FALSE)
  }

  # formato: argumento, extensao do arquivo ou SVG
  formatos_validos <- c("svg", "eps", "pdf", "png", "jpg", "tiff")
  extensao <- tolower(tools::file_ext(filename))
  extensao <- switch(extensao, jpeg = "jpg", tif = "tiff", extensao)
  base <- if (extensao %in% formatos_validos) tools::file_path_sans_ext(filename) else filename
  if (is.null(format)) {
    format <- if (extensao %in% formatos_validos) extensao else "svg"
  }
  format <- unique(tolower(format))
  format[format == "jpeg"] <- "jpg"
  format[format == "tif"] <- "tiff"
  invalidos <- setdiff(format, formatos_validos)
  if (length(invalidos) > 0) {
    stop("Unknown format: ", paste0('"', invalidos, '"', collapse = ", "),
         ". Use one or more of: ", paste0('"', formatos_validos, '"', collapse = ", "), ".",
         call. = FALSE)
  }
  arquivos <- paste0(base, ".", format)
  existentes <- arquivos[file.exists(arquivos)]
  if (!overwrite && length(existentes) > 0) {
    stop("File already exists: ", paste(existentes, collapse = ", "),
         ". Use `overwrite = TRUE` to replace it.", call. = FALSE)
  }
  pasta <- dirname(base)
  if (!dir.exists(pasta)) dir.create(pasta, recursive = TRUE)

  pol <- function(mm) mm / 25.4
  for (i in seq_along(format)) {
    ipea_write_plot(plot, arquivos[i], format[i], pol(width), pol(height), dpi)
    if (!file.exists(arquivos[i]) || file.size(arquivos[i]) == 0) {
      stop("The file could not be written: ", arquivos[i], call. = FALSE)
    }
  }
  invisible(arquivos)
}

.ipea_cache <- new.env(parent = emptyenv())

# O Cairo do R funciona nesta maquina? `capabilities("cairo")` nao basta: no
# macOS sem XQuartz ele devolve TRUE e, mesmo assim, cairo_pdf() nao abre o
# dispositivo (so emite avisos). O teste e abrir um dispositivo de verdade.
ipea_cairo_works <- function() {
  if (!is.null(.ipea_cache$cairo)) return(.ipea_cache$cairo)
  arquivo <- tempfile(fileext = ".pdf")
  on.exit(unlink(arquivo), add = TRUE)
  antes <- grDevices::dev.list()
  ok <- tryCatch({
    suppressWarnings(grDevices::cairo_pdf(arquivo, width = 1, height = 1))
    TRUE
  }, error = function(e) FALSE)
  novos <- setdiff(grDevices::dev.list(), antes)
  for (d in novos) grDevices::dev.off(d)
  .ipea_cache$cairo <- ok && length(novos) == 1L
  .ipea_cache$cairo
}

ipea_is_macos <- function() identical(Sys.info()[["sysname"]], "Darwin")

.ipea_sem_cairo <- paste0(
  "Cairo graphics are not available in this R installation",
  " (on macOS, they need XQuartz: https://www.xquartz.org). "
)

# Abre o dispositivo do formato, desenha o grafico e fecha o dispositivo,
# mesmo se o desenho falhar. Largura e altura em polegadas.
ipea_write_plot <- function(plot, arquivo, formato, largura, altura, dpi) {
  cairo <- if (formato %in% c("eps", "pdf")) ipea_cairo_works() else NA
  antes <- grDevices::dev.list()
  if (formato == "svg") {
    # fix_text_size = FALSE: sem o atributo textLength, que atrapalha a edicao do texto
    svglite::svglite(arquivo, width = largura, height = altura, bg = "white",
                     fix_text_size = FALSE)
  } else if (formato == "eps" && cairo) {
    grDevices::cairo_ps(arquivo, width = largura, height = altura, onefile = FALSE,
                        bg = "white", fallback_resolution = 600)
  } else if (formato == "eps") {
    # sem Cairo: PostScript do R, que so conhece as fontes padrao do PostScript
    # A familia principal vai em `family` e as demais em `fonts`; so as usadas
    # pelo grafico sao declaradas, para o cabecalho do arquivo ficar enxuto.
    familias <- intersect(ipea_plot_families(plot), names(grDevices::postscriptFonts()))
    principal <- if (length(familias) > 0) familias[1] else "Helvetica"
    grDevices::postscript(arquivo, width = largura, height = altura, onefile = FALSE,
                          horizontal = FALSE, paper = "special", bg = "white",
                          family = principal, fonts = familias[-1])
  } else if (formato == "pdf" && cairo) {
    grDevices::cairo_pdf(arquivo, width = largura, height = altura, bg = "white")
  } else if (formato == "pdf" && ipea_is_macos() && isTRUE(capabilities("aqua"))) {
    # sem Cairo, no macOS: dispositivo Quartz, que usa as fontes do sistema
    grDevices::quartz(file = arquivo, type = "pdf", width = largura, height = altura,
                      bg = "white")
  } else if (formato == "pdf") {
    stop(.ipea_sem_cairo, 'PDF files cannot be written. Use `format = "svg"`.', call. = FALSE)
  } else if (formato == "png") {
    ragg::agg_png(arquivo, width = largura, height = altura, units = "in",
                  res = dpi, background = "white")
  } else if (formato == "jpg") {
    ragg::agg_jpeg(arquivo, width = largura, height = altura, units = "in",
                   res = dpi, background = "white", quality = 95)
  } else {
    ragg::agg_tiff(arquivo, width = largura, height = altura, units = "in",
                   res = dpi, background = "white", compression = "lzw")
  }
  # se o dispositivo nao abriu, parar aqui: desenhar agora mandaria o grafico
  # para outro dispositivo que estivesse aberto
  dispositivo <- setdiff(grDevices::dev.list(), antes)
  if (length(dispositivo) != 1L) {
    stop("The graphics device for \"", formato, "\" files could not be opened.", call. = FALSE)
  }
  concluido <- FALSE
  on.exit({
    # suppressWarnings: fechar um dispositivo interrompido no meio do desenho
    # gera o aviso "Killing locked device"
    if (dispositivo %in% grDevices::dev.list()) suppressWarnings(grDevices::dev.off(dispositivo))
    # um arquivo pela metade nao deve ficar no disco
    if (!concluido && file.exists(arquivo)) unlink(arquivo)
  }, add = TRUE)
  if (formato == "eps" && !cairo) {
    # o PostScript troca a fonte desconhecida por outra e so emite um aviso;
    # aqui o aviso vira erro, para o arquivo nao sair com a fonte errada
    falha_de_fonte <- function(cond) {
      stop(.ipea_sem_cairo, "Without them, EPS files are limited to the standard PostScript ",
           "fonts, such as Helvetica, and this plot uses another one (", conditionMessage(cond),
           '). Install XQuartz or use `format = "svg"`.', call. = FALSE)
    }
    withCallingHandlers(
      tryCatch(print(plot), error = function(e) {
        if (grepl("postscript|PostScript", conditionMessage(e))) falha_de_fonte(e) else stop(e)
      }),
      warning = function(w) {
        if (grepl("PostScript font database", conditionMessage(w))) falha_de_fonte(w)
      }
    )
  } else {
    print(plot)
  }
  concluido <- TRUE
  invisible(arquivo)
}

# Familias de fonte usadas pelo grafico: as do tema (textos e camadas) e as
# informadas direto nas camadas. A do texto base vem primeiro.
ipea_plot_families <- function(plot) {
  tema <- tryCatch(ggplot2::complete_theme(plot$theme), error = function(e) NULL)
  familias <- character(0)
  if (!is.null(tema)) {
    nomes <- c("text", "axis.text.x", "axis.text.y", "axis.title.x", "axis.title.y",
               "legend.text", "legend.title", "strip.text.x", "strip.text.y",
               "plot.title", "plot.subtitle", "plot.caption")
    for (nome in nomes) {
      e <- tryCatch(ggplot2::calc_element(nome, tema), error = function(e) NULL)
      if (!is.null(e) && !inherits(e, "element_blank") && is.character(e$family)) {
        familias <- c(familias, e$family)
      }
    }
    g <- tryCatch(ggplot2::calc_element("geom", tema)@family, error = function(e) NULL)
    if (is.character(g)) familias <- c(familias, g)
  }
  for (camada in plot$layers) {
    f <- camada$aes_params$family
    if (is.character(f)) familias <- c(familias, f)
  }
  familias <- unique(familias[!is.na(familias) & nzchar(familias)])
  familias
}
