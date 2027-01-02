# Changelog

## readoecd (development version)

### Countries that stop early, and estimates

- A message names the countries whose figures stop before most others,
  such as the United States, whose inflation has no figure for 2025.
  Taking the last row of each country would otherwise mix two years
  without a word. For monthly unemployment, a country is named if it is
  more than three months behind.
- The result has a new last column, `status`, with the OECD’s marks:
  `"estimated"`, `"provisional"`, `"forecast"`, `"break"` or
  `"low reliability"`, and `NA` for an ordinary figure. Any other mark
  comes with the OECD’s letter, such as `"other (S)"`.
- The help of
  [`get_oecd_unemployment()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_unemployment.md)
  says that the figures for Chile and Costa Rica are averages of three
  months. It said so for the United Kingdom only.

### Cut to six functions

The package had 13 functions. It now does one thing: it downloads GDP,
inflation, unemployment and tax revenue for the OECD’s 38 members. Fewer
functions can be checked more thoroughly.

| Removed | Use instead |
|----|----|
| `get_oecd_deficit()` | Table `OECD.SDD.NAD,DSD_NAAG@DF_NAAG`, key `A.GBR.B9S13.PT_B1GQ.` |
| `get_oecd_current_account()` | Table `OECD.SDD.TPS,DSD_BOP@DF_BOP`, key `GBR.WXD.CA.B.T.A.USD_EXC.N` |
| `get_oecd_productivity()` | Table `OECD.SDD.TPS,DSD_PDB@DF_PDB`, key `GBR.A.GDPHRS._T.USD_PPP_H.LR.N..PPP` |
| `get_oecd_health()` | Table `OECD.ELS.HD,DSD_SHA@DF_SHA`, key `GBR.A.EXP_HEALTH.PT_B1GQ._T.._T.._T...` |
| `get_oecd_education()` | Table `OECD.EDU.IMEP,DSD_EAG_UOE_FIN@DF_UOE_FIN_INDIC_SOURCE_NATURE`, key `GBR.EXP.ISCED11_1T8._T.INST_EDU.DIR_EXP._Z.PT_B1GQ.` |
| `get_oecd_inequality()` | Table `OECD.WISE.INE,DSD_WISE_IDD@DF_IDD`, key `GBR.A.INC_DISP_GINI..0_TO_1._T.METH2012..` |
| `check_oecd_api()` | Nothing: every function says so if the OECD cannot be reached |

To get one of these series, put its table and key in this address. Join
countries with a plus sign, as in `GBR+USA`. Each was tried for the
United Kingdom in December 2026, and gives one figure a year. The Gini
coefficient has two for the year in which a country changed its method,
such as France in 2020: the column `DEFINITION` tells them apart.

``` r

table <- "OECD.SDD.NAD,DSD_NAAG@DF_NAAG"
key <- "A.GBR.B9S13.PT_B1GQ."
x <- read.csv(paste0("https://sdmx.oecd.org/public/rest/data/", table, ",/", key, "?format=csvfile"))
```

The OECDdata and rsdmx packages, and the [OECD Data
Explorer](https://data-explorer.oecd.org), have every other table.

### If you used a removed function

These faults are in version 0.3.5:

- `get_oecd_education()` returned many rows for each country and year,
  all labelled the same: every level of education, by who paid and by
  kind of institution. For the United Kingdom there were 128 for 2020,
  the last year in the table it read.
- `get_oecd_current_account()` read an old version of the table.
  Australia in 2022 has a surplus of USD 4,329m there, and a deficit of
  USD 1,410m in the current one.
- `get_oecd_inequality()` returned two values for nine cases in which a
  country changed its method, such as France in 2020.
- `get_oecd_productivity()` is in prices of 2020, not current prices as
  the help said.
- `get_oecd_productivity()` and `get_oecd_health()` downloaded far more
  than they kept: for productivity, 1.6 million rows for every country.

### Results that change

- [`get_oecd_tax()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_tax.md)
  read a version of the table that the OECD no longer updates. It
  stopped at 2022, and older years have been revised since: Norway in
  2022 is 41.9% of GDP, not 44.3%. It now reads the current version,
  which goes to 2025.

- [`get_oecd_cpi()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_cpi.md)
  had nothing recent for Japan (after 2020), Costa Rica (2021), Chile or
  Mexico (2023), which now report in a second OECD table. It reads both.

- Two names in
  [`list_oecd_countries()`](https://charlescoverdale.github.io/readoecd/reference/list_oecd_countries.md)
  are now as the OECD writes them, and as they already were in the data:
  “Czechia” and “Türkiye”.

- If the OECD has no figures for a country you named, you get a warning
  that names it, with the data for the others. It was left out without a
  word, or, if you named no other, there was an error about the OECD
  having moved the table. If nothing is left, the result is a data frame
  with no rows and the usual columns.

### One download for each series

- The first call downloads a series for every country and year, and
  saves it for 7 days. Asking for other countries or years needs no
  download. Every combination of countries and years was a request of
  its own, and the OECD allows about 60 an hour.

- When you reach that limit, the error says so, and how long to wait.

- When the OECD cannot be reached, you get the last saved copy, with a
  warning that gives its date.

- Each reply is checked. If the OECD changes a table, renames a code or
  sends more than one figure for a country and year, the function stops
  and says what changed.

- You are told when a country’s latest figure is old, when there is a
  gap, and where the OECD marks a break in the series.

### Bug fixes

- Naming 29 or more countries (27 for unemployment, 28 for tax) failed
  after the download, because the name of the saved file was too long.

- An empty `countries` returned every member. It is now an error, and so
  is a `start_year` that is not a year.

- An interrupted call no longer leaves a damaged file behind, and a
  folder that cannot be written gives a warning and still returns the
  data.

- [`clear_oecd_cache()`](https://charlescoverdale.github.io/readoecd/reference/clear_oecd_cache.md)
  deletes only files that this package saved. If you had pointed
  `options(readoecd.cache_dir = )` at a folder that held your own work,
  it deleted every file in it. The default folder was never affected.

- The help of
  [`get_oecd_cpi()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_cpi.md)
  says that the OECD’s figures for Poland are averages of monthly rates.
  For 1990 that gives 812%, and the official figure is 586%.

- The help pages say what each figure covers.
  [`get_oecd_cpi()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_cpi.md)
  returns each country’s own index, not a harmonised one, as the help
  claimed. GDP and tax for Australia and New Zealand, and tax for Japan,
  are for financial years.

It now needs rlang, which the error messages used before without saying
so.

## readoecd 0.3.5

CRAN release: 2026-11-01

### Cached data now expire after 7 days

Every `get_oecd_*()` function returned its cached copy indefinitely, so
a call made months after the first one returned the data as they stood
then, without later releases or revisions, until `refresh = TRUE` was
passed or the cache was cleared. Cached copies are now downloaded again
once they are 7 days old. Set `options(readoecd.cache_ttl = )` to a
number of hours to change this.

### `countries = "all"` returns the 38 members, as documented

With `countries = "all"` the request leaves the country dimension open,
and the OECD now answers with its aggregates (OECD, OECD Europe, the
euro area, the EU) and partner economies (India, Indonesia, South Africa
and others) alongside the members. They came through as ordinary rows:
[`get_oecd_gdp()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_gdp.md)
ranked “OECD” and “OECD Europe” above the United States, and any sum or
average over the result double-counted. Every `get_oecd_*()` function
now keeps the 38 members only, which is what `"all"` was documented to
mean and what `validate_countries()` already enforced for explicit
codes.

### Citation

`citation("readoecd")` reported version 0.3.0 whatever version was
installed. It now reads the installed version.

## readoecd 0.3.4

CRAN release: 2026-09-09

Repair release. Five of the eight data functions were broken against the
live OECD API and returned nothing, or in one case an empty frame,
without saying why. All five work again.

### Errors were being reported as a connection problem

`oecd_fetch()` wrapped `req_perform()` in a `tryCatch` that reported
every failure as “Failed to reach the OECD API. Check your internet
connection”. Because `req_perform()` raises on 4xx and 5xx by default,
that handler caught every HTTP error the API returned, so a 404 or a
rate limit looked like a broken network. It also made the 429 and 404
branches further down the function unreachable: they had never run. The
response is now allowed through with `req_error(is_error = FALSE)`, and
the `tryCatch` catches only genuine transport failures.

With the real errors visible, five separate upstream changes turned up.
Nothing had been withdrawn; the OECD had moved versions and renamed
codes.

| Function | Cause | Fix |
|----|----|----|
| [`get_oecd_tax()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_tax.md) | Dataflow gained a `CTRY_SPECIFIC_REVENUE` dimension, so the filter was one position short and returned HTTP 422 | Added the position |
| `get_oecd_health()` | Requesting version 1.0 of a dataflow now at 1.1 returns no records | Bumped to 1.1, and `PT_GDP` became `PT_B1GQ` |
| `get_oecd_deficit()` | `CHAPTER = "_Z"` matched nothing | Left the dimension open |
| `get_oecd_current_account()` | `COUNTERPART_AREA`, `FS_ENTRY` and `ADJUSTMENT` all used `_Z` | Now `WXD`, `T` and `N` |
| `get_oecd_productivity()` | `DSD_PDB@DF_PDB_LV` answers HTTP 500 for every query | Reads `DSD_PDB@DF_PDB` version 2.0 |

### Tax revenue was returning an empty frame

Once the request succeeded, `parse_tax()` still returned nothing: all
three of its filters used codes the OECD has since renamed. The
institutional sector total is `S13`, not `_T`, and both revenue
dimensions use `_T` rather than `_Z`. Verified against Australia, which
now reports 27.8 to 29.5 per cent of GDP across 2015 to 2021, matching
the published ratio.

### Productivity needed more than a new dataflow

`DF_PDB` is the full productivity database rather than the levels
extract the package used to read, so the same measure code appears as a
level, a growth rate and an index. Taking it unfiltered mixed GDP per
hour in US dollars with percentage changes, including negative values.
`parse_productivity()` now selects the level, PPP-converted,
total-economy slice, and takes chain linked volume rather than current
prices: on the current-price basis Australian GDP per hour rises 38 per
cent over 2015 to 2021 against 6 per cent in volume terms, and that
difference is inflation rather than productivity.

### Rate limiting

The API refuses further requests after a few dozen in quick succession,
which a test run or a loop over countries reaches easily. Requests are
now throttled to one per second, and 429 and 5xx responses are
explicitly treated as transient so the existing retry applies to them.
The network tests skip rather than fail when the portal is refusing, via
a new `expect_oecd()` helper, so the suite stays a useful signal.

## readoecd 0.3.4

CRAN release: 2026-09-09

- Fixed incorrect function name in NEWS.md (`get_oecd_trade` corrected
  to `get_oecd_current_account`).
- Fixed cache tag bug in
  [`get_oecd_unemployment()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_unemployment.md)
  when requesting all countries.
- Standardised NULL check pattern across all data functions.

## readoecd 0.3.3

CRAN release: 2026-03-18

- Examples now wrapped in [`try()`](https://rdrr.io/r/base/try.html) to
  handle transient OECD API failures gracefully during CRAN checks.

## readoecd 0.3.2

- Removed non-existent pkgdown URL from DESCRIPTION.

## readoecd 0.3.1

- Examples now cache to
  [`tempdir()`](https://rdrr.io/r/base/tempfile.html) instead of the
  user’s home directory, fixing CRAN policy compliance for `\donttest`
  examples.
- Cache directory is now configurable via
  `options(readoecd.cache_dir = ...)`.

## readoecd 0.3.0

CRAN release: 2026-03-12

- Added
  [`get_oecd_cpi()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_cpi.md)
  — annual CPI inflation rate, year-on-year (OECD Prices database).
- Added `get_oecd_deficit()` — general government net lending/borrowing
  as % of GDP (NAAG).
- Added `get_oecd_inequality()` — Gini coefficient of disposable income
  (OECD IDD).

## readoecd 0.2.0

- Added
  [`get_oecd_gdp()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_gdp.md)
  — annual GDP at current prices (OECD National Accounts).
- Added
  [`get_oecd_tax()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_tax.md)
  — total tax revenue as % of GDP (OECD Revenue Statistics).
- Added `get_oecd_health()` — total health expenditure as % of GDP (SHA
  database).
- Added `get_oecd_education()` — total education expenditure as % of GDP
  (EAG UOE Finance).
- Added `get_oecd_productivity()` — GDP per hour worked or per capita
  (OECD PDB).
- Added `get_oecd_current_account()` — annual current account balance in
  USD (OECD BOP).

## readoecd 0.1.0

- Initial release.
- [`get_oecd_unemployment()`](https://charlescoverdale.github.io/readoecd/reference/get_oecd_unemployment.md)
  — monthly unemployment rates for all 38 OECD members.
- Utility functions:
  [`list_oecd_countries()`](https://charlescoverdale.github.io/readoecd/reference/list_oecd_countries.md),
  `check_oecd_api()`,
  [`clear_oecd_cache()`](https://charlescoverdale.github.io/readoecd/reference/clear_oecd_cache.md).
- Data is downloaded from the OECD Data Explorer API on first use and
  cached locally.
