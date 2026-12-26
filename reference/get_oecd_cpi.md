# Get OECD CPI inflation data

Downloads (and caches) annual consumer price inflation for OECD member
countries from the OECD Prices database.

## Usage

``` r
get_oecd_cpi(countries = "all", start_year = 1990, refresh = FALSE)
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

  `"CPI_INFLATION"` (character)

- value:

  Annual CPI inflation rate (numeric)

- unit:

  `"% change, year-on-year"` (character)

## Details

Returns the change on a year earlier in each country's own Consumer
Price Index, for all items. National indices differ in what they cover.
For the United Kingdom the OECD uses CPIH, which includes owner
occupiers' housing costs: 7.9% in 2022, where the headline CPI rose
9.1%. For inflation measured the same way in every European country, use
the harmonised index (HICP), for example `ecb_hicp()` in the readecb
package.

The OECD has two tables, because countries are moving to a new
classification of spending (COICOP 2018). This function uses the older
table where it has a value, and the newer one for the years it lacks.

A year is missing if the OECD gives no average for it. That is so for
the United States in 2025, where no CPI was published for October.

## See also

Other economic indicators:
[`get_oecd_gdp()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_gdp.md),
[`get_oecd_unemployment()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_unemployment.md)

## Examples

``` r
# \donttest{
op <- options(readoecd.cache_dir = tempdir())
cpi <- try(get_oecd_cpi(c("AUS", "GBR", "USA"), start_year = 2000))
#> Downloading from OECD API...
#> Downloading from OECD API...
if (!inherits(cpi, "try-error")) head(cpi)
#>   country country_name year        series    value                   unit
#> 1     AUS    Australia 2000 CPI_INFLATION 4.457435 % change, year-on-year
#> 2     AUS    Australia 2001 CPI_INFLATION 4.407135 % change, year-on-year
#> 3     AUS    Australia 2002 CPI_INFLATION 2.981575 % change, year-on-year
#> 4     AUS    Australia 2003 CPI_INFLATION 2.732596 % change, year-on-year
#> 5     AUS    Australia 2004 CPI_INFLATION 2.343255 % change, year-on-year
#> 6     AUS    Australia 2005 CPI_INFLATION 2.691832 % change, year-on-year
options(op)
# }
```
