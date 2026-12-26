# Income Distribution Database. Key:
# REF_AREA . FREQ . MEASURE . STATISTICAL_OPERATION . UNIT_MEASURE . AGE .
# METHODOLOGY . DEFINITION . POVERTY_LINE. METH2012 is the definition of income
# since 2012.

#' Get OECD income inequality data
#'
#' Downloads (and caches) the Gini coefficient of disposable income for OECD
#' member countries from the OECD Income Distribution Database.
#'
#' The Gini coefficient runs from 0 (everyone has the same income) to 1 (one
#' person has it all). Disposable income is household income after taxes and
#' transfers, adjusted for the size of the household. The figures use the
#' OECD's definition of income since 2012, for the whole population.
#'
#' Some countries changed their survey or method. Where the OECD publishes both
#' the old and the new figure for a year (France in 2020, for example), this
#' function returns the new one. Years before the change are on the old basis, so
#' a small step at that point need not be a real change.
#'
#' @param countries Character vector of ISO 3166-1 alpha-3 country codes, or
#'   `"all"` for every OECD member. Defaults to `"all"`. Run
#'   [list_oecd_countries()] to see the codes. If the OECD has
#'   nothing for a country, the function says so and returns the rest.
#' @param start_year Numeric. Earliest year to include. Defaults to `1990`.
#' @param refresh Logical. If `TRUE`, download again even if a cached copy
#'   exists. Defaults to `FALSE`.
#'
#' @return A data frame with one row per country and year, and columns:
#' \describe{
#'   \item{country}{ISO 3166-1 alpha-3 country code (character)}
#'   \item{country_name}{English country name, as the OECD writes it (character)}
#'   \item{year}{Calendar year (integer)}
#'   \item{series}{`"GINI"` (character)}
#'   \item{value}{Gini coefficient of disposable income (numeric)}
#'   \item{unit}{`"Gini coefficient (0-1)"` (character)}
#' }
#'
#' @examples
#' \donttest{
#' op <- options(readoecd.cache_dir = tempdir())
#' gini <- try(get_oecd_inequality(c("AUS", "GBR", "USA", "DNK"), start_year = 2000))
#' if (!inherits(gini, "try-error")) head(gini)
#' options(op)
#' }
#'
#' @family social indicators
#' @export
get_oecd_inequality <- function(countries = "all", start_year = 1990, refresh = FALSE) {
  countries  <- validate_countries(countries)
  start_year <- validate_start_year(start_year)
  df <- oecd_fetch("OECD.WISE.INE,DSD_WISE_IDD@DF_IDD,1.0",
                   "COUNTRIES.A.INC_DISP_GINI..0_TO_1._T.METH2012..",
                   "inequality", countries, start_year, refresh)
  oecd_result(gini_current(df), countries, "GINI", "Gini coefficient (0-1)")
}

# Where a country and year has both the current definition (D_CUR) and an
# earlier one (D_PREV, D_INC), keep the current one.
gini_current <- function(df) {
  if (is.null(df)) return(NULL)
  df <- df[!is.na(df$OBS_VALUE), , drop = FALSE]
  id <- paste(df$REF_AREA, df$TIME_PERIOD)
  current <- df$DEFINITION == "D_CUR"
  df[current | !id %in% id[current], , drop = FALSE]
}
