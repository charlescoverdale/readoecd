#' Tax revenue
#'
#' Annual tax revenue of OECD countries as a share of GDP, from the OECD's Revenue
#' Statistics.
#'
#' @section What the figures are:
#' All taxes, at every level of government, including compulsory social security
#' contributions. National figures may count other things as taxes.
#'
#' The OECD publishes a new edition late each year, and revises earlier years. Figures
#' for the latest year are preliminary, and some countries (Australia and Japan in the
#' 2026 edition) have none yet.
#'
#' Most countries report calendar years. For Australia and New Zealand the year starts
#' in July, so 2023 is July 2023 to June 2024. Japan's starts in April.
#'
#' @inheritParams get_oecd_gdp
#'
#' @return A data frame with one row for each country and year, and columns:
#' \describe{
#'   \item{country}{Country code, ISO 3166-1 alpha-3 (character)}
#'   \item{country_name}{Country name in English (character)}
#'   \item{year}{Year (integer)}
#'   \item{series}{`"TAX_REVENUE"` (character)}
#'   \item{value}{Tax revenue in per cent of GDP (numeric)}
#'   \item{unit}{`"% of GDP"` (character)}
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
#' tax <- try(get_oecd_tax(c("DNK", "GBR", "USA"), start_year = 2022))
#' if (!inherits(tax, "try-error")) tax
#' options(op)
#' }
#' @family series
#' @export
get_oecd_tax <- function(countries = "all", start_year = 1990, refresh = FALSE) {
  asked <- check_request(countries, start_year, refresh)
  oecd_result(oecd_table("tax", refresh), asked, "TAX_REVENUE", "% of GDP")
}
