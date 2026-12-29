# Tax revenue

Annual tax revenue of OECD countries as a share of GDP, from the OECD's
Revenue Statistics.

## Usage

``` r
get_oecd_tax(countries = "all", start_year = 1990, refresh = FALSE)
```

## Arguments

- countries:

  Three-letter codes of OECD members, such as `c("AUS", "GBR")`, or
  `"all"`.
  [`list_oecd_countries()`](https://charlescoverdale.github.io/readoecd/reference/list_oecd_countries.md)
  gives the codes.

- start_year:

  The first year to return.

- refresh:

  `TRUE` downloads the figures again, even if there is a saved copy from
  the last 7 days.

## Value

A data frame with one row for each country and year, and columns:

- country:

  Country code, ISO 3166-1 alpha-3 (character)

- country_name:

  Country name in English (character)

- year:

  Year (integer)

- series:

  `"TAX_REVENUE"` (character)

- value:

  Tax revenue in per cent of GDP (numeric)

- unit:

  `"% of GDP"` (character)

- status:

  `NA` for an ordinary figure, or the OECD's mark: `"estimated"`,
  `"provisional"`, `"forecast"`, `"break"` or `"low reliability"`. Any
  other mark is given with the OECD's letter, such as `"other (S)"`
  (character)

A year with no figure has no row. If a country has none at all, or a
gap, or a break marked by the OECD, a message or warning says so.

## What the figures are

All taxes, at every level of government, including compulsory social
security contributions. National figures may count other things as
taxes.

The OECD publishes a new edition late each year, and revises earlier
years. Figures for the latest year are preliminary, and some countries
(Australia and Japan in the 2026 edition) have none yet.

Most countries report calendar years. For Australia and New Zealand the
year starts in July, so 2023 is July 2023 to June 2024. Japan's starts
in April.

## See also

Other series:
[`get_oecd_cpi()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_cpi.md),
[`get_oecd_gdp()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_gdp.md),
[`get_oecd_unemployment()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_unemployment.md)

## Examples

``` r
# \donttest{
op <- options(readoecd.cache_dir = tempdir())
tax <- try(get_oecd_tax(c("DNK", "GBR", "USA"), start_year = 2022))
#> Downloading tax revenue from the OECD.
if (!inherits(tax, "try-error")) tax
#>    country   country_name year      series    value     unit status
#> 1      DNK        Denmark 2022 TAX_REVENUE 42.05492 % of GDP   <NA>
#> 2      DNK        Denmark 2023 TAX_REVENUE 44.15948 % of GDP   <NA>
#> 3      DNK        Denmark 2024 TAX_REVENUE 43.98756 % of GDP   <NA>
#> 4      DNK        Denmark 2025 TAX_REVENUE 43.72453 % of GDP   <NA>
#> 5      GBR United Kingdom 2022 TAX_REVENUE 34.40900 % of GDP   <NA>
#> 6      GBR United Kingdom 2023 TAX_REVENUE 34.41057 % of GDP   <NA>
#> 7      GBR United Kingdom 2024 TAX_REVENUE 33.84963 % of GDP   <NA>
#> 8      GBR United Kingdom 2025 TAX_REVENUE 34.64657 % of GDP   <NA>
#> 9      USA  United States 2022 TAX_REVENUE 28.01106 % of GDP   <NA>
#> 10     USA  United States 2023 TAX_REVENUE 25.27149 % of GDP   <NA>
#> 11     USA  United States 2024 TAX_REVENUE 25.45362 % of GDP   <NA>
#> 12     USA  United States 2025 TAX_REVENUE 26.23355 % of GDP   <NA>
options(op)
# }
```
