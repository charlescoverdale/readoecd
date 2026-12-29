#' Unemployment rate
#'
#' Monthly unemployment rates of OECD countries: people without a job who are looking
#' for one, as a share of the labour force. Seasonally adjusted.
#'
#' @section What the figures are:
#' The rates come from labour force surveys, which use the International Labour
#' Organization's definition of unemployment, so they can be compared between
#' countries. The OECD labels them as ages 15 and over, but takes them from national
#' sources and Eurostat, whose ages differ a little: 16 and over in the United Kingdom
#' and the United States, and 15 to 74 in the European Union.
#'
#' The figures for the United Kingdom, Chile and Costa Rica are averages of three months,
#' shown under the middle one, so they move more slowly than the others. Before 1993 the
#' UK figure differs from that of the Office for National Statistics, by up to 1.2 points
#' in 1984.
#'
#' New Zealand and Switzerland are not in the OECD's monthly table. The United States
#' has no figure for October 2025, when the government shutdown stopped the survey.
#'
#' @inheritParams get_oecd_gdp
#'
#' @return A data frame with one row for each country and month, and columns:
#' \describe{
#'   \item{country}{Country code, ISO 3166-1 alpha-3 (character)}
#'   \item{country_name}{Country name in English (character)}
#'   \item{period}{Month, such as `"2026-09"` (character)}
#'   \item{series}{`"Unemployment rate"` (character)}
#'   \item{value}{Unemployment rate in per cent (numeric)}
#'   \item{unit}{`"% of labour force"` (character)}
#'   \item{status}{`NA` for an ordinary figure, or the OECD's mark: `"estimated"`,
#'     `"provisional"`, `"forecast"`, `"break"` or `"low reliability"`. Any other mark is
#'     given with the OECD's letter, such as `"other (S)"` (character)}
#' }
#' A month with no figure has no row. If a country has none at all, or a gap, or a break
#' marked by the OECD, a message or warning says so. Countries report at different speeds,
#' so one whose figures stop early is named only if it is more than three months behind
#' most others.
#'
#' @examples
#' \donttest{
#' op <- options(readoecd.cache_dir = tempdir())
#' une <- try(get_oecd_unemployment(c("AUS", "GBR"), start_year = 2020))
#' if (!inherits(une, "try-error")) {
#'   # The highest rate in 2020
#'   une2020 <- une[startsWith(une$period, "2020"), ]
#'   aggregate(value ~ country_name, une2020, max)
#' }
#' options(op)
#' }
#' @family series
#' @export
get_oecd_unemployment <- function(countries = "all", start_year = 2000, refresh = FALSE) {
  asked <- check_request(countries, start_year, refresh)
  oecd_result(oecd_table("unemployment", refresh), asked, "Unemployment rate", "% of labour force",
              period = "period")
}
