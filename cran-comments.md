# CRAN submission comments: readoecd

## Reason for this submission

Data-correctness fixes. `get_oecd_education()` returned many overlapping rows
for each country and year, `get_oecd_tax()` and `get_oecd_current_account()`
read editions the OECD no longer updates, and `get_oecd_cpi()` had no recent
values for four countries. Details in NEWS.md.

## R CMD check results

0 errors | 0 warnings | 0 notes.

All tests that reach the OECD are skipped on CRAN, and every example that does
so is wrapped in `try()` inside `\donttest{}`.

## Downstream dependencies

None on CRAN.
