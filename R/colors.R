#' Ipea colour palettes
#'
#' @description
#' `ipea_colors()` returns the colours of an Ipea editorial style.
#'
#' * `type = "qualitative"` (default): a fixed set of colours, in the order in
#'   which they appear in the legends of the publications. The first `n` colours
#'   are returned.
#' * `type = "sequential"`: `n` colours interpolated from the darkest to the
#'   lightest tone of the style, for ordered or continuous data.
#'
#' `ipea_pal()` returns a palette function (a function of `n`), in the format
#' expected by 'ggplot2' scales.
#'
#' @details
#' Ipea publications do not use interpolated colours for categories: each series
#' has a small fixed set, always used in the same order. For that reason a
#' qualitative palette cannot be stretched. If you need more colours than the
#' style has, consider grouping categories, using facets or highlighting only
#' the categories that matter.
#'
#' @inheritParams ipea_style
#' @param n Number of colours. For `type = "qualitative"`, the default `NULL`
#'   returns all the colours of the style. For `type = "sequential"`, `NULL`
#'   returns the anchor colours of the ramp.
#' @param type `"qualitative"` (default) or `"sequential"`.
#' @param reverse If `TRUE`, reverses the order of the colours.
#'
#' @return `ipea_colors()` returns a character vector of hex colours.
#'   `ipea_pal()` returns a function that takes `n` and returns such a vector.
#' @export
#' @examples
#' ipea_colors()
#' ipea_colors("nt", n = 3)
#' ipea_colors("td", n = 9, type = "sequential")
#'
#' scales::show_col(ipea_colors("livro"))
ipea_colors <- function(style = "ipea", n = NULL, type = c("qualitative", "sequential"),
                        reverse = FALSE) {
  style <- ipea_style(style)
  type <- match.arg(type)
  if (!is.null(n)) {
    if (!is.numeric(n) || length(n) != 1L || is.na(n) || n < 0 || n != round(n)) {
      stop("`n` must be a single non-negative whole number.", call. = FALSE)
    }
  }
  if (!isTRUE(reverse) && !isFALSE(reverse)) {
    stop("`reverse` must be TRUE or FALSE.", call. = FALSE)
  }

  if (type == "qualitative") {
    cores <- style$palette
    if (!is.null(n)) {
      if (n > length(cores)) {
        stop('The qualitative palette of style "', style$name, '" has ', length(cores),
             " colours, but ", n, " were requested. Group categories, use facets, or use ",
             '`type = "sequential"` for ordered data.', call. = FALSE)
      }
      cores <- cores[seq_len(n)]
    }
  } else {
    ancoras <- style$sequential
    if (is.null(n)) {
      cores <- ancoras
    } else if (n == 0) {
      cores <- character(0)
    } else if (n == 1) {
      cores <- ancoras[1]
    } else {
      rampa <- grDevices::colorRamp(ancoras, space = "Lab", interpolate = "linear")
      rgb <- rampa(seq(0, 1, length.out = n))
      cores <- grDevices::rgb(rgb[, 1], rgb[, 2], rgb[, 3], maxColorValue = 255)
      # a ida e volta pelo espaco Lab arredonda as pontas: fixa as ancoras
      cores[1] <- ancoras[1]
      cores[n] <- ancoras[length(ancoras)]
    }
  }
  if (reverse) rev(cores) else cores
}

#' @rdname ipea_colors
#' @export
ipea_pal <- function(style = "ipea", type = c("qualitative", "sequential"), reverse = FALSE) {
  style <- ipea_style(style)
  type <- match.arg(type)
  force(reverse)
  function(n) {
    ipea_colors(style, n = n, type = type, reverse = reverse)
  }
}
