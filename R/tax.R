# Revenue Statistics. Key:
# REF_AREA . MEASURE . SECTOR . STANDARD_REVENUE . CTRY_SPECIFIC_REVENUE .
# UNIT_MEASURE . FREQ. S13 is general government and _T total tax revenue. Other
# totals (T_AA cash, T_AB accrual, T_GROSS, T_NET) are not the headline series.
# The OECD leaves old versions of this table online: 1.0 stops at 2022.

#' Get OECD tax revenue data
#'
#' Downloads (and caches) total tax revenue as a share of GDP for OECD member
#' countries from the OECD Revenue Statistics database.
#'
#' Covers every level of government and every kind of tax, including compulsory
#' social security contributions. The latest year is the OECD's first estimate,
#' and some countries are missing from it.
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
#'   \item{series}{`"TAX_REVENUE"` (character)}
#'   \item{value}{Total tax revenue as a share of GDP (numeric)}
#'   \item{unit}{`"% of GDP"` (character)}
#' }
#'
#' @examples
#' \donttest{
#' op <- options(readoecd.cache_dir = tempdir())
#' tax <- try(get_oecd_tax(c("AUS", "GBR", "USA"), start_year = 2000))
#' if (!inherits(tax, "try-error")) head(tax)
#' options(op)
#' }
#'
#' @family fiscal
#' @export
get_oecd_tax <- function(countries = "all", start_year = 1990, refresh = FALSE) {
  countries  <- validate_countries(countries)
  start_year <- validate_start_year(start_year)
  df <- oecd_fetch("OECD.CTP.TPS,DSD_REV_COMP_OECD@DF_RSOECD,2.0",
                   "COUNTRIES.TAX_REV.S13._T._T.PT_B1GQ.A",
                   "tax", countries, start_year, refresh)
  oecd_result(df, countries, "TAX_REVENUE", "% of GDP")
}
