#' Number labels in the Ipea standard
#'
#' @description
#' `label_ipea()` returns a function that formats numbers as in Ipea
#' publications: a dot separates thousands and a comma separates decimals
#' (`10.000,5`). It can be used in any 'ggplot2' scale, through the `labels`
#' argument, and to write data labels.
#'
#' For figures in English, `lang = "en"` or [ipea_lang()] switches to a comma
#' for thousands and a point for decimals (`10,000.5`).
#'
#' @details
#' Years must not get a thousands separator (`2015`, not `2.015`). With
#' `year = NA`, the default, a set of values is treated as years when all of
#' them are whole numbers between 1800 and 2200. This guess fails for
#' quantities that happen to fall entirely in that range (for instance values
#' of 1,900, 2,000 and 2,100): use `year = FALSE` in that case.
#'
#' The unit of measurement goes in the title of the chart, as in `(Em %)`, and
#' not in the axis. For that reason there is no option to add a percent sign.
#'
#' @param decimal.mark Decimal separator: `","` or `"."`. The thousands
#'   separator is the other one. The default, `NULL`, follows the language:
#'   a comma in Portuguese and Spanish, a point in English.
#' @param accuracy Number to round to, as in [scales::label_number()]: `1` for
#'   whole numbers, `0.1` for one decimal place. The default, `NULL`, lets
#'   'scales' choose the precision from the spread of the values, which may drop
#'   decimal places; set `accuracy` whenever the number of decimal places matters,
#'   as in data labels.
#' @param year `NA` (default) to detect years automatically, `TRUE` to never
#'   use a thousands separator, `FALSE` to always use it.
#' @param ... Other arguments passed on to [scales::label_number()], such as
#'   `scale`, `prefix` or `suffix`.
#' @param lang Language: `"pt"`, `"en"` or `"es"`. The default, `NULL`, uses
#'   the language of the session, set with [ipea_lang()] (`"pt"` if never
#'   set).
#'
#' @return A function that takes a numeric vector and returns a character
#'   vector.
#' @export
#' @examples
#' label_ipea()(c(1500, 20000, 1250000))
#' label_ipea()(c(0.5, 1.25))
#' label_ipea()(2015:2020)
#' label_ipea(accuracy = 0.1, lang = "en")(c(1500.5, 20000))
#' label_ipea(decimal.mark = ".", accuracy = 0.1)(c(1500.5, 20000))
#' label_ipea(accuracy = 0.1)(c(3, 12.345))
label_ipea <- function(decimal.mark = NULL, accuracy = NULL, year = NA, ..., lang = NULL) {
  decimal.mark <- ipea_resolve_decimal(decimal.mark, lang)
  if (length(year) != 1L || !(is.na(year) || isTRUE(year) || isFALSE(year))) {
    stop("`year` must be NA, TRUE or FALSE.", call. = FALSE)
  }
  big.mark <- if (decimal.mark == ",") "." else ","
  force(accuracy)
  outros <- list(...)

  function(x) {
    if (is.na(year)) {
      v <- x[is.finite(x)]
      sem_milhar <- length(v) > 0 && all(v == round(v)) && all(v >= 1800 & v <= 2200)
    } else {
      sem_milhar <- year
    }
    formatar <- do.call(scales::label_number, c(
      list(accuracy = accuracy, big.mark = if (sem_milhar) "" else big.mark,
           decimal.mark = decimal.mark),
      outros
    ))
    formatar(x)
  }
}
