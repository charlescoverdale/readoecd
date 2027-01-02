#' Consumer price inflation
#'
#' Annual inflation in OECD countries: the change in the average consumer price index
#' (CPI) on the year before, for all items. Poland is the exception: its figure is the
#' average of the twelve monthly rates on a year earlier. In recent years that is within
#' 0.4 points of the change in the average index. In 1990 it is 812 per cent, where
#' Statistics Poland has 586.
#'
#' @section What the figures are:
#' Each country's figure comes from its own national index, and national indices differ
#' in what they cover. For the United Kingdom the OECD uses CPIH, which includes the
#' costs of owning a home: 7.9% in 2022, when the headline CPI rose 9.1%. For
#' inflation measured in the same way in every European country, use the harmonised
#' index (HICP), for example with `ecb_hicp()` in the \pkg{readecb} package.
#'
#' The OECD has two tables, because countries are moving to a new classification of
#' spending (COICOP 2018). Japan, Mexico, Chile and Costa Rica have recent figures in
#' the new table only. Germany, the United Kingdom, the United States and others are in the
#' old one only. This function reads both, and takes the old table's figure where there
#' are two. They rarely differ by more than 0.1.
#'
#' The OECD has no figure for the United States for 2025, because no index was published
#' for October that year. The Bureau of Labor Statistics does have an average, from the
#' other eleven months: it is 2.6% higher than in 2024.
#'
#' @inheritParams get_oecd_gdp
#'
#' @return A data frame with one row for each country and year, and columns:
#' \describe{
#'   \item{country}{Country code, ISO 3166-1 alpha-3 (character)}
#'   \item{country_name}{Country name in English (character)}
#'   \item{year}{Calendar year (integer)}
#'   \item{series}{`"CPI_INFLATION"` (character)}
#'   \item{value}{Change on the year before, in per cent (numeric)}
#'   \item{unit}{`"% change, year-on-year"` (character)}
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
#' cpi <- try(get_oecd_cpi(c("AUS", "GBR", "USA"), start_year = 2020))
#' if (!inherits(cpi, "try-error")) head(cpi)
#' options(op)
#' }
#' @family series
#' @export
get_oecd_cpi <- function(countries = "all", start_year = 1990, refresh = FALSE) {
  asked <- check_request(countries, start_year, refresh)
  old <- oecd_table("cpi_1999", refresh)
  new <- oecd_table("cpi_2018", refresh)
  # Growth rates, so nothing has to be spliced where one table takes over
  new <- new[!paste(new$country, new$period) %in% paste(old$country, old$period), ]
  oecd_result(rbind(old, new), asked, "CPI_INFLATION", "% change, year-on-year")
}
