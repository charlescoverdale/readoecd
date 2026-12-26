# Every table, live, against figures published elsewhere by national
# statistics offices. A wrong table, slice or edition fails here, where a test
# of shape or plausibility would pass.
#
# One download for each table (two for the CPI): the OECD allows about 60 an
# hour.

live <- function(f, ...) {
  skip_on_cran()
  skip_if_offline()
  suppressMessages(expect_oecd(f(...)))
}
at <- function(x, country, when) {
  v <- x$value[x$country == country & x[[3]] == when]
  expect_length(v, 1L)
  v
}
this_year <- as.integer(format(Sys.Date(), "%Y"))

# One row for each country and year, most members present, and recent.
expect_sound <- function(x, members, lag) {
  expect_false(anyDuplicated(x[c("country", names(x)[3])]) > 0)
  expect_true(all(x$country %in% list_oecd_countries()$iso3))
  expect_false(anyNA(x))
  expect_gte(length(unique(x$country)), members)
  # An old edition of a table stays online and stops growing.
  latest <- tapply(as.integer(substr(x[[3]], 1, 4)), x$country, max)
  expect_gte(stats::median(latest), this_year - lag)
}

test_that("CPI inflation in 2022 is what each statistics office published", {
  x <- live(get_oecd_cpi)
  expect_sound(x, 38, 2)
  expect_equal(round(at(x, "USA", 2022), 1), 8.0) # BLS, CPI-U
  expect_equal(round(at(x, "DEU", 2022), 1), 6.9) # Destatis
  expect_equal(round(at(x, "AUS", 2022), 1), 6.6) # ABS
  expect_equal(round(at(x, "JPN", 2022), 1), 2.5) # Statistics Bureau
  expect_equal(round(at(x, "GBR", 2022), 1), 7.9) # ONS, CPIH
  # These four stop early in the table on the old classification.
  recent <- x[x$year >= 2024, ]
  expect_true(all(c("JPN", "CHL", "MEX", "CRI") %in% recent$country))
})

test_that("GDP is in USD PPP: for the United States, its own GDP", {
  x <- live(get_oecd_gdp)
  expect_sound(x, 38, 2)
  # BEA: USD 21.4 trillion in 2020 and 26.0 trillion in 2022.
  expect_equal(at(x, "USA", 2020) / 1e6, 21.4, tolerance = 0.02)
  expect_equal(at(x, "USA", 2022) / 1e6, 26.0, tolerance = 0.02)
})

test_that("unemployment peaks match the national releases", {
  x <- live(get_oecd_unemployment)
  expect_sound(x, 35, 1)
  expect_equal(at(x, "USA", "2020-04"), 14.8, tolerance = 0.01) # BLS
  expect_equal(at(x, "USA", "2009-10"), 10.0, tolerance = 0.01) # BLS
})

test_that("tax revenue is the current edition", {
  x <- live(get_oecd_tax)
  expect_sound(x, 38, 3)
  # The old edition, still online, stops at 2022 and has 44.3 and 35.3.
  expect_equal(at(x, "NOR", 2022), 41.9, tolerance = 0.03)
  expect_equal(at(x, "GBR", 2022), 34.4, tolerance = 0.02)
})

test_that("the balance of government matches Eurostat", {
  x <- live(get_oecd_deficit)
  expect_sound(x, 36, 2)
  expect_equal(at(x, "DEU", 2019), 1.3, tolerance = 0.15)
  expect_equal(at(x, "DEU", 2020), -4.3, tolerance = 0.1)
  expect_equal(at(x, "GRC", 2020), -9.8, tolerance = 0.1)
})

test_that("health spending is the total from all sources", {
  x <- live(get_oecd_health)
  expect_sound(x, 38, 3)
  expect_equal(at(x, "USA", 2019), 16.7, tolerance = 0.02)
  expect_equal(at(x, "GBR", 2019), 9.9, tolerance = 0.02)
})

test_that("education spending is one figure, primary to tertiary, and recent", {
  x <- live(get_oecd_education)
  expect_sound(x, 36, 4)
  expect_equal(at(x, "GBR", 2020), 6.3, tolerance = 0.03)
  expect_equal(at(x, "USA", 2020), 6.0, tolerance = 0.03)
})

test_that("the Gini is on the current definition", {
  x <- live(get_oecd_inequality)
  expect_sound(x, 36, 4)
  expect_true(all(x$value > 0.15 & x$value < 0.6))
  expect_equal(at(x, "FRA", 2020), 0.278, tolerance = 0.01)
})

test_that("productivity is GDP per hour in constant prices", {
  x <- live(get_oecd_productivity)
  expect_sound(x, 38, 2)
  expect_match(unique(x$unit), "^USD PPP per hour, 20[0-9]{2} prices$")
  # In volume, about 1% a year in the 2010s. In current prices it is about 3%.
  usa <- x[x$country == "USA" & x$year %in% c(2010, 2019), ]
  expect_equal((usa$value[2] / usa$value[1])^(1 / 9) - 1, 0.01, tolerance = 0.5)
})

test_that("the current account is the balance of the current edition", {
  x <- live(get_oecd_current_account)
  expect_sound(x, 38, 2)
  # Australia's small surplus of 2022 was revised to a deficit.
  expect_lt(at(x, "AUS", 2022), 0)
  expect_gt(at(x, "DEU", 2019), 250000)
  expect_lt(at(x, "USA", 2022), -900000)
})
