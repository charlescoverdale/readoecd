# Balance of payments. Key:
# REF_AREA . COUNTERPART_AREA . MEASURE . ACCOUNTING_ENTRY . FS_ENTRY . FREQ .
# UNIT_MEASURE . ADJUSTMENT. WXD is the rest of the world, CA the current
# account and B the balance. The OECD leaves version 1.0 of this table online
# with older figures.

#' Get OECD current account data
#'
#' Downloads (and caches) the annual current account balance of OECD member
#' countries from the OECD Balance of Payments database.
#'
#' The balance is trade in goods and services, plus income earned abroad and
#' transfers, with the rest of the world. It is in millions of US dollars at
#' market exchange rates. A positive value is a surplus and a negative value a
#' deficit.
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
#'   \item{series}{`"CURRENT_ACCOUNT"` (character)}
#'   \item{value}{Current account balance in millions of US dollars (numeric)}
#'   \item{unit}{`"Millions USD (exchange rate)"` (character)}
#' }
#'
#' @examples
#' \donttest{
#' op <- options(readoecd.cache_dir = tempdir())
#' ca <- try(get_oecd_current_account(c("AUS", "DEU", "USA"), start_year = 2000))
#' if (!inherits(ca, "try-error")) head(ca)
#' options(op)
#' }
#'
#' @family productivity and trade
#' @export
get_oecd_current_account <- function(countries = "all", start_year = 1990, refresh = FALSE) {
  countries  <- validate_countries(countries)
  start_year <- validate_start_year(start_year)
  df <- oecd_fetch("OECD.SDD.TPS,DSD_BOP@DF_BOP,1.1",
                   "COUNTRIES.WXD.CA.B.T.A.USD_EXC.N",
                   "trade", countries, start_year, refresh)
  oecd_result(df, countries, "CURRENT_ACCOUNT", "Millions USD (exchange rate)")
}
