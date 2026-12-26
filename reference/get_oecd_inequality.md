# Get OECD income inequality data

Downloads (and caches) the Gini coefficient of disposable income for
OECD member countries from the OECD Income Distribution Database.

## Usage

``` r
get_oecd_inequality(countries = "all", start_year = 1990, refresh = FALSE)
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

  `"GINI"` (character)

- value:

  Gini coefficient of disposable income (numeric)

- unit:

  `"Gini coefficient (0-1)"` (character)

## Details

The Gini coefficient runs from 0 (everyone has the same income) to 1
(one person has it all). Disposable income is household income after
taxes and transfers, adjusted for the size of the household. The figures
use the OECD's definition of income since 2012, for the whole
population.

Some countries changed their survey or method. Where the OECD publishes
both the old and the new figure for a year (France in 2020, for
example), this function returns the new one. Years before the change are
on the old basis, so a small step at that point need not be a real
change.

## See also

Other social indicators:
[`get_oecd_education()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_education.md),
[`get_oecd_health()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_health.md)

## Examples

``` r
# \donttest{
op <- options(readoecd.cache_dir = tempdir())
gini <- try(get_oecd_inequality(c("AUS", "GBR", "USA", "DNK"), start_year = 2000))
#> Downloading from OECD API...
if (!inherits(gini, "try-error")) head(gini)
#>   country country_name year series  value                   unit
#> 1     AUS    Australia 2012   GINI 0.3260 Gini coefficient (0-1)
#> 2     AUS    Australia 2014   GINI 0.3370 Gini coefficient (0-1)
#> 3     AUS    Australia 2016   GINI 0.3300 Gini coefficient (0-1)
#> 4     AUS    Australia 2018   GINI 0.3250 Gini coefficient (0-1)
#> 5     AUS    Australia 2020   GINI 0.3190 Gini coefficient (0-1)
#> 6     DNK      Denmark 2011   GINI 0.2505 Gini coefficient (0-1)
options(op)
# }
```
