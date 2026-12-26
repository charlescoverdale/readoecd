# readoecd

[![CRAN
status](https://www.r-pkg.org/badges/version/readoecd)](https://CRAN.R-project.org/package=readoecd)
[![CRAN
downloads](https://cranlogs.r-pkg.org/badges/readoecd)](https://cran.r-project.org/package=readoecd)
[![Total
Downloads](https://cranlogs.r-pkg.org/badges/grand-total/readoecd)](https://CRAN.R-project.org/package=readoecd)
[![Lifecycle:
stable](https://img.shields.io/badge/lifecycle-stable-brightgreen.svg)](https://lifecycle.r-lib.org/articles/stages.html#stable)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)

**readoecd** downloads the OECD’s main economic and social indicators
into R as tidy data frames. Name the countries and the first year, and
you get one row for each country and year:

``` r

library(readoecd)

get_oecd_tax(c("DNK", "GBR", "USA"), start_year = 2024)
#>   country   country_name year      series    value     unit
#> 1     DNK        Denmark 2024 TAX_REVENUE 43.98756 % of GDP
#> 2     DNK        Denmark 2025 TAX_REVENUE 43.72453 % of GDP
#> 3     GBR United Kingdom 2024 TAX_REVENUE 33.84963 % of GDP
#> 4     GBR United Kingdom 2025 TAX_REVENUE 34.64657 % of GDP
#> 5     USA  United States 2024 TAX_REVENUE 25.45362 % of GDP
#> 6     USA  United States 2025 TAX_REVENUE 26.23355 % of GDP
```

You don’t need the OECD’s table names or dimension codes. Every function
returns the same columns, and downloads are kept for a week.

## Installation

``` r

install.packages("readoecd")

# Or install the development version from GitHub
# install.packages("remotes")
remotes::install_github("charlescoverdale/readoecd")
```

## How is this different from other packages?

[`OECD`](https://cran.r-project.org/package=OECD) by Eric Persson is a
general interface to every OECD table. The version on CRAN (0.2.5) was
written for the address the OECD closed in 2024, so install the updated
one from [GitHub](https://github.com/expersso/OECD).
[`rsdmx`](https://cran.r-project.org/package=rsdmx) reads the OECD and
many other providers. With both you choose the table and its codes
yourself, which is what you want for anything beyond the headline
series.

readoecd covers ten headline series, with those choices made and
documented.

## Functions

| Function | Returns | Unit |
|----|----|----|
| [`get_oecd_gdp()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_gdp.md) | Gross domestic product | USD million at PPP, current prices |
| [`get_oecd_cpi()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_cpi.md) | Inflation in each country’s own CPI, all items | % change on a year earlier |
| [`get_oecd_unemployment()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_unemployment.md) | Unemployment rate, monthly, seasonally adjusted | % of the labour force |
| [`get_oecd_tax()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_tax.md) | Total tax revenue, all levels of government | % of GDP |
| [`get_oecd_deficit()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_deficit.md) | General government net lending (negative is a deficit) | % of GDP |
| [`get_oecd_health()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_health.md) | Current health expenditure, all sources | % of GDP |
| [`get_oecd_education()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_education.md) | Expenditure on primary to tertiary institutions, all sources | % of GDP |
| [`get_oecd_inequality()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_inequality.md) | Gini coefficient of disposable income | 0 to 1 |
| [`get_oecd_productivity()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_productivity.md) | GDP per hour worked | USD at PPP, constant prices |
| [`get_oecd_current_account()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_current_account.md) | Current account balance | USD million, market exchange rates |
| [`list_oecd_countries()`](https://charlescoverdale.github.io/readoecd/reference/list_oecd_countries.md) | The 38 members and their codes |  |
| [`check_oecd_api()`](https://charlescoverdale.github.io/readoecd/reference/check_oecd_api.md) | Whether the OECD’s service is up |  |
| [`clear_oecd_cache()`](https://charlescoverdale.github.io/readoecd/reference/clear_oecd_cache.md) | Deletes downloaded files |  |

Each `get_oecd_*()` function takes `countries` (ISO3 codes, or `"all"`),
`start_year` and `refresh`. For another cut of the data, such as tax by
type or unemployment by age, browse the [OECD Data
Explorer](https://data-explorer.oecd.org) and use one of the general
packages above.

## Examples

### Inflation after the pandemic

``` r

cpi <- get_oecd_cpi(c("AUS", "DEU", "GBR", "JPN", "USA"), start_year = 2019)

# One row for each country, one column for each year
wide <- function(x) with(x, tapply(round(value, 1), list(country_name, year), sum))
wide(cpi)
#>                2019 2020 2021 2022 2023 2024 2025
#> Australia       1.6  0.8  2.9  6.6  5.6  3.2  2.9
#> Germany         1.4  0.1  3.1  6.9  5.9  2.3  2.2
#> Japan           0.5  0.0 -0.2  2.5  3.3  2.7  3.2
#> United Kingdom  1.7  1.0  2.5  7.9  6.8  3.3  3.9
#> United States   1.8  1.2  4.7  8.0  4.1  2.9   NA
```

The OECD has no 2025 average for the United States, which published no
CPI for October 2025.

These are national indices, which differ in what they cover. For the
United Kingdom the OECD uses CPIH (7.9% in 2022), not the headline CPI
(9.1%).

### Fiscal positions in the pandemic

``` r

deficit <- get_oecd_deficit(c("AUS", "DEU", "GBR", "USA"), start_year = 2018)
wide(deficit)
#>                2018 2019  2020  2021 2022 2023 2024 2025
#> Australia      -1.3 -6.7  -8.1  -4.3 -1.7 -1.6 -2.8 -3.6
#> Germany         1.9  1.3  -4.3  -3.2 -1.9 -2.2 -2.7 -2.9
#> United Kingdom -2.2 -2.3 -12.9  -7.4 -4.5 -6.1 -5.9 -5.3
#> United States  -6.1 -6.7 -15.0 -12.0 -3.7 -7.9 -8.0 -6.5
```

### Who produces most in an hour of work?

``` r

prod <- get_oecd_productivity("all", start_year = 2015)
latest <- prod[prod$year == 2024, ]
head(latest[order(-latest$value), c("country_name", "year", "value", "unit")], 5)
#>     country_name year     value                          unit
#> 206      Ireland 2024 136.60310 USD PPP per hour, 2020 prices
#> 283   Luxembourg 2024 107.98288 USD PPP per hour, 2020 prices
#> 327       Norway 2024  99.66981 USD PPP per hour, 2020 prices
#> 118      Denmark 2024  93.51063 USD PPP per hour, 2020 prices
#> 32       Belgium 2024  90.94397 USD PPP per hour, 2020 prices
```

GDP per hour is inflated in Ireland and Luxembourg by multinational
firms and cross-border workers.

### How unequal are incomes?

Countries report in different years. Take the latest for each:

``` r

gini <- get_oecd_inequality("all", start_year = 2015)
latest <- do.call(rbind, lapply(split(gini, gini$country), tail, 1))
ranked <- latest[order(latest$value), c("country_name", "year", "value")]
print(head(ranked, 3), row.names = FALSE)
#>     country_name year     value
#>  Slovak Republic 2024 0.2347672
#>          Belgium 2024 0.2437413
#>          Iceland 2019 0.2467949
print(tail(ranked, 3), row.names = FALSE)
#>  country_name year     value
#>       Türkiye 2024 0.4275310
#>         Chile 2024 0.4423801
#>    Costa Rica 2025 0.4576662
```

### Surpluses and deficits with the rest of the world

``` r

ca <- get_oecd_current_account("all", start_year = 2015)
latest <- ca[ca$year == 2024, ]
latest <- latest[order(-latest$value), c("country_name", "year", "value")]
print(head(latest, 3), row.names = FALSE)
#>  country_name year    value
#>       Germany 2024 275915.3
#>         Japan 2024 192547.7
#>       Ireland 2024 103633.2
print(tail(latest, 3), row.names = FALSE)
#>    country_name year       value
#>       Australia 2024   -47345.19
#>  United Kingdom 2024  -107671.30
#>   United States 2024 -1198621.00
```

## Missing countries

The OECD does not have every series for every member. If a country you
name has nothing, a warning says so. With `"all"`, a message lists the
members that are missing:

``` r

une <- get_oecd_unemployment("all", start_year = 2020)
#> The OECD has no data for New Zealand and Switzerland in this table and period.
```

## Caching

Downloads are kept in `tools::R_user_dir("readoecd", "cache")` for 7
days, then fetched again so that revisions come through. Set
`options(readoecd.cache_ttl = )` to another number of hours, use
`refresh = TRUE` to download again now, or
[`clear_oecd_cache()`](https://charlescoverdale.github.io/readoecd/reference/clear_oecd_cache.md)
to delete them all. The OECD allows about 60 downloads an hour.

## If a function stops working

The OECD moves its tables from time to time, and often leaves the old
one online without updating it. A weekly test checks that every series
here is recent and matches published figures. If you find a problem
first, please [open an
issue](https://github.com/charlescoverdale/readoecd/issues).

## Related packages

| Package | Description |
|----|----|
| [`ons`](https://github.com/charlescoverdale/ons) | UK Office for National Statistics data |
| [`fred`](https://github.com/charlescoverdale/fred) | US Federal Reserve (FRED) data |
| [`readecb`](https://github.com/charlescoverdale/readecb) | European Central Bank data |
| [`comtrade`](https://github.com/charlescoverdale/comtrade) | UN Comtrade bilateral trade data |
| [`inflationkit`](https://github.com/charlescoverdale/inflationkit) | Inflation analysis (decomposition, persistence, Phillips curve) |
| [`inequality`](https://github.com/charlescoverdale/inequality) | Inequality and poverty measurement |
| [`nowcast`](https://github.com/charlescoverdale/nowcast) | Economic nowcasting |
| [`readimf`](https://github.com/charlescoverdale/readimf) | IMF data (IFS, WEO, COFER, Direction of Trade) |

## Keywords

OECD, SDMX, international economic data, GDP, inflation, unemployment,
tax, education, health, inequality, productivity, OECD Data Explorer,
open data, cross-country comparison, R package

## License

MIT
