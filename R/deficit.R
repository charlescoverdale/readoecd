# National accounts at a glance. Key:
# FREQ . REF_AREA . MEASURE . UNIT_MEASURE . CHAPTER. B9S13 is net lending of
# general government.

#' Get OECD government deficit data
#'
#' Downloads (and caches) general government net lending or borrowing as a share
#' of GDP for OECD member countries from the OECD National Accounts database.
#'
#' This is what government receives minus what it spends, as the System of
#' National Accounts defines it. A positive value is a surplus and a negative
#' value a deficit. It covers central, state and local government and social
#' security funds.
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
#'   \item{series}{`"GOVT_NET_LENDING"` (character)}
#'   \item{value}{Net lending as a share of GDP. Positive is a surplus, negative a deficit (numeric)}
#'   \item{unit}{`"% of GDP"` (character)}
#' }
#'
#' @examples
#' \donttest{
#' op <- options(readoecd.cache_dir = tempdir())
#' deficit <- try(get_oecd_deficit(c("AUS", "GBR", "USA"), start_year = 2000))
#' if (!inherits(deficit, "try-error")) head(deficit)
#' options(op)
#' }
#'
#' @family fiscal
#' @export
get_oecd_deficit <- function(countries = "all", start_year = 1990, refresh = FALSE) {
  countries  <- validate_countries(countries)
  start_year <- validate_start_year(start_year)
  df <- oecd_fetch("OECD.SDD.NAD,DSD_NAAG@DF_NAAG,1.0",
                   "A.COUNTRIES.B9S13.PT_B1GQ.",
                   "deficit", countries, start_year, refresh)
  oecd_result(df, countries, "GOVT_NET_LENDING", "% of GDP")
}
