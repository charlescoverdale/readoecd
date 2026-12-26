# Monthly unemployment rates. Key:
# REF_AREA . MEASURE . UNIT_MEASURE . TRANSFORMATION . ADJUSTMENT . SEX . AGE .
# ACTIVITY . FREQ. Y is seasonally adjusted and Y_GE15 aged 15 and over.

#' Get OECD unemployment rates
#'
#' Downloads (and caches) monthly harmonised unemployment rates for OECD
#' member countries from the OECD Labour Force Statistics database.
#'
#' Returns the seasonally adjusted unemployment rate as a percentage of the
#' labour force, for everyone aged 15 and over. The OECD has no monthly rate for
#' New Zealand or Switzerland, which report by quarter.
#'
#' @param countries Character vector of ISO 3166-1 alpha-3 country codes, or
#'   `"all"` for every OECD member. Defaults to `"all"`. Run
#'   [list_oecd_countries()] to see the codes. If the OECD has
#'   nothing for a country, the function says so and returns the rest.
#' @param start_year Numeric. Earliest year to include. Defaults to `2000`.
#' @param refresh Logical. If `TRUE`, download again even if a cached copy
#'   exists. Defaults to `FALSE`.
#'
#' @return A data frame with one row per country and month, and columns:
#' \describe{
#'   \item{country}{ISO 3166-1 alpha-3 country code (character)}
#'   \item{country_name}{English country name, as the OECD writes it (character)}
#'   \item{period}{Calendar month in `"YYYY-MM"` format (character)}
#'   \item{series}{`"Unemployment rate"` (character)}
#'   \item{value}{Unemployment rate as a percentage of the labour force (numeric)}
#'   \item{unit}{`"% of labour force"` (character)}
#' }
#'
#' @examples
#' \donttest{
#' op <- options(readoecd.cache_dir = tempdir())
#' une <- try(get_oecd_unemployment(c("AUS", "GBR"), start_year = 2020))
#' if (!inherits(une, "try-error")) {
#'   # Average rate in 2020
#'   une2020 <- une[startsWith(une$period, "2020"), ]
#'   aggregate(value ~ country_name, une2020, mean)
#' }
#' options(op)
#' }
#'
#' @family economic indicators
#' @export
get_oecd_unemployment <- function(countries = "all", start_year = 2000, refresh = FALSE) {
  countries  <- validate_countries(countries)
  start_year <- validate_start_year(start_year)
  df <- oecd_fetch("OECD.SDD.TPS,DSD_LFS@DF_IALFS_UNE_M,1.0",
                   "COUNTRIES..PT_LF_SUB._Z.Y._T.Y_GE15._Z.M",
                   "une", countries, start_year, refresh)
  oecd_result(df, countries, "Unemployment rate", "% of labour force", period = "period")
}
