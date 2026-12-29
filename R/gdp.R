#' Gross domestic product
#'
#' Annual GDP of OECD countries, in US dollars, from the OECD's Annual National
#' Accounts.
#'
#' @section What the figures are:
#' Amounts in national currency are turned into dollars with purchasing power parities
#' (PPPs), which allow for the difference in price levels between countries. That makes
#' the size of economies comparable within one year. The figures are at current prices,
#' so growth from one year to the next includes inflation. For real growth, use a
#' volume series.
#'
#' Most countries report calendar years. Australia's year starts in July, so 2023 is
#' July 2023 to June 2024. New Zealand's starts in April. The World Bank files that
#' Australian year under 2024, and its figure in dollars is not quite the same.
#'
#' For many countries, figures before 1995 are the OECD's estimates. The latest years
#' are often provisional and are revised later.
#'
#' @param countries Three-letter codes of OECD members, such as `c("AUS", "GBR")`, or
#'   `"all"`. [list_oecd_countries()] gives the codes.
#' @param start_year The first year to return.
#' @param refresh `TRUE` downloads the figures again, even if there is a saved copy
#'   from the last 7 days.
#'
#' @return A data frame with one row for each country and year, and columns:
#' \describe{
#'   \item{country}{Country code, ISO 3166-1 alpha-3 (character)}
#'   \item{country_name}{Country name in English (character)}
#'   \item{year}{Year (integer)}
#'   \item{series}{`"GDP"` (character)}
#'   \item{value}{GDP in millions of US dollars (numeric)}
#'   \item{unit}{`"Millions USD PPP, current prices"` (character)}
#'   \item{status}{`NA` for an ordinary figure, or the OECD's mark: `"estimated"`,
#'     `"provisional"`, `"forecast"`, `"break"` or `"low reliability"`. Any other mark is
#'     given with the OECD's letter, such as `"other (S)"` (character)}
#' }
#' A year with no figure has no row. If a country has none at all, or a gap, or a break
#' marked by the OECD, a message or warning says so.
#'
#' @examples
#' \donttest{
#' op <- options(readoecd.cache_dir = tempdir())
#' gdp <- try(get_oecd_gdp(c("AUS", "GBR", "USA"), start_year = 2010))
#' if (!inherits(gdp, "try-error")) tail(gdp)
#' options(op)
#' }
#' @family series
#' @export
get_oecd_gdp <- function(countries = "all", start_year = 1990, refresh = FALSE) {
  asked <- check_request(countries, start_year, refresh)
  oecd_result(oecd_table("gdp", refresh), asked, "GDP", "Millions USD PPP, current prices")
}
