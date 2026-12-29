# List OECD member countries

The 38 members of the OECD, with the three-letter codes that the other
functions take. Works without a connection.

## Usage

``` r
list_oecd_countries()
```

## Value

A data frame with one row for each country, and columns:

- iso3:

  Country code, ISO 3166-1 alpha-3 (character)

- name:

  Name in English, as the OECD writes it (character)

## Examples

``` r
members <- list_oecd_countries()
head(members)
#>   iso3      name
#> 1  AUS Australia
#> 2  AUT   Austria
#> 3  BEL   Belgium
#> 4  CAN    Canada
#> 5  CHL     Chile
#> 6  COL  Colombia

# Find a code
members[grepl("Korea", members$name), ]
#>    iso3  name
#> 21  KOR Korea
```
