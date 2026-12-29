# Unemployment rate

Monthly unemployment rates of OECD countries: people without a job who
are looking for one, as a share of the labour force. Seasonally
adjusted.

## Usage

``` r
get_oecd_unemployment(countries = "all", start_year = 2000, refresh = FALSE)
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

A data frame with one row for each country and month, and columns:

- country:

  Country code, ISO 3166-1 alpha-3 (character)

- country_name:

  Country name in English (character)

- period:

  Month, such as `"2026-09"` (character)

- series:

  `"Unemployment rate"` (character)

- value:

  Unemployment rate in per cent (numeric)

- unit:

  `"% of labour force"` (character)

- status:

  `NA` for an ordinary figure, or the OECD's mark: `"estimated"`,
  `"provisional"`, `"forecast"`, `"break"` or `"low reliability"`. Any
  other mark is given with the OECD's letter, such as `"other (S)"`
  (character)

A month with no figure has no row. If a country has none at all, or a
gap, or a break marked by the OECD, a message or warning says so.
Countries report at different speeds, so one whose figures stop early is
named only if it is more than three months behind most others.

## What the figures are

The rates come from labour force surveys, which use the International
Labour Organization's definition of unemployment, so they can be
compared between countries. The OECD labels them as ages 15 and over,
but takes them from national sources and Eurostat, whose ages differ a
little: 16 and over in the United Kingdom and the United States, and 15
to 74 in the European Union.

The figures for the United Kingdom, Chile and Costa Rica are averages of
three months, shown under the middle one, so they move more slowly than
the others. Before 1993 the UK figure differs from that of the Office
for National Statistics, by up to 1.2 points in 1984.

New Zealand and Switzerland are not in the OECD's monthly table. The
United States has no figure for October 2025, when the government
shutdown stopped the survey.

## See also

Other series:
[`get_oecd_cpi()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_cpi.md),
[`get_oecd_gdp()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_gdp.md),
[`get_oecd_tax()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_tax.md)

## Examples

``` r
# \donttest{
op <- options(readoecd.cache_dir = tempdir())
une <- try(get_oecd_unemployment(c("AUS", "GBR"), start_year = 2020))
#> Downloading unemployment rates from the OECD.
if (!inherits(une, "try-error")) {
  # The highest rate in 2020
  une2020 <- une[startsWith(une$period, "2020"), ]
  aggregate(value ~ country_name, une2020, max)
}
#>     country_name    value
#> 1      Australia 7.447644
#> 2 United Kingdom 5.300000
options(op)
# }
```
