# Get OECD GDP data

Downloads (and caches) annual gross domestic product (GDP) for OECD
member countries from the OECD National Accounts database.

## Usage

``` r
get_oecd_gdp(countries = "all", start_year = 1990, refresh = FALSE)
```

## Arguments

- countries:

  Character vector of ISO 3166-1 alpha-3 country codes, or `"all"` for
  every OECD member. Defaults to `"all"`. Run
  [`list_oecd_countries()`](https://charlescoverdale.github.io/readoecd/reference/list_oecd_countries.md)
  to see the codes. If the OECD has nothing for a country, the function
  says so and returns the rest.

- start_year:

  Numeric. Earliest year to include. Defaults to `1990`.

- refresh:

  Logical. If `TRUE`, download again even if a cached copy exists.
  Defaults to `FALSE`.

## Value

A data frame with one row per country and year, and columns:

- country:

  ISO 3166-1 alpha-3 country code (character)

- country_name:

  English country name, as the OECD writes it (character)

- year:

  Calendar year (integer)

- series:

  `"GDP"` (character)

- value:

  GDP in millions of US dollars (numeric)

- unit:

  `"Millions USD PPP, current prices"` (character)

## Details

GDP is at current prices and converted to US dollars with purchasing
power parities (PPPs), so countries can be compared in any one year. It
includes inflation, so it is not a measure of real growth.

## See also

Other economic indicators:
[`get_oecd_cpi()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_cpi.md),
[`get_oecd_unemployment()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_unemployment.md)

## Examples

``` r
# \donttest{
op <- options(readoecd.cache_dir = tempdir())
gdp <- try(get_oecd_gdp(c("AUS", "GBR", "USA"), start_year = 2010))
#> Downloading from OECD API...
if (!inherits(gdp, "try-error")) {
  # The latest year, largest first
  latest <- gdp[gdp$year == max(gdp$year), ]
  latest[order(-latest$value), c("country_name", "year", "value")]
}
#>      country_name year    value
#> 48  United States 2025 30861292
#> 32 United Kingdom 2025  4496301
#> 16      Australia 2025  2100512
options(op)
# }
```
