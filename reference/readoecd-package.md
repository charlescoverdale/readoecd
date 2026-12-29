# Headline statistics for OECD countries

Four of the most used series that the OECD publishes, for its 38 member
countries. Each function returns a data frame with one row for each
country and period:

## Details

- [`get_oecd_gdp()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_gdp.md):
  gross domestic product, by year

- [`get_oecd_cpi()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_cpi.md):
  inflation, by year

- [`get_oecd_unemployment()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_unemployment.md):
  the unemployment rate, by month

- [`get_oecd_tax()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_tax.md):
  tax revenue as a share of GDP, by year

[`list_oecd_countries()`](https://charlescoverdale.github.io/readoecd/reference/list_oecd_countries.md)
gives the country codes.

The first call to a function downloads the whole series, for every
country. It is saved on your computer and used for a week, and then
downloaded again.
[`clear_oecd_cache()`](https://charlescoverdale.github.io/readoecd/reference/clear_oecd_cache.md)
deletes the saved files. If the OECD cannot be reached, the last saved
copy is used, with a warning that gives its date.

This package is not made or endorsed by the OECD.

## See also

Useful links:

- <https://charlescoverdale.github.io/readoecd/>

- <https://github.com/charlescoverdale/readoecd>

- Report bugs at <https://github.com/charlescoverdale/readoecd/issues>

## Author

**Maintainer**: Charles Coverdale <charlesfcoverdale@gmail.com>
([ORCID](https://orcid.org/0009-0005-0405-6153))

Authors:

- Charles Coverdale <charlesfcoverdale@gmail.com>
  ([ORCID](https://orcid.org/0009-0005-0405-6153))
