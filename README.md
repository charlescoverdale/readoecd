
<!-- README.md is made from README.Rmd: install the package, then run rmarkdown::render("README.Rmd"). -->

# readoecd

<!-- badges: start -->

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
<!-- badges: end -->

Download GDP, inflation, unemployment and tax revenue for the 38
countries of the OECD into R.

## The OECD makes countries comparable. Getting at the numbers is the hard part.

The Organisation for Economic Co-operation and Development (OECD) is a
club of 38 mostly rich countries, based in Paris. Its members use it to
compare notes on policy. To do that it needs numbers that can be
compared, which is more than any one national statistics office can
offer: one definition of unemployment, GDP in dollars that allow for
differences in prices, social security counted as a tax in every
country. When you read that Danes pay more tax than Americans, the
figure often comes from here.

In 2024 the OECD replaced its data service with a new one. Everything is
in it, and that is the trouble. To find out how large Denmark’s economy
is, you have to get past this:

- **There are 1,576 tables.** The one with annual GDP is called
  `DSD_NAMAIN10@DF_TABLE1`
- **Each table has its own codes.** For GDP you pick one for each of
  twelve dimensions. Leave them open, and Denmark’s GDP for 2024 comes
  back 29 times, in five units
- **Old versions stay online.** Version 1.0 of the tax table still
  answers. It stops at 2022, and says that Norway’s taxes were 44.3 per
  cent of GDP that year. The current version says 41.9
- **Countries move.** Inflation for Japan stops in 2020 in one table and
  carries on in another
- **A year is not always a year.** Australia’s GDP for 2023 covers July
  2023 to June 2024
- **Downloads are rationed,** to about 60 an hour from one connection

`readoecd` does this work for four series that people often need. It
asks for the current version of the table, checks that the reply is the
series it asked for, and returns one row for each country and period. If
a country is missing, or its figures have a gap or a break, it tells
you.

## How is this different from what already exists?

For one number, use the [OECD Data
Explorer](https://data-explorer.oecd.org) in your browser. In code, this
is the difference:

``` r
# Without readoecd
# Search the catalogue for the table, look up its dimensions and their codes, and build this:
url <- paste0("https://sdmx.oecd.org/public/rest/data/OECD.SDD.NAD,DSD_NAMAIN10@DF_TABLE1,/",
              "A.DNK+GBR+USA.S1.S1.B1GQ._Z._Z._Z.USD_PPP.V.N.T0102?format=csvfile")
gdp <- read.csv(url)
# ... then sort it, pick 4 of the 21 columns, and find out what USD_PPP and V mean ...

# With readoecd
gdp <- get_oecd_gdp(c("DNK", "GBR", "USA"))
```

Other packages on CRAN can read any OECD table. For anything beyond the
four series here, use one of these:

- [OECDdata](https://CRAN.R-project.org/package=OECDdata) by Alek
  Rutkowski is new (October 2026). It searches the catalogue, lists the
  codes of a table and downloads it
- [rsdmx](https://CRAN.R-project.org/package=rsdmx) by Emmanuel Blondel
  reads the OECD, Eurostat, the ECB and many others. You give it the
  address
- [OECD](https://CRAN.R-project.org/package=OECD) by Eric Persson was
  written for the old service. The OECD now passes the CRAN version’s
  requests to the new service without the filter: on 28 December 2026,
  asking for Australia’s GDP returned every country, and much more than
  GDP. The version on [GitHub](https://github.com/expersso/OECD) uses
  the new service

With all three, choosing the table and the codes is up to you.

## Installation

``` r
install.packages("readoecd")

# Or install the development version from GitHub
# install.packages("devtools")
devtools::install_github("charlescoverdale/readoecd")
```

This page describes the development version. The [change
log](https://charlescoverdale.github.io/readoecd/news/) lists what
differs from the version on CRAN.

## Examples

What did the pandemic and the inflation that followed do to rich
countries, and what do their governments take in tax?

### 1. Where did the pandemic cost jobs?

``` r
library(readoecd)

jobs <- get_oecd_unemployment(c("DEU", "GBR", "JPN", "USA"), start_year = 2018)
jobs <- jobs[jobs$period < "2024", ]
jobs$date <- as.Date(paste0(jobs$period, "-01"))

colours <- c(DEU = "#c0504d", GBR = "#4f7942", JPN = "#7f6084", USA = "#1f4e79")
par(mar = c(2.5, 4, 2.5, 7), las = 1, bty = "l")
plot(range(jobs$date), c(0, 16), type = "n", xaxs = "i", yaxs = "i", xaxt = "n",
     xlab = "", ylab = "Per cent of the labour force")
axis.Date(1, at = as.Date(paste0(2018:2023, "-01-01")), format = "%Y")
for (code in names(colours)) {
  one <- jobs[jobs$country == code, ]
  lines(one$date, one$value, lwd = 2, col = colours[code])
}
ends <- jobs[jobs$period == "2023-12", ]
gap <- c(DEU = -0.4, GBR = 0.9, JPN = -0.8, USA = 0.1)  # so that the names don't touch
mtext(ends$country_name, side = 4, at = ends$value + gap[ends$country], line = 0.3, col = colours[ends$country])
title("Unemployment rate, seasonally adjusted", adj = 0, font.main = 1)
```

<img src="man/figures/README-jobs-1.png" alt="Line chart of monthly unemployment rates in Germany, Japan, the United Kingdom and the United States from 2018 to 2023. Only the United States has a large jump, in April 2020"  />

Of these four, mainly in the United States. The rate went from 3.5 per
cent in February 2020 to 14.8 in April. In Germany, Japan and the United
Kingdom, where governments paid firms to keep people on, it rose by 0.6
to 1.2 points that year. Costa Rica, Colombia and Canada, which are not
in the chart, had jumps of 8 to 12 points. (The figures for the United
Kingdom and Costa Rica are averages of three months, which makes a jump
smaller.)

### 2. Who had the most inflation?

``` r
cpi <- get_oecd_cpi(start_year = 2021)
cpi <- cpi[cpi$year <= 2024, ]

# Four years of inflation, one on top of the other
rise <- aggregate(value ~ country_name, cpi, function(x) round(100 * (prod(1 + x / 100) - 1), 1))
names(rise)[2] <- "prices_2020_to_2024_pct"
rise <- rise[order(-rise$prices_2020_to_2024_pct), ]
print(rise[c(1:4, 35:38), ], row.names = FALSE)
#>  country_name prices_2020_to_2024_pct
#>       Türkiye                   402.6
#>       Hungary                    46.3
#>       Estonia                    41.2
#>        Poland                    38.9
#>        Israel                    13.8
#>    Costa Rica                    10.3
#>         Japan                     8.5
#>   Switzerland                     6.8
```

Prices in the middle country rose by 21 per cent in four years.
Switzerland and Japan had the least inflation, at under 9 per cent.
Türkiye is in a class of its own.

### 3. Which countries tax the most?

``` r
tax <- get_oecd_tax(start_year = 2024)

# The latest year for each country
tax <- tax[!duplicated(tax$country, fromLast = TRUE), ]
tax <- tax[order(tax$value), ]
average <- mean(tax$value)

par(mar = c(4, 9, 3.5, 1), las = 1)
bars <- barplot(tax$value, names.arg = tax$country_name, horiz = TRUE, border = NA, xlim = c(0, 50), yaxs = "i",
                col = ifelse(tax$country == "GBR", "#c0504d", "#1f4e79"), cex.names = 0.75, xlab = "Per cent of GDP")
abline(v = average, lty = 2)
mtext(paste("Average", round(average, 1)), side = 3, at = average, cex = 0.8)
title("Tax revenue, 2025 or latest year", adj = 0, font.main = 1, line = 2)
```

<img src="man/figures/README-taxes-1.png" alt="Bar chart of tax revenue as a share of GDP in the 38 OECD countries, from France at the top to Mexico at the bottom, with a line at the average"  />

France, at 44.2 per cent, with Denmark and Austria just behind. Mexico
takes the least. The United Kingdom (34.6) is close to the average of
34.2, which is also the average in the OECD’s own report, *Revenue
Statistics 2026*. Australia and Japan have no figure for 2025 yet, so
theirs are for 2024.

### 4. What does that come to in money?

Every function returns the same columns, so two series are easy to put
together:

``` r
gdp <- get_oecd_gdp(start_year = 2024)
both <- merge(gdp, tax, by = c("country", "country_name", "year"), suffixes = c("_gdp", "_tax"))
both$tax_usd_bn <- round(both$value_gdp / 1000 * both$value_tax / 100)
both <- both[order(-both$tax_usd_bn), ]

print(head(data.frame(country = both$country_name, year = both$year, tax_pct = round(both$value_tax, 1),
                      gdp_usd_bn = round(both$value_gdp / 1000), tax_usd_bn = both$tax_usd_bn), 6), row.names = FALSE)
#>         country year tax_pct gdp_usd_bn tax_usd_bn
#>   United States 2025    26.2      30861       8096
#>         Germany 2025    38.9       6380       2485
#>           Japan 2024    32.4       6714       2174
#>          France 2025    44.2       4414       1953
#>           Italy 2025    43.1       3711       1600
#>  United Kingdom 2025    34.6       4496       1558
```

The United States takes a small share (31st of 38) of a very large
economy, and ends up with more than the next three countries together.
The dollars are at purchasing power parity: they allow for the fact that
a dollar buys more in some countries than in others.

## Functions

### Series

Each takes `countries` (three-letter codes, or `"all"`), `start_year`,
and `refresh = TRUE` to download the figures again.

| Function | Description | How often | From |
|----|----|----|----|
| `get_oecd_gdp()` | Gross domestic product in millions of US dollars, at purchasing power parity and current prices | Year | 1970 for most |
| `get_oecd_cpi()` | Inflation: the change in each country’s own consumer price index | Year | 1956 for many |
| `get_oecd_unemployment()` | Unemployment rate, seasonally adjusted, in per cent of the labour force | Month | 1955 to 2012, by country |
| `get_oecd_tax()` | All taxes and social security contributions, in per cent of GDP | Year | 1965 for most |

### Countries and saved files

| Function                | Description                            |
|-------------------------|----------------------------------------|
| `list_oecd_countries()` | The 38 members and their codes         |
| `clear_oecd_cache()`    | Delete the files the package has saved |

### Good to know

- **GDP is not growth.** It is at current prices, so it rises with
  inflation. Use it to compare countries in one year
- **Inflation is national.** Each country decides what goes into its
  index. For the UK the OECD uses CPIH, not the headline CPI
- **Financial years.** GDP and tax for Australia are for the year from
  July. New Zealand’s GDP is for the year from April, and its tax for
  the year from July. Japan’s tax is for the year from April. The World
  Bank files that Australian year under the next one, and its figure in
  dollars is not quite the same, so check before you mix the two
- **A figure the OECD does not have** is a row that is not there. The
  function names the countries that have none or that stop early, and
  the gaps and breaks it finds. Monthly unemployment comes out at
  different speeds, so there a country is named only if it is more than
  three months behind most others. The United States has no unemployment
  rate for October 2025, when a government shutdown stopped the survey,
  and no inflation rate for 2025. The US statistics office puts that
  year’s at 2.6 per cent, from the other eleven months
- **Estimates.** The column `status` says which figures the OECD marks
  as estimated or provisional
- **Unemployment** has no figures for New Zealand and Switzerland. Those
  for the United Kingdom, Chile and Costa Rica are averages of three
  months
- **Figures change.** The latest years are often provisional. Tax
  revenue gets a new edition late each year, which revises earlier years
  as well
- **Saved files.** The first call downloads a series for every country.
  It is used for 7 days, so you are unlikely to reach the limit. Files
  are in `tools::R_user_dir("readoecd", "cache")`, or in a folder you
  choose with `options(readoecd.cache_dir = "path")`. To keep them
  longer, set `options(readoecd.cache_ttl = )` to a number of hours
- **When the OECD is down,** you get the saved copy and a warning with
  its date. If the OECD has changed the table, you get an error that
  says what changed

## Academic references

- Deaton, A. and Heston, A. (2010). Understanding PPPs and PPP-based
  national accounts. *American Economic Journal: Macroeconomics*, 2(4),
  1-35. [doi:10.1257/mac.2.4.1](https://doi.org/10.1257/mac.2.4.1). How
  purchasing power parities are made, and where comparisons between
  countries are hazardous. Read it before you rank countries by GDP.
- Elsby, M. W. L., Hobijn, B. and Şahin, A. (2013). Unemployment
  dynamics in the OECD. *Review of Economics and Statistics*, 95(2),
  530-548.
  [doi:10.1162/REST_a_00277](https://doi.org/10.1162/REST_a_00277).
  Looks behind the unemployment rate in fourteen OECD countries: how
  much of its movement comes from people becoming unemployed, and how
  much from people leaving unemployment.
- Kleven, H. J. (2014). How can Scandinavians tax so much? *Journal of
  Economic Perspectives*, 28(4), 77-98.
  [doi:10.1257/jep.28.4.77](https://doi.org/10.1257/jep.28.4.77). Three
  policies that help to explain how Scandinavian countries combine high
  taxes with high incomes.

## Related packages

| Package | What it adds |
|----|----|
| [OECDdata](https://CRAN.R-project.org/package=OECDdata) | Search and download any OECD table |
| [rsdmx](https://CRAN.R-project.org/package=rsdmx) | Any table from the OECD and other publishers that use the same standard |
| [readecb](https://github.com/charlescoverdale/readecb) | Euro area data from the European Central Bank, including harmonised inflation |
| [readimf](https://github.com/charlescoverdale/readimf) | Data from the International Monetary Fund, for countries outside the OECD too |
| [fred](https://github.com/charlescoverdale/fred) | US and international series from the Federal Reserve Bank of St. Louis |
| [ons](https://github.com/charlescoverdale/ons) | More detail for the UK, from the Office for National Statistics |
| [ato](https://github.com/charlescoverdale/ato) | Tax statistics for Australia |

## Licence

The package is under the MIT licence. The data belong to the OECD, and
its [terms and
conditions](https://www.oecd.org/en/about/terms-conditions.html) apply.
In general you may use the data for any purpose if you cite the source,
for example:

> OECD (2026), “Revenue Statistics in OECD member countries -
> Comparative tax revenues”, OECD Data Explorer,
> <https://data-explorer.oecd.org> (accessed on 28 December 2026).

This package is not made or endorsed by the OECD. Please report problems
at [GitHub Issues](https://github.com/charlescoverdale/readoecd/issues).

## Keywords

OECD, SDMX, OECD Data Explorer, GDP, purchasing power parity, inflation,
CPI, unemployment rate, tax revenue, tax-to-GDP ratio, cross-country
comparison, international statistics
