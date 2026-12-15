# Garante o ponto final de uma linha do rodape.
ipea_ponto_final <- function(x) {
  x <- trimws(x)
  ifelse(grepl("[.!?]$", x), x, paste0(x, "."))
}

# Monta o rodape na ordem das publicacoes: fonte, elaboracao, notas e observacoes.
# As palavras fixas vem do idioma; um prefixo ja escrito pelo usuario, em
# qualquer dos idiomas, nao e repetido.
ipea_caption <- function(source = NULL, elaboration = NULL, notes = NULL, obs = NULL,
                         lang = NULL) {
  p <- .ipea_langs[[ipea_resolve_lang(lang)]]
  linhas <- character(0)
  if (!is.null(source)) {
    fonte <- paste(source, collapse = "; ")
    if (!grepl("^(Fontes?|Sources?|Fuentes?):", fonte)) fonte <- paste(p$source, fonte)
    linhas <- c(linhas, ipea_ponto_final(fonte))
  }
  if (isTRUE(elaboration)) {
    linhas <- c(linhas, p$elaboration_authors)
  } else if (is.character(elaboration)) {
    elab <- paste(elaboration, collapse = "; ")
    if (!grepl("^(Elabora|Author)", elab)) elab <- paste(p$elaboration, elab)
    linhas <- c(linhas, ipea_ponto_final(elab))
  }
  numerar <- function(itens, rotulo_um, rotulo_varios) {
    if (length(itens) == 1) {
      return(paste(rotulo_um, ipea_ponto_final(itens)))
    }
    itens <- paste0(seq_along(itens), ". ", ipea_ponto_final(itens))
    itens[1] <- paste(rotulo_varios, itens[1])
    itens
  }
  if (!is.null(notes)) linhas <- c(linhas, numerar(notes, p$note, p$notes))
  if (!is.null(obs)) linhas <- c(linhas, numerar(obs, p$obs, p$obs))
  if (length(linhas) == 0) NULL else paste(linhas, collapse = "\n")
}

#' Title, unit, source and notes inside the image
#'
#' @description
#' `labs_ipea()` writes on the plot the title block and the footer of an Ipea
#' figure, with the structure of the publications:
#'
#' * on top: the numbering in capitals (`GRÁFICO 1`), the title in bold and the
#'   unit of measurement in parentheses;
#' * at the bottom: `Fonte:`, `Elaboração`, `Nota:` and `Obs.:`, in this order.
#'
#' **This is optional and is not meant for files sent to the Ipea Editorial.**
#' The Editorial asks for the title, the source and the notes in the text of
#' the document, not in the image. Use `labs_ipea()` for slides, web pages and
#' other places where the figure travels alone.
#'
#' @details
#' The sizes follow the style: 10, 9 and 7 pt (numbering, title and footer) in
#' `"ipea"` and `"livro"`; 9, 9 and 7 pt in `"relatorio"`; 12 and 10 pt in
#' `"td"`; 13, 11 and 8 pt in `"nt"`.
#' The font family is the one returned by [ipea_font()].
#'
#' The fixed words follow the language: `FIGURE`, `Source:`,
#' `Authors' elaboration.` and `Note:` in English; `GRÁFICO`, `Fuente:`,
#' `Elaboración de los autores.` and `Nota:` in Spanish. See [ipea_lang()].
#' The texts given by the user are not translated.
#'
#' The title block mixes regular and bold text, which 'ggplot2' cannot do in a
#' single element. It is drawn with the 'marquee' package, which must be
#' installed. Two consequences:
#'
#' * the title accepts markdown, so `"Renda *per capita*"` writes the foreign
#'   expression in italics;
#' * in vector files the title block is drawn as shapes, not as editable text.
#'   The footer and the texts of the chart remain editable.
#'
#' The title block makes the figure taller: increase `height` in
#' [save_ipea()].
#'
#' @param number Number of the figure, such as `1` or `"A.2"`. With `type`, it
#'   forms the numbering line.
#' @param title Title of the figure.
#' @param unit Unit of measurement, such as `"Em %"`. The parentheses are added
#'   when missing.
#' @param source Source of the data. `"Fonte:"` (or its translation) and the
#'   final period are added when missing.
#' @param elaboration `TRUE` for `"Elaboração dos autores."` (or its
#'   translation), or a string, such as `"Elaboração do autor."` or
#'   `"Diest/Ipea"`.
#' @param notes Notes. One note is written after `"Nota:"`; several are
#'   numbered after `"Notas:"`.
#' @param obs Observations, written after `"Obs.:"`.
#' @param type Kind of figure in the numbering line. The default, `NULL`, uses
#'   the word of the language: `"GRÁFICO"` in Portuguese and Spanish, `"FIGURE"`
#'   in English.
#' @param ... Other labels passed on to [ggplot2::labs()], such as `x`, `y` or
#'   `colour`.
#' @inheritParams theme_ipea
#' @inheritParams label_ipea
#'
#' @return A list with the labels and the theme elements, to be added to a
#'   plot.
#' @export
#' @examplesIf requireNamespace("marquee", quietly = TRUE)
#' library(ggplot2)
#'
#' df <- data.frame(uf = c("AC", "BA", "CE"), valor = c(12.5, 33.1, 21.7))
#'
#' ggplot(df, aes(uf, valor)) +
#'   geom_col() +
#'   scale_y_ipea_continuous(flush = TRUE) +
#'   theme_ipea() +
#'   labs_ipea(
#'     number = 1,
#'     title = "Participation by state",
#'     unit = "Em %",
#'     source = "IBGE (2024)",
#'     elaboration = TRUE,
#'     x = NULL, y = NULL
#'   )
#'
#' # in English: the words of the footer and the number format change together
#' ggplot(df, aes(uf, valor)) +
#'   geom_col() +
#'   geom_text_ipea(aes(label = valor), accuracy = 0.1, lang = "en") +
#'   scale_y_ipea_continuous(flush = TRUE, lang = "en") +
#'   theme_ipea() +
#'   labs_ipea(
#'     number = 1,
#'     title = "Participation by state",
#'     unit = "%",
#'     source = "IBGE (2024)",
#'     elaboration = TRUE,
#'     x = NULL, y = NULL,
#'     lang = "en"
#'   )
labs_ipea <- function(number = NULL, title = NULL, unit = NULL, source = NULL,
                      elaboration = NULL, notes = NULL, obs = NULL,
                      type = NULL, ..., style = "ipea", family = NULL, lang = NULL) {
  s <- ipea_style(style)
  lang <- ipea_resolve_lang(lang)
  family <- family %||% ipea_font()
  texto <- function(x, nome) {
    if (is.null(x)) return(NULL)
    if (!(is.character(x) || is.numeric(x)) || length(x) != 1L || is.na(x)) {
      stop("`", nome, "` must be a single string.", call. = FALSE)
    }
    as.character(x)
  }
  number <- texto(number, "number")
  title <- texto(title, "title")
  unit <- texto(unit, "unit")
  type <- texto(type, "type") %||% .ipea_langs[[lang]]$type

  # ---- bloco de titulo: numeracao, titulo em negrito e unidade
  linhas <- character(0)
  if (!is.null(number)) {
    linhas <- c(linhas, paste0("{.ipea_label ", toupper(type), " ", number, "}"))
  }
  if (!is.null(title)) {
    linhas <- c(linhas, title)
  }
  if (!is.null(unit)) {
    if (!grepl("^\\(.*\\)$", unit)) unit <- paste0("(", unit, ")")
    linhas <- c(linhas, paste0("{.ipea_unit ", unit, "}"))
  }
  rodape <- ipea_caption(source, elaboration, notes, obs, lang = lang)

  rotulos <- list(...)
  elementos <- list()
  if (length(linhas) > 0) {
    if (!requireNamespace("marquee", quietly = TRUE)) {
      stop('The title block of `labs_ipea()` needs the "marquee" package. ',
           'Install it with install.packages("marquee").', call. = FALSE)
    }
    # corpo em negrito (titulo); numeracao e unidade em peso normal
    estilo <- marquee::classic_style(base_size = s$title$title_size, body_font = family,
                                     lineheight = 1.25, margin = marquee::trbl(0))
    estilo <- marquee::modify_style(estilo, "base", weight = "bold", color = s$title$title_colour)
    estilo <- marquee::modify_style(estilo, "ipea_label", weight = "normal",
                                    size = s$title$label_size, color = s$title$label_colour)
    estilo <- marquee::modify_style(estilo, "ipea_unit", weight = "normal",
                                    size = s$title$unit_size, color = s$ink)
    rotulos$title <- paste(linhas, collapse = "  \n")
    elementos$plot.title <- marquee::element_marquee(
      style = estilo, width = 1, hjust = 0,
      margin = ggplot2::margin(b = 2, unit = "mm")
    )
    elementos$plot.title.position <- "plot"
  }
  if (!is.null(rodape)) {
    rotulos$caption <- rodape
    elementos$plot.caption <- ggplot2::element_text(
      family = family, size = s$title$caption_size, colour = s$ink, hjust = 0,
      lineheight = 1.15, margin = ggplot2::margin(t = 2, unit = "mm")
    )
    elementos$plot.caption.position <- "plot"
  }
  list(do.call(ggplot2::labs, rotulos), do.call(ggplot2::theme, elementos))
}
