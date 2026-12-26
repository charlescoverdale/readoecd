# Get OECD unemployment rates

Downloads (and caches) monthly harmonised unemployment rates for OECD
member countries from the OECD Labour Force Statistics database.

## Usage

``` r
get_oecd_unemployment(countries = "all", start_year = 2000, refresh = FALSE)
```

## Arguments

- countries:

  Character vector of ISO 3166-1 alpha-3 country codes, or `"all"` for
  every OECD member. Defaults to `"all"`. Run
  [`list_oecd_countries()`](https://charlescoverdale.github.io/readoecd/reference/list_oecd_countries.md)
  to see the codes. If the OECD has nothing for a country, the function
  says so and returns the rest.

- start_year:

  Numeric. Earliest year to include. Defaults to `2000`.

- refresh:

  Logical. If `TRUE`, download again even if a cached copy exists.
  Defaults to `FALSE`.

## Value

A data frame with one row per country and month, and columns:

- country:

  ISO 3166-1 alpha-3 country code (character)

- country_name:

  English country name, as the OECD writes it (character)

- period:

  Calendar month in `"YYYY-MM"` format (character)

- series:

  `"Unemployment rate"` (character)

- value:

  Unemployment rate as a percentage of the labour force (numeric)

- unit:

  `"% of labour force"` (character)

## Details

Returns the seasonally adjusted unemployment rate as a percentage of the
labour force, for everyone aged 15 and over. The OECD has no monthly
rate for New Zealand or Switzerland, which report by quarter.

## See also

Other economic indicators:
[`get_oecd_cpi()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_cpi.md),
[`get_oecd_gdp()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_gdp.md)

## Examples

``` r
# \donttest{
op <- options(readoecd.cache_dir = tempdir())
une <- try(get_oecd_unemployment(c("AUS", "GBR"), start_year = 2020))
#> Downloading from OECD API...
if (!inherits(une, "try-error")) {
  # Average rate in 2020
  une2020 <- une[startsWith(une$period, "2020"), ]
  aggregate(value ~ country_name, une2020, mean)
}
#>     country_name    value
#> 1      Australia 6.482925
#> 2 United Kingdom 4.600000
options(op)
# }
```
