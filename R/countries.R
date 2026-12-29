#' List OECD member countries
#'
#' The 38 members of the OECD, with the three-letter codes that the other functions
#' take. Works without a connection.
#'
#' @return A data frame with one row for each country, and columns:
#' \describe{
#'   \item{iso3}{Country code, ISO 3166-1 alpha-3 (character)}
#'   \item{name}{Name in English, as the OECD writes it (character)}
#' }
#'
#' @examples
#' members <- list_oecd_countries()
#' head(members)
#'
#' # Find a code
#' members[grepl("Korea", members$name), ]
#' @export
list_oecd_countries <- function() {
  data.frame(
    iso3 = c(
      "AUS", "AUT", "BEL", "CAN", "CHL", "COL", "CRI", "CZE",
      "DNK", "EST", "FIN", "FRA", "DEU", "GRC", "HUN", "ISL",
      "IRL", "ISR", "ITA", "JPN", "KOR", "LVA", "LTU", "LUX",
      "MEX", "NLD", "NZL", "NOR", "POL", "PRT", "SVK", "SVN",
      "ESP", "SWE", "CHE", "TUR", "GBR", "USA"
    ),
    name = c(
      "Australia", "Austria", "Belgium", "Canada", "Chile", "Colombia",
      "Costa Rica", "Czechia", "Denmark", "Estonia", "Finland",
      "France", "Germany", "Greece", "Hungary", "Iceland", "Ireland",
      "Israel", "Italy", "Japan", "Korea", "Latvia", "Lithuania",
      "Luxembourg", "Mexico", "Netherlands", "New Zealand", "Norway",
      "Poland", "Portugal", "Slovak Republic", "Slovenia", "Spain",
      "Sweden", "Switzerland", "T\u00fcrkiye", "United Kingdom", "United States"
    ),
    stringsAsFactors = FALSE
  )
}
