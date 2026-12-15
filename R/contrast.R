#' Text colour that contrasts with a background colour
#'
#' @description
#' `ipea_contrast_color()` returns `"white"` for dark backgrounds and the ink
#' colour of the Ipea standard for light backgrounds. It is used to write data
#' labels inside bars: white on the dark tones of the palettes, black on the
#' light ones.
#'
#' @details
#' The choice follows the relative luminance defined by the WCAG accessibility
#' guidelines: the text colour with the highest contrast ratio is returned.
#'
#' @param background A vector of colours: hex codes or R colour names.
#'
#' @return A character vector with the same length as `background`. `NA`
#'   backgrounds return `NA`.
#' @export
#' @examples
#' ipea_contrast_color(ipea_colors("td"))
ipea_contrast_color <- function(background) {
  if (length(background) == 0) {
    return(character(0))
  }
  ausente <- is.na(background)
  cores <- ifelse(ausente, "white", as.character(background))
  rgb <- unname(grDevices::col2rgb(cores)) / 255
  # luminancia relativa (WCAG): cada canal sRGB e linearizado antes de ponderar
  linear <- ifelse(rgb <= 0.03928, rgb / 12.92, ((rgb + 0.055) / 1.055)^2.4)
  dim(linear) <- dim(rgb)
  luminancia <- 0.2126 * linear[1, ] + 0.7152 * linear[2, ] + 0.0722 * linear[3, ]
  # 0,179 e o ponto em que texto preto e texto branco tem o mesmo contraste
  saida <- ifelse(luminancia > 0.179, .ipea_base$ink, "white")
  saida[ausente] <- NA_character_
  saida
}
