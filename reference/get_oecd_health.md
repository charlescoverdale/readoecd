# Get OECD health expenditure data

Downloads (and caches) current expenditure on health as a share of GDP
for OECD member countries from the System of Health Accounts.

## Usage

``` r
get_oecd_health(countries = "all", start_year = 1990, refresh = FALSE)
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

  `"HEALTH_EXPENDITURE"` (character)

- value:

  Current health expenditure as a share of GDP (numeric)

- unit:

  `"% of GDP"` (character)

## Details

Covers spending on health care goods and services from every source:
government, compulsory and voluntary insurance, and what patients pay
themselves. It leaves out investment in buildings and equipment. The
latest year is an early estimate.

## See also

Other social indicators:
[`get_oecd_education()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_education.md),
[`get_oecd_inequality()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_inequality.md)

## Examples

``` r
# \donttest{
op <- options(readoecd.cache_dir = tempdir())
health <- try(get_oecd_health(c("AUS", "GBR", "USA"), start_year = 2000))
#> Downloading from OECD API...
if (!inherits(health, "try-error")) head(health)
#>   country country_name year             series value     unit
#> 1     AUS    Australia 2000 HEALTH_EXPENDITURE 7.574 % of GDP
#> 2     AUS    Australia 2001 HEALTH_EXPENDITURE 7.661 % of GDP
#> 3     AUS    Australia 2002 HEALTH_EXPENDITURE 7.859 % of GDP
#> 4     AUS    Australia 2003 HEALTH_EXPENDITURE 7.864 % of GDP
#> 5     AUS    Australia 2004 HEALTH_EXPENDITURE 8.070 % of GDP
#> 6     AUS    Australia 2005 HEALTH_EXPENDITURE 7.951 % of GDP
options(op)
# }
```
