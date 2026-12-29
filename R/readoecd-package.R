#' Headline statistics for OECD countries
#'
#' Four of the most used series that the OECD publishes, for its 38 member
#' countries. Each function returns a data frame with one row for each country and
#' period:
#'
#' - [get_oecd_gdp()]: gross domestic product, by year
#' - [get_oecd_cpi()]: inflation, by year
#' - [get_oecd_unemployment()]: the unemployment rate, by month
#' - [get_oecd_tax()]: tax revenue as a share of GDP, by year
#'
#' [list_oecd_countries()] gives the country codes.
#'
#' The first call to a function downloads the whole series, for every country. It
#' is saved on your computer and used for a week, and then downloaded again.
#' [clear_oecd_cache()] deletes the saved files. If the OECD cannot be reached, the
#' last saved copy is used, with a warning that gives its date.
#'
#' This package is not made or endorsed by the OECD.
#'
#' @keywords internal
"_PACKAGE"

# cli's cli_abort(), cli_warn() and cli_inform() call rlang, which cli only suggests
#' @importFrom rlang abort
NULL
