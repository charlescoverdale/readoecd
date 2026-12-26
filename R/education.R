# Education at a Glance, finance indicators. Key:
# REF_AREA . MEASURE . EDUCATION_LEV . EXP_SOURCE . EXP_DESTINATION .
# EXPENDITURE_TYPE . PRICE_BASE . UNIT_MEASURE . Q_SHEET. ISCED11_1T8 is primary
# to tertiary, _T all sources of money, INST_EDU public and private institutions
# together, and DIR_EXP spending on the institutions.
#
# The OECD also leaves DF_UOE_INDIC_FIN_GDP online, which stops at 2020.

#' Get OECD education expenditure data
#'
#' Downloads (and caches) expenditure on educational institutions as a share of
#' GDP for OECD member countries from the OECD's Education at a Glance database.
#'
#' Covers primary to tertiary education (ISCED 1 to 8), from public, private and
#' international sources, in public and private institutions. Early childhood
#' education is not included. The figures come out about three years after the
#' year they describe. They are from the current edition, which no longer gives
#' some early years that older editions had.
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
#'   \item{series}{`"EDU_EXPENDITURE"` (character)}
#'   \item{value}{Expenditure on primary to tertiary education as a share of GDP (numeric)}
#'   \item{unit}{`"% of GDP"` (character)}
#' }
#'
#' @examples
#' \donttest{
#' op <- options(readoecd.cache_dir = tempdir())
#' edu <- try(get_oecd_education(c("AUS", "GBR", "USA"), start_year = 2000))
#' if (!inherits(edu, "try-error")) head(edu)
#' options(op)
#' }
#'
#' @family social indicators
#' @export
get_oecd_education <- function(countries = "all", start_year = 1990, refresh = FALSE) {
  countries  <- validate_countries(countries)
  start_year <- validate_start_year(start_year)
  df <- oecd_fetch("OECD.EDU.IMEP,DSD_EAG_UOE_FIN@DF_UOE_FIN_INDIC_SOURCE_NATURE,3.2",
                   "COUNTRIES.EXP.ISCED11_1T8._T.INST_EDU.DIR_EXP._Z.PT_B1GQ.",
                   "edu", countries, start_year, refresh)
  oecd_result(df, countries, "EDU_EXPENDITURE", "% of GDP")
}
