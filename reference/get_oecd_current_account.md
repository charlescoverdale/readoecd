# Get OECD current account data

Downloads (and caches) the annual current account balance of OECD member
countries from the OECD Balance of Payments database.

## Usage

``` r
get_oecd_current_account(countries = "all", start_year = 1990, refresh = FALSE)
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

  `"CURRENT_ACCOUNT"` (character)

- value:

  Current account balance in millions of US dollars (numeric)

- unit:

  `"Millions USD (exchange rate)"` (character)

## Details

The balance is trade in goods and services, plus income earned abroad
and transfers, with the rest of the world. It is in millions of US
dollars at market exchange rates. A positive value is a surplus and a
negative value a deficit.

## See also

Other productivity and trade:
[`get_oecd_productivity()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_productivity.md)

## Examples

``` r
# \donttest{
op <- options(readoecd.cache_dir = tempdir())
ca <- try(get_oecd_current_account(c("AUS", "DEU", "USA"), start_year = 2000))
#> Downloading from OECD API...
if (!inherits(ca, "try-error")) head(ca)
#>   country country_name year          series     value
#> 1     AUS    Australia 2000 CURRENT_ACCOUNT -16903.97
#> 2     AUS    Australia 2001 CURRENT_ACCOUNT  -9367.18
#> 3     AUS    Australia 2002 CURRENT_ACCOUNT -17194.95
#> 4     AUS    Australia 2003 CURRENT_ACCOUNT -30483.25
#> 5     AUS    Australia 2004 CURRENT_ACCOUNT -43299.84
#> 6     AUS    Australia 2005 CURRENT_ACCOUNT -45631.86
#>                           unit
#> 1 Millions USD (exchange rate)
#> 2 Millions USD (exchange rate)
#> 3 Millions USD (exchange rate)
#> 4 Millions USD (exchange rate)
#> 5 Millions USD (exchange rate)
#> 6 Millions USD (exchange rate)
options(op)
# }
```
