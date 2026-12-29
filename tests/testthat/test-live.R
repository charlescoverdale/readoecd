# Run once a week by GitHub, never by CRAN: does every download still work? Five
# downloads in all. The figures are old ones that should hardly be revised.

live <- function(f, members, env = parent.frame()) {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  withr::local_options(readoecd.cache_dir = file.path(tempdir(), "readoecd-live"), .local_envir = env)
  # A warning would mean that some country's figures have stopped
  expect_no_warning(x <- f())
  expect_gte(length(unique(x$country)), members)
  x
}
this_year <- as.integer(format(Sys.Date(), "%Y"))
years_old <- function(x) this_year - stats::median(tapply(x$year, x$country, max))

test_that("GDP", {
  x <- live(get_oecd_gdp, 38)
  # Bureau of Economic Analysis: USD 15.0 trillion in 2010
  expect_equal(at(x, "USA", 2010) / 1e6, 15.0, tolerance = 0.02)
  expect_lte(years_old(x), 2)
})

test_that("inflation", {
  x <- live(get_oecd_cpi, 38)
  expect_equal(round(at(x, "USA", 2022), 1), 8.0)  # Bureau of Labor Statistics
  expect_equal(round(at(x, "JPN", 2022), 1), 2.5)  # Statistics Bureau, from the new table
  expect_lte(years_old(x), 2)
})

test_that("unemployment", {
  x <- live(get_oecd_unemployment, 36)
  expect_equal(at(x, "USA", "2009-10"), 10.0, tolerance = 0.01)  # Bureau of Labor Statistics
  expect_gt(max(x$period), format(Sys.Date() - 150, "%Y-%m"))
})

test_that("tax revenue", {
  x <- live(get_oecd_tax, 38)
  # Revenue Statistics 2026. Version 1.0 of the table, still online, has 44.3.
  expect_equal(at(x, "NOR", 2022), 41.9, tolerance = 0.03)
  expect_lte(years_old(x), 2)
})
