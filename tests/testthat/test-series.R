test_that("GDP is what the OECD and others publish", {
  local_oecd()
  x <- quiet(get_oecd_gdp(start_year = 2020))
  expect_named(x, c("country", "country_name", "year", "series", "value", "unit", "status"))
  expect_equal(unique(x$unit), "Millions USD PPP, current prices")
  # US GDP in dollars, from the World Bank: 21.4 and 26.1 trillion
  expect_equal(round(at(x, "USA", 2020) / 1e6, 1), 21.4)
  expect_equal(round(at(x, "USA", 2022) / 1e6, 1), 26.1)
  # World Bank, GDP at PPP in current international dollars, 2024
  expect_equal(at(x, "GBR", 2024), 4373917, tolerance = 1e-6)
  expect_equal(at(x, "DEU", 2024), 6259349, tolerance = 1e-6)
})

test_that("inflation is what each statistics office publishes", {
  local_oecd()
  x <- quiet(get_oecd_cpi(start_year = 2018))
  published <- c(AUS = 6.6, DEU = 6.9, GBR = 7.9, JPN = 2.5, USA = 8.0)  # the UK's is CPIH
  expect_equal(round(vapply(names(published), at, 0, x = x, when = 2022), 1), published)
  expect_equal(unique(x$unit), "% change, year-on-year")
})

test_that("inflation joins two tables, and the old one comes first", {
  asked <- local_oecd()
  x <- quiet(get_oecd_cpi(c("JPN", "LUX", "CHL"), start_year = 1994))
  expect_equal(asked(), c("cpi_1999", "cpi_2018"))
  # Japan stops in 2020 in the old table. Chile is only in the new one here.
  expect_equal(x$year[x$country == "JPN"], c(1994:1996, 2018:2025))
  expect_equal(max(x$year[x$country == "CHL"]), 2025)
  # The new table has -0.1 for Luxembourg in 1995, between 2.2 and 1.4
  expect_equal(round(at(x, "LUX", 1995), 1), 1.9)
  expect_false(anyDuplicated(x[c("country", "year")]) > 0)
})

test_that("unemployment is what each statistics office publishes", {
  local_oecd()
  x <- quiet(get_oecd_unemployment(c("DEU", "GBR", "USA"), start_year = 2020))
  expect_named(x, c("country", "country_name", "period", "series", "value", "unit", "status"))
  expect_equal(at(x, "USA", "2020-04"), 14.8)  # Bureau of Labor Statistics
  expect_equal(at(x, "GBR", "2020-11"), 5.3)   # Office for National Statistics
  expect_equal(at(x, "DEU", "2026-10"), 4.1)   # Eurostat
})

test_that("tax revenue is what the OECD's own report says", {
  local_oecd()
  x <- quiet(get_oecd_tax(start_year = 2024))
  # Revenue Statistics 2026, 10 December 2026
  published <- c(FRA = 44.2, DNK = 43.7, AUT = 43.7, GBR = 34.6, USA = 26.2, MEX = 19.0)
  expect_equal(round(vapply(names(published), at, 0, x = x, when = 2025), 1), published)
  # Its average for all 38 members uses 2024 for Australia and Japan
  latest <- x[!duplicated(x$country, fromLast = TRUE), ]
  expect_equal(latest$country[latest$year == 2024], c("AUS", "JPN"))
  expect_equal(round(mean(latest$value), 1), 34.2)
  # Version 1.0 of the table, still online, has 44.3
  expect_equal(at(quiet(get_oecd_tax("NOR", 2021)), "NOR", 2022), 41.9, tolerance = 0.01)
})

test_that("only the countries and years asked for come back, in order", {
  local_oecd()
  x <- quiet(get_oecd_tax(c("usa", " GBR", "USA"), start_year = "2025"))
  expect_equal(x$country, c("GBR", "USA"))
  expect_equal(x$country_name, c("United Kingdom", "United States"))
  expect_identical(x$year, c(2025L, 2025L))
  expect_equal(quiet(get_oecd_tax(factor("USA"), 2025))$value, x$value[2])
  # The files also have the OECD's averages and China
  expect_true(all(quiet(get_oecd_gdp())$country %in% list_oecd_countries()$iso3))
  expect_equal(nrow(list_oecd_countries()), 38)
  expect_equal(quiet(get_oecd_tax("all")), quiet(get_oecd_tax(list_oecd_countries()$iso3)))
})

test_that("countries with no figures are named, and the columns stay the same", {
  local_oecd()
  expect_warning(x <- quiet(get_oecd_gdp(c("AUS", "NZL"), 2025)), "no figures for New Zealand")
  expect_equal(x$country, "AUS")
  expect_warning(x <- quiet(get_oecd_gdp(c("AUS", "CRI"), 2025)), "from 2025 on for Costa Rica. The last is for 2024")
  # With "all" this is a message: nobody asked for these countries by name
  expect_message(get_oecd_tax(start_year = 2025), "Australia and Japan. The last are for 2024") |> quiet()
  expect_warning(none <- quiet(get_oecd_gdp("NZL")), class = "readoecd_warning_no_data")
  expect_equal(nrow(none), 0)
  expect_identical(vapply(none, class, ""), vapply(x, class, ""))
  expect_warning(none <- quiet(get_oecd_unemployment("CHE")), "Switzerland")
  expect_identical(vapply(none, class, "")[["period"]], "character")
  expect_warning(quiet(get_oecd_gdp(c("AUS", "DEU"), 2026)), "The last are for 2025")
})

test_that("gaps, breaks and old figures are pointed out", {
  local_oecd()
  # No survey during the shutdown of October 2025
  expect_message(x <- get_oecd_unemployment("USA", 2025), "United States \\(after 2025-09\\)") |> quiet()
  expect_false("2025-10" %in% x$period)
  expect_message(get_oecd_gdp("BEL", 2008), "break in the series for Belgium \\(2009\\)") |> quiet()
  expect_message(get_oecd_tax("ISL", 1965), "Iceland \\(after 1965\\)") |> quiet()

  # Costa Rica's GDP ends in 2024, Türkiye's unemployment here in March 2014
  expect_no_warning(quiet(get_oecd_gdp("CRI")))
  expect_warning(quiet(get_oecd_unemployment("TUR")), "old for T\u00fcrkiye \\(2014-03\\)", class = "readoecd_warning_old")
  local_oecd(date = as.Date("2028-02-01"))
  expect_warning(quiet(get_oecd_gdp(c("CRI", "DEU"))), "old for Costa Rica \\(2024\\)\\.")
})

test_that("countries that stop early, and estimates, are pointed out", {
  local_oecd()
  # The US has no inflation rate for 2025, because of the shutdown
  expect_message(x <- get_oecd_cpi(c("USA", "GBR"), 2024), "Most countries' figures go up to 2025.*stop earlier for United States \\(2024\\)") |> quiet()
  expect_equal(x$year, c(2024, 2025, 2024))
  expect_message(get_oecd_gdp("CRI", 2023), "earlier for Costa Rica \\(2024\\)") |> quiet()
  expect_message(get_oecd_tax(c("AUS", "GBR"), 2024), "earlier for Australia \\(2024\\)") |> quiet()
  expect_no_message(get_oecd_gdp(c("DEU", "USA"), 2023), message = "Most countries")
  # Months: the UK's figure comes out a month or two after others, which is as usual
  expect_no_message(get_oecd_unemployment(c("DEU", "GBR"), 2025), message = "Most countries")
  # One country ahead of the rest
  asked <- list(codes = c("DEU", "GBR"), start = 2024L, named = TRUE)
  x <- data.frame(country = c("DEU", "GBR"), period = c("2026", "2025"), status = "A")
  expect_message(say_missing(x, asked, c(DEU = "2026", GBR = "2025"), "2025"), "go on longer for Germany \\(2026\\)")

  x <- suppressWarnings(quiet(get_oecd_unemployment(start_year = 2010)))
  expect_true(all(x$status %in% c(NA, "break", "estimated", "provisional")))
  expect_true(all(c("break", NA) %in% x$status))
})

test_that("every mark of the OECD's shows in `status`, also one that is new", {
  text <- strsplit(text_of(fixture("gdp")), "\r\n")[[1L]]
  row  <- grep(",A,6,", text)[1:2]  # the mark, and then the unit multiplier
  local_oecd()
  plain <- quiet(get_oecd_gdp())
  # F is a forecast, and S a strike or special event
  text[row[1L]] <- sub(",A,6,", ",F,6,", text[row[1L]])
  text[row[2L]] <- sub(",A,6,", ",S,6,", text[row[2L]])
  local_oecd(list(gdp = paste0(paste(text, collapse = "\r\n"), "\r\n")))
  x <- quiet(get_oecd_gdp())
  expect_equal(sort(x$status[!x$status %in% plain$status]), c("forecast", "other (S)"))
  expect_equal(sum(is.na(x$status)), sum(is.na(plain$status)) - 2L)
  expect_equal(x$value, plain$value)
})

test_that("months: a country is named if it is more than three months behind", {
  asked <- list(codes = c("DEU", "GBR"), start = 2026L, named = TRUE)
  x <- data.frame(country = c("DEU", "GBR"), period = "2026-01", status = "A")
  local_oecd()
  expect_no_message(say_missing(x, asked, c(DEU = "2026-11", GBR = "2026-08"), "2026-11"))
  expect_message(say_missing(x, asked, c(DEU = "2026-11", GBR = "2026-07"), "2026-11"), "stop earlier for United Kingdom \\(2026-07\\)")
})

test_that("wrong input stops with the name of the argument, before any download", {
  asked <- local_oecd()
  for (bad in list(NULL, character(), NA, NA_character_, 1, "GB", "Australia", "", c("AUS", "all"), list("AUS"))) {
    expect_error(get_oecd_tax(bad), "`countries` must be")
  }
  for (bad in list(NULL, NA, "last year", 20, c(2000, 2001), 2000.5, Inf, "2020-01", 1899, 2027)) {
    expect_error(get_oecd_tax("AUS", bad), "`start_year` must be one year from 1900 to 2026")
  }
  for (bad in list(NULL, NA, "yes", c(TRUE, FALSE))) expect_error(get_oecd_tax("AUS", refresh = bad), "`refresh` must be")
  for (f in list(get_oecd_gdp, get_oecd_cpi, get_oecd_unemployment)) expect_error(f("CHN"), "`countries` must be")
  expect_length(asked(), 0)
})
