# Main national accounts, Table 1. Key:
# FREQ . REF_AREA . SECTOR . COUNTERPART_SECTOR . TRANSACTION . INSTR_ASSET .
# ACTIVITY . EXPENDITURE . UNIT_MEASURE . PRICE_BASE . TRANSFORMATION .
# TABLE_IDENTIFIER. B1GQ is GDP and V current prices.

#' Get OECD GDP data
#'
#' Downloads (and caches) annual gross domestic product (GDP) for OECD member
#' countries from the OECD National Accounts database.
#'
#' GDP is at current prices and converted to US dollars with purchasing power
#' parities (PPPs), so countries can be compared in any one year. It includes
#' inflation, so it is not a measure of real growth.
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
#'   \item{series}{`"GDP"` (character)}
#'   \item{value}{GDP in millions of US dollars (numeric)}
#'   \item{unit}{`"Millions USD PPP, current prices"` (character)}
#' }
#'
#' @examples
#' \donttest{
#' op <- options(readoecd.cache_dir = tempdir())
#' gdp <- try(get_oecd_gdp(c("AUS", "GBR", "USA"), start_year = 2010))
#' if (!inherits(gdp, "try-error")) {
#'   # The latest year, largest first
#'   latest <- gdp[gdp$year == max(gdp$year), ]
#'   latest[order(-latest$value), c("country_name", "year", "value")]
#' }
#' options(op)
#' }
#'
#' @family economic indicators
#' @export
get_oecd_gdp <- function(countries = "all", start_year = 1990, refresh = FALSE) {
  countries  <- validate_countries(countries)
  start_year <- validate_start_year(start_year)
  df <- oecd_fetch("OECD.SDD.NAD,DSD_NAMAIN10@DF_TABLE1,2.0",
                   "A.COUNTRIES...B1GQ....USD_PPP.V..",
                   "gdp", countries, start_year, refresh)
  oecd_result(df, countries, "GDP", "Millions USD PPP, current prices")
}
