# Get OECD productivity data

Downloads (and caches) labour productivity for OECD member countries
from the OECD Productivity Database.

## Usage

``` r
get_oecd_productivity(countries = "all", start_year = 1990, refresh = FALSE)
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

  `"GDP_PER_HOUR"` (character)

- value:

  GDP per hour worked (numeric)

- unit:

  `"USD PPP per hour, 2020 prices"` (character)

## Details

Returns GDP per hour worked, in US dollars at the purchasing power
parities and prices of one base year (2020 at the time of writing).
Changes over time are therefore changes in volume, without inflation.

## See also

Other productivity and trade:
[`get_oecd_current_account()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_current_account.md)

## Examples

``` r
# \donttest{
op <- options(readoecd.cache_dir = tempdir())
prod <- try(get_oecd_productivity(c("AUS", "GBR", "USA"), start_year = 2000))
#> Downloading from OECD API...
if (!inherits(prod, "try-error")) head(prod)
#>   country country_name year       series    value                          unit
#> 1     AUS    Australia 2000 GDP_PER_HOUR 53.95722 USD PPP per hour, 2020 prices
#> 2     AUS    Australia 2001 GDP_PER_HOUR 55.98626 USD PPP per hour, 2020 prices
#> 3     AUS    Australia 2002 GDP_PER_HOUR 56.49016 USD PPP per hour, 2020 prices
#> 4     AUS    Australia 2003 GDP_PER_HOUR 58.05914 USD PPP per hour, 2020 prices
#> 5     AUS    Australia 2004 GDP_PER_HOUR 58.23817 USD PPP per hour, 2020 prices
#> 6     AUS    Australia 2005 GDP_PER_HOUR 58.71849 USD PPP per hour, 2020 prices
options(op)
# }
```
