# Get OECD education expenditure data

Downloads (and caches) expenditure on educational institutions as a
share of GDP for OECD member countries from the OECD's Education at a
Glance database.

## Usage

``` r
get_oecd_education(countries = "all", start_year = 1990, refresh = FALSE)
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

  `"EDU_EXPENDITURE"` (character)

- value:

  Expenditure on primary to tertiary education as a share of GDP
  (numeric)

- unit:

  `"% of GDP"` (character)

## Details

Covers primary to tertiary education (ISCED 1 to 8), from public,
private and international sources, in public and private institutions.
Early childhood education is not included. The figures come out about
three years after the year they describe. They are from the current
edition, which no longer gives some early years that older editions had.

## See also

Other social indicators:
[`get_oecd_health()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_health.md),
[`get_oecd_inequality()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_inequality.md)

## Examples

``` r
# \donttest{
op <- options(readoecd.cache_dir = tempdir())
edu <- try(get_oecd_education(c("AUS", "GBR", "USA"), start_year = 2000))
#> Downloading from OECD API...
if (!inherits(edu, "try-error")) head(edu)
#>   country   country_name year          series    value     unit
#> 1     AUS      Australia 2015 EDU_EXPENDITURE 5.929044 % of GDP
#> 2     AUS      Australia 2020 EDU_EXPENDITURE 5.981029 % of GDP
#> 3     AUS      Australia 2021 EDU_EXPENDITURE 5.818452 % of GDP
#> 4     AUS      Australia 2022 EDU_EXPENDITURE 5.393715 % of GDP
#> 5     AUS      Australia 2023 EDU_EXPENDITURE 5.568531 % of GDP
#> 6     GBR United Kingdom 2012 EDU_EXPENDITURE 5.947866 % of GDP
options(op)
# }
```
