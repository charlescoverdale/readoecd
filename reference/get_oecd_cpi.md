# Consumer price inflation

Annual inflation in OECD countries: the change in the average consumer
price index (CPI) on the year before, for all items. Poland is the
exception: its figure is the average of the twelve monthly rates on a
year earlier. In recent years that is within 0.4 points of the change in
the average index. In 1990 it is 812 per cent, where Statistics Poland
has 586.

## Usage

``` r
get_oecd_cpi(countries = "all", start_year = 1990, refresh = FALSE)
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

  Calendar year (integer)

- series:

  `"CPI_INFLATION"` (character)

- value:

  Change on the year before, in per cent (numeric)

- unit:

  `"% change, year-on-year"` (character)

- status:

  `NA` for an ordinary figure, or the OECD's mark: `"estimated"`,
  `"provisional"`, `"forecast"`, `"break"` or `"low reliability"`. Any
  other mark is given with the OECD's letter, such as `"other (S)"`
  (character)

A year with no figure has no row. If a country has none at all, or a
gap, or a break marked by the OECD, a message or warning says so.

## What the figures are

Each country's figure comes from its own national index, and national
indices differ in what they cover. For the United Kingdom the OECD uses
CPIH, which includes the costs of owning a home: 7.9% in 2022, when the
headline CPI rose 9.1%. For inflation measured in the same way in every
European country, use the harmonised index (HICP), for example with
`ecb_hicp()` in the readecb package.

The OECD has two tables, because countries are moving to a new
classification of spending (COICOP 2018). Japan, Mexico, Chile and Costa
Rica have recent figures in the new table only. Germany, the United
Kingdom, the United States and others are in the old one only. This
function reads both, and takes the old table's figure where there are
two. They rarely differ by more than 0.1.

The OECD has no figure for the United States for 2025, because no index
was published for October that year. The Bureau of Labor Statistics does
have an average, from the other eleven months: it is 2.6% higher than in
2024.

## See also

Other series:
[`get_oecd_gdp()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_gdp.md),
[`get_oecd_tax()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_tax.md),
[`get_oecd_unemployment()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_unemployment.md)

## Examples

``` r
# \donttest{
op <- options(readoecd.cache_dir = tempdir())
cpi <- try(get_oecd_cpi(c("AUS", "GBR", "USA"), start_year = 2020))
#> Downloading consumer prices (COICOP 1999) from the OECD.
#> Downloading consumer prices (COICOP 2018) from the OECD.
#> Most countries' figures go up to 2025.
#> They stop earlier for United States (2024).
if (!inherits(cpi, "try-error")) head(cpi)
#>   country country_name year        series     value                   unit
#> 1     AUS    Australia 2020 CPI_INFLATION 0.8469055 % change, year-on-year
#> 2     AUS    Australia 2021 CPI_INFLATION 2.8639100 % change, year-on-year
#> 3     AUS    Australia 2022 CPI_INFLATION 6.5940970 % change, year-on-year
#> 4     AUS    Australia 2023 CPI_INFLATION 5.5970150 % change, year-on-year
#> 5     AUS    Australia 2024 CPI_INFLATION 3.1665700 % change, year-on-year
#> 6     AUS    Australia 2025 CPI_INFLATION 2.8740380 % change, year-on-year
#>   status
#> 1   <NA>
#> 2   <NA>
#> 3   <NA>
#> 4   <NA>
#> 5   <NA>
#> 6   <NA>
options(op)
# }
```
