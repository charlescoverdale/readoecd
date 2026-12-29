# Delete saved files

The tables that this package downloads are saved in
`tools::R_user_dir("readoecd", "cache")` and used for 7 days. This
deletes them, so the next call downloads the table again.

## Usage

``` r
clear_oecd_cache()
```

## Value

The number of files deleted, invisibly.

## Details

To save files elsewhere, use `options(readoecd.cache_dir = "path")`. In
that folder only files that this package saved are deleted. To change
how long they are used for, set `options(readoecd.cache_ttl = )` to a
number of hours.

## Examples

``` r
op <- options(readoecd.cache_dir = file.path(tempdir(), "readoecd"))
clear_oecd_cache()
#> Deleted 0 saved files.
options(op)
```
