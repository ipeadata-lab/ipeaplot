# Familias tipograficas procuradas, em ordem de preferencia.
# A Frutiger LT Pro e a fonte do padrao do Ipea, mas e proprietaria: so e usada
# se estiver instalada. Helvetica vem com o macOS; Arial, com o Windows.
.ipea_font_candidates <- list(
  frutiger  = c("Frutiger LT Pro", "Frutiger LT Std", "Frutiger LT", "Frutiger"),
  helvetica = c("Helvetica", "Helvetica Neue"),
  arial     = c("Arial")
)

.ipea_cache <- new.env(parent = emptyenv())

# Escolhe a familia a partir da lista de familias instaladas.
# Funcao pura (sem consultar o sistema), para poder ser testada.
ipea_pick_font <- function(installed) {
  installed <- unique(installed[!is.na(installed)])
  minusculas <- tolower(installed)

  # 1. Frutiger: nomes conhecidos primeiro; depois qualquer familia "Frutiger..."
  for (nome in .ipea_font_candidates$frutiger) {
    i <- match(tolower(nome), minusculas)
    if (!is.na(i)) return(installed[i])
  }
  outras <- installed[startsWith(minusculas, "frutiger")]
  if (length(outras) > 0) return(sort(outras)[1])

  # 2. Helvetica; 3. Arial
  for (nome in c(.ipea_font_candidates$helvetica, .ipea_font_candidates$arial)) {
    i <- match(tolower(nome), minusculas)
    if (!is.na(i)) return(installed[i])
  }

  # 4. fonte sem serifa padrao do sistema
  "sans"
}

#' Font family used by the Ipea styles
#'
#' @description
#' The Ipea editorial standard uses the Frutiger LT Pro typeface, which is
#' proprietary and cannot be distributed with the package. `ipea_font()` looks
#' at the fonts installed on the computer and returns the first family
#' available, in this order:
#'
#' 1. Frutiger (any family whose name starts with "Frutiger");
#' 2. Helvetica;
#' 3. Arial;
#' 4. `"sans"`, the default sans-serif font of the system.
#'
#' @details
#' The check is needed because asking R for a font that is not installed does
#' not fail: the system silently replaces it with another one. `ipea_font()`
#' compares the names with the list of installed fonts given by
#' [systemfonts::system_fonts()].
#'
#' The result is stored for the rest of the session. Use `refresh = TRUE` after
#' installing a font.
#'
#' To write PDF and EPS files the font must be installed in the operating
#' system. Fonts that only exist in a project folder are found when saving PNG
#' and SVG files, but not PDF and EPS.
#'
#' @param refresh If `TRUE`, searches the installed fonts again instead of using
#'   the result stored in the session.
#'
#' @return A string with the name of a font family.
#' @export
#' @examples
#' ipea_font()
ipea_font <- function(refresh = FALSE) {
  if (!isTRUE(refresh) && !is.null(.ipea_cache$font)) {
    return(.ipea_cache$font)
  }
  instaladas <- tryCatch(
    systemfonts::system_fonts()$family,
    error = function(e) character(0)
  )
  .ipea_cache$font <- ipea_pick_font(instaladas)
  .ipea_cache$font
}
