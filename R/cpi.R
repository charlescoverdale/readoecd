# Consumer prices. The key is the same in both tables:
# REF_AREA . FREQ . METHODOLOGY . MEASURE . UNIT_MEASURE . EXPENDITURE .
# ADJUSTMENT . TRANSFORMATION. N is each country's own index (HICP is the
# harmonised one), _T all items and GY the change on a year earlier.
#
# Countries are moving from the COICOP 1999 classification of spending to COICOP
# 2018. Some report only on the new one now, so their rows stop part way in the
# old table (Japan in 2020, Chile and Mexico in 2023). Others are only in the
# old table (Germany, the United Kingdom, the United States).

#' Get OECD CPI inflation data
#'
#' Downloads (and caches) annual consumer price inflation for OECD member
#' countries from the OECD Prices database.
#'
#' Returns the change on a year earlier in each country's own Consumer Price
#' Index, for all items. National indices differ in what they cover. For the
#' United Kingdom the OECD uses CPIH, which includes owner occupiers' housing
#' costs: 7.9% in 2022, where the headline CPI rose 9.1%. For inflation measured
#' the same way in every European country, use the harmonised index (HICP), for
#' example `ecb_hicp()` in the \pkg{readecb} package.
#'
#' The OECD has two tables, because countries are moving to a new classification
#' of spending (COICOP 2018). This function uses the older table where it has a
#' value, and the newer one for the years it lacks.
#'
#' A year is missing if the OECD gives no average for it. That is so for the
#' United States in 2025, where no CPI was published for October.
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
#'   \item{series}{`"CPI_INFLATION"` (character)}
#'   \item{value}{Annual CPI inflation rate (numeric)}
#'   \item{unit}{`"% change, year-on-year"` (character)}
#' }
#'
#' @examples
#' \donttest{
#' op <- options(readoecd.cache_dir = tempdir())
#' cpi <- try(get_oecd_cpi(c("AUS", "GBR", "USA"), start_year = 2000))
#' if (!inherits(cpi, "try-error")) head(cpi)
#' options(op)
#' }
#'
#' @family economic indicators
#' @export
get_oecd_cpi <- function(countries = "all", start_year = 1990, refresh = FALSE) {
  countries  <- validate_countries(countries)
  start_year <- validate_start_year(start_year)
  key <- "COUNTRIES.A.N.CPI.PA._T.N.GY"
  old <- oecd_fetch("OECD.SDD.TPS,DSD_PRICES@DF_PRICES_ALL,1.0", key,
                    "cpi", countries, start_year, refresh)
  new <- oecd_fetch("OECD.SDD.TPS,DSD_PRICES_COICOP2018@DF_PRICES_C2018_ALL,1.0", key,
                    "cpi", countries, start_year, refresh)
  oecd_result(cpi_join(old, new), countries, "CPI_INFLATION", "% change, year-on-year")
}

# Rows of the old table, then those of the new one for the countries and years
# that the old one lacks.
cpi_join <- function(old, new) {
  if (is.null(old) || is.null(new)) return(if (is.null(old)) new else old)
  keep <- c("REF_AREA", "Reference area", "TIME_PERIOD", "OBS_VALUE")
  old <- old[!is.na(old$OBS_VALUE), keep]
  new <- new[keep]
  id <- function(d) paste(d$REF_AREA, d$TIME_PERIOD)
  rbind(old, new[!id(new) %in% id(old), ])
}
