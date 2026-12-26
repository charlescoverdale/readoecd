# System of Health Accounts. Key:
# REF_AREA . FREQ . MEASURE . UNIT_MEASURE . FINANCING_SCHEME .
# FINANCING_SCHEME_REV . FUNCTION . MODE_PROVISION . PROVIDER .
# FACTOR_PROVISION . ASSET_TYPE . PRICE_BASE. _T is the total of each.

#' Get OECD health expenditure data
#'
#' Downloads (and caches) current expenditure on health as a share of GDP for
#' OECD member countries from the System of Health Accounts.
#'
#' Covers spending on health care goods and services from every source:
#' government, compulsory and voluntary insurance, and what patients pay
#' themselves. It leaves out investment in buildings and equipment. The latest
#' year is an early estimate.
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
#'   \item{series}{`"HEALTH_EXPENDITURE"` (character)}
#'   \item{value}{Current health expenditure as a share of GDP (numeric)}
#'   \item{unit}{`"% of GDP"` (character)}
#' }
#'
#' @examples
#' \donttest{
#' op <- options(readoecd.cache_dir = tempdir())
#' health <- try(get_oecd_health(c("AUS", "GBR", "USA"), start_year = 2000))
#' if (!inherits(health, "try-error")) head(health)
#' options(op)
#' }
#'
#' @family social indicators
#' @export
get_oecd_health <- function(countries = "all", start_year = 1990, refresh = FALSE) {
  countries  <- validate_countries(countries)
  start_year <- validate_start_year(start_year)
  df <- oecd_fetch("OECD.ELS.HD,DSD_SHA@DF_SHA,1.1",
                   "COUNTRIES.A.EXP_HEALTH.PT_B1GQ._T.._T.._T...",
                   "health", countries, start_year, refresh)
  oecd_result(df, countries, "HEALTH_EXPENDITURE", "% of GDP")
}
