# Palavras fixas e formato numerico de cada idioma.
# As formas em ingles e em espanhol sao traducao do pacote: nao foram medidas
# nas publicacoes nem conferidas com o Editorial.
.ipea_langs <- list(
  pt = list(
    decimal.mark = ",",
    type = "GR\u00c1FICO",
    source = "Fonte:",
    elaboration_authors = "Elabora\u00e7\u00e3o dos autores.",
    elaboration = "Elabora\u00e7\u00e3o:",
    note = "Nota:", notes = "Notas:",
    obs = "Obs.:"
  ),
  en = list(
    decimal.mark = ".",
    type = "FIGURE",
    source = "Source:",
    elaboration_authors = "Authors' elaboration.",
    elaboration = "Elaboration:",
    note = "Note:", notes = "Notes:",
    obs = "Obs.:"
  ),
  es = list(
    decimal.mark = ",",
    type = "GR\u00c1FICO",
    source = "Fuente:",
    elaboration_authors = "Elaboraci\u00f3n de los autores.",
    elaboration = "Elaboraci\u00f3n:",
    note = "Nota:", notes = "Notas:",
    obs = "Obs.:"
  )
)

# Confere um codigo de idioma.
ipea_check_lang <- function(lang) {
  if (!is.character(lang) || length(lang) != 1L || is.na(lang) || !lang %in% names(.ipea_langs)) {
    stop('`lang` must be one of "', paste(names(.ipea_langs), collapse = '", "'), '".', call. = FALSE)
  }
  lang
}

# Idioma a usar: o informado na chamada ou, na falta dele, o da sessao.
ipea_resolve_lang <- function(lang = NULL) {
  ipea_check_lang(lang %||% getOption("ipeaplot.lang", "pt"))
}

# Separador decimal a usar: o informado na chamada ou, na falta dele, o do idioma.
ipea_resolve_decimal <- function(decimal.mark = NULL, lang = NULL) {
  if (is.null(decimal.mark)) {
    return(.ipea_langs[[ipea_resolve_lang(lang)]]$decimal.mark)
  }
  if (!is.character(decimal.mark) || length(decimal.mark) != 1L || !decimal.mark %in% c(",", ".")) {
    stop('`decimal.mark` must be "," or ".".', call. = FALSE)
  }
  decimal.mark
}

#' Language of the figures
#'
#' @description
#' `ipea_lang()` sets the language used by the package for the rest of the
#' session. The language decides two things:
#'
#' * the number format of [label_ipea()], of the axis and colour scales and of
#'   [geom_text_ipea()];
#' * the fixed words written by [labs_ipea()].
#'
#' | `lang` | Numbers | Numbering | Footer |
#' |---|---|---|---|
#' | `"pt"` (default) | `10.000,5` | GRÁFICO | Fonte: / Elaboração dos autores. / Nota: / Obs.: |
#' | `"en"` | `10,000.5` | FIGURE | Source: / Authors' elaboration. / Note: / Obs.: |
#' | `"es"` | `10.000,5` | GRÁFICO | Fuente: / Elaboración de los autores. / Nota: / Obs.: |
#'
#' @details
#' Call `ipea_lang()` once, at the top of the script, before building the
#' plots: each function reads the language when it is called, so a plot built
#' before the change keeps the previous language.
#'
#' Every function that depends on the language also has a `lang` argument, to
#' change it in a single call, and the functions that write numbers have a
#' `decimal.mark` argument, which wins over the language.
#'
#' The language is stored in the option `ipeaplot.lang`, so it can also be set
#' with `options(ipeaplot.lang = "en")`, for instance in `.Rprofile`.
#'
#' Only Portuguese follows a standard identified in the publications. The words in English and in
#' Spanish are translations made for the package.
#'
#' @param lang `"pt"`, `"en"` or `"es"`. If missing, the language is not
#'   changed.
#'
#' @return The language in use before the call. It is returned invisibly when
#'   `lang` is given, so that it can be restored later.
#' @export
#' @examples
#' ipea_lang()
#'
#' anterior <- ipea_lang("en")
#' label_ipea(accuracy = 0.1)(c(1500.5, 20000))
#'
#' ipea_lang(anterior)
#' label_ipea(accuracy = 0.1)(c(1500.5, 20000))
#'
#' # for a single call
#' label_ipea(accuracy = 0.1, lang = "en")(c(1500.5, 20000))
ipea_lang <- function(lang) {
  atual <- ipea_resolve_lang()
  if (missing(lang)) {
    return(atual)
  }
  options(ipeaplot.lang = ipea_check_lang(lang))
  invisible(atual)
}
