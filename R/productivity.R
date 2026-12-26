# Productivity database. Key:
# REF_AREA . FREQ . MEASURE . ACTIVITY . UNIT_MEASURE . PRICE_BASE .
# TRANSFORMATION . ASSET_CODE . CONVERSION_TYPE. GDPHRS is GDP per hour worked,
# _T the whole economy, LR chain-linked volume and N a level. Asking for all of
# the table is 1.6 million rows.

#' Get OECD productivity data
#'
#' Downloads (and caches) labour productivity for OECD member countries from the
#' OECD Productivity Database.
#'
#' Returns GDP per hour worked, in US dollars at the purchasing power parities
#' and prices of one base year (2020 at the time of writing). Changes over time
#' are therefore changes in volume, without inflation.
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
#'   \item{series}{`"GDP_PER_HOUR"` (character)}
#'   \item{value}{GDP per hour worked (numeric)}
#'   \item{unit}{`"USD PPP per hour, 2020 prices"` (character)}
#' }
#'
#' @examples
#' \donttest{
#' op <- options(readoecd.cache_dir = tempdir())
#' prod <- try(get_oecd_productivity(c("AUS", "GBR", "USA"), start_year = 2000))
#' if (!inherits(prod, "try-error")) head(prod)
#' options(op)
#' }
#'
#' @family productivity and trade
#' @export
get_oecd_productivity <- function(countries = "all", start_year = 1990, refresh = FALSE) {
  countries  <- validate_countries(countries)
  start_year <- validate_start_year(start_year)
  df <- oecd_fetch("OECD.SDD.TPS,DSD_PDB@DF_PDB,2.0",
                   "COUNTRIES.A.GDPHRS._T.USD_PPP_H.LR.N..PPP",
                   "productivity", countries, start_year, refresh)
  base <- unique(stats::na.omit(df$BASE_PER))
  oecd_result(df, countries, "GDP_PER_HOUR",
              paste0("USD PPP per hour, ", if (length(base) == 1L) base else "constant", " prices"))
}
