# Gross domestic product

Annual GDP of OECD countries, in US dollars, from the OECD's Annual
National Accounts.

## Usage

``` r
get_oecd_gdp(countries = "all", start_year = 1990, refresh = FALSE)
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

  `"GDP"` (character)

- value:

  GDP in millions of US dollars (numeric)

- unit:

  `"Millions USD PPP, current prices"` (character)

- status:

  `NA` for an ordinary figure, or the OECD's mark: `"estimated"`,
  `"provisional"`, `"forecast"`, `"break"` or `"low reliability"`. Any
  other mark is given with the OECD's letter, such as `"other (S)"`
  (character)

A year with no figure has no row. If a country has none at all, or a
gap, or a break marked by the OECD, a message or warning says so.

## What the figures are

Amounts in national currency are turned into dollars with purchasing
power parities (PPPs), which allow for the difference in price levels
between countries. That makes the size of economies comparable within
one year. The figures are at current prices, so growth from one year to
the next includes inflation. For real growth, use a volume series.

Most countries report calendar years. Australia's year starts in July,
so 2023 is July 2023 to June 2024. New Zealand's starts in April. The
World Bank files that Australian year under 2024, and its figure in
dollars is not quite the same.

For many countries, figures before 1995 are the OECD's estimates. The
latest years are often provisional and are revised later.

## See also

Other series:
[`get_oecd_cpi()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_cpi.md),
[`get_oecd_tax()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_tax.md),
[`get_oecd_unemployment()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_unemployment.md)

## Examples

``` r
# \donttest{
op <- options(readoecd.cache_dir = tempdir())
gdp <- try(get_oecd_gdp(c("AUS", "GBR", "USA"), start_year = 2010))
#> Downloading GDP from the OECD.
if (!inherits(gdp, "try-error")) tail(gdp)
#>    country  country_name year series    value                             unit
#> 43     USA United States 2020    GDP 21375281 Millions USD PPP, current prices
#> 44     USA United States 2021    GDP 23745848 Millions USD PPP, current prices
#> 45     USA United States 2022    GDP 26059709 Millions USD PPP, current prices
#> 46     USA United States 2023    GDP 27825886 Millions USD PPP, current prices
#> 47     USA United States 2024    GDP 29380991 Millions USD PPP, current prices
#> 48     USA United States 2025    GDP 30861292 Millions USD PPP, current prices
#>    status
#> 43   <NA>
#> 44   <NA>
#> 45   <NA>
#> 46   <NA>
#> 47   <NA>
#> 48   <NA>
options(op)
# }
```
