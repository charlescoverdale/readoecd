# Get OECD government deficit data

Downloads (and caches) general government net lending or borrowing as a
share of GDP for OECD member countries from the OECD National Accounts
database.

## Usage

``` r
get_oecd_deficit(countries = "all", start_year = 1990, refresh = FALSE)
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

  `"GOVT_NET_LENDING"` (character)

- value:

  Net lending as a share of GDP. Positive is a surplus, negative a
  deficit (numeric)

- unit:

  `"% of GDP"` (character)

## Details

This is what government receives minus what it spends, as the System of
National Accounts defines it. A positive value is a surplus and a
negative value a deficit. It covers central, state and local government
and social security funds.

## See also

Other fiscal:
[`get_oecd_tax()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_tax.md)

## Examples

``` r
# \donttest{
op <- options(readoecd.cache_dir = tempdir())
deficit <- try(get_oecd_deficit(c("AUS", "GBR", "USA"), start_year = 2000))
#> Downloading from OECD API...
if (!inherits(deficit, "try-error")) head(deficit)
#>   country country_name year           series      value     unit
#> 1     AUS    Australia 2000 GOVT_NET_LENDING -1.3383744 % of GDP
#> 2     AUS    Australia 2001 GOVT_NET_LENDING -0.7782497 % of GDP
#> 3     AUS    Australia 2002 GOVT_NET_LENDING  0.6763570 % of GDP
#> 4     AUS    Australia 2003 GOVT_NET_LENDING  0.7638668 % of GDP
#> 5     AUS    Australia 2004 GOVT_NET_LENDING  0.8966781 % of GDP
#> 6     AUS    Australia 2005 GOVT_NET_LENDING  1.5700472 % of GDP
options(op)
# }
```
