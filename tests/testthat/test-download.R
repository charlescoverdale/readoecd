ask <- function(...) quiet(get_oecd_tax("GBR", start_year = 2025, ...))$value
uk <- 34.64657

test_that("each address picks one series, and leaves the version open", {
  key <- function(name) sub(".*/(.*)[?].*", "\\1", table_url(TABLES[[name]]))
  expect_equal(key("gdp"), "A..S1.S1.B1GQ._Z._Z._Z.USD_PPP.V.N.T0102")
  expect_equal(key("cpi_1999"), ".A.N.CPI.PA._T.N.GY")
  expect_equal(key("cpi_2018"), key("cpi_1999"))
  expect_equal(key("unemployment"), ".UNE_LF_M.PT_LF_SUB._Z.Y._T.Y_GE15._Z.M")
  expect_equal(table_url(TABLES$tax), paste0(
    "https://sdmx.oecd.org/public/rest/data/OECD.CTP.TPS,DSD_REV_COMP_OECD@DF_RSOECD,/",
    ".TAX_REV.S13._T._T.PT_B1GQ.A?format=csvfile"))
})

test_that("a table is downloaded once a week, whatever the countries and years", {
  asked <- local_oecd()
  expect_equal(ask(), uk, tolerance = 1e-6)
  for (code in c("FRA", "DNK", "MEX")) quiet(get_oecd_tax(code))
  expect_equal(asked(), "tax")
  ask(refresh = TRUE)
  expect_length(asked(), 2)

  Sys.setFileTime(list.files(cache_dir(), full.names = TRUE), Sys.time() - 86400 * 8)
  ask()
  expect_length(asked(), 3)
  withr::local_options(readoecd.cache_ttl = 0)
  ask()
  expect_length(asked(), 4)
  for (bad in list(-1, "a", NA, c(1, 2))) {
    withr::local_options(readoecd.cache_ttl = bad)
    expect_error(ask(), "readoecd.cache_ttl")
  }
})

web_page <- "<!DOCTYPE html>\n<html><body>We have moved, please \"read, on\"</body></html>"
half <- substr(text_of(fixture("tax")), 1, 5000)
blocked <- httr2::response(403L, body = charToRaw(web_page))
limit <- httr2::response(429L, headers = list(`Retry-After` = "1500"))

test_that("when the OECD is down, the saved copy is used with a warning that gives its date", {
  local_oecd()
  dir <- cache_dir()
  ask()
  good <- readLines(list.files(dir, full.names = TRUE))
  for (down in list(web_page, "", half, blocked, limit)) {
    Sys.setFileTime(list.files(dir, full.names = TRUE), as.POSIXct("2026-12-01 12:00:00"))
    local_oecd(list(tax = down), cache = dir)
    expect_warning(x <- ask(), "saved on 2026-12-01", class = "readoecd_warning_saved_copy")
    expect_equal(x, uk, tolerance = 1e-6)
    # A new copy was asked for, or none was saved
    expect_error(ask(refresh = TRUE), "Could not download tax revenue", class = "readoecd_error")
    expect_identical(readLines(list.files(dir, full.names = TRUE)), good)
    local_oecd(list(tax = down))
    expect_error(ask(), "Could not download tax revenue", class = "readoecd_error")
    expect_length(list.files(cache_dir()), 0)
  }
  httr2::local_mocked_responses(function(req) stop("Could not resolve host: {sdmx.oecd.org}"))
  expect_error(ask(), "Could not resolve host: \\{sdmx", class = "readoecd_error_network")
})

test_that("the limit on downloads is explained, with how long to wait", {
  local_oecd(list(tax = limit))
  expect_error(ask(), "limit of about 60 downloads an hour", class = "readoecd_error_limit")
  expect_error(ask(), "Try again in 25 minutes")
  local_oecd(list(tax = 429))
  expect_error(ask(), "Try again in an hour")
  local_oecd(list(tax = blocked))
  expect_error(ask(), "blocks some VPNs")
})

test_that("a short wait is worth it, an hour is not", {
  sent <- NULL
  httr2::local_mocked_responses(function(req) {
    sent <<- req
    httr2::response(200L, body = charToRaw("x"))
  })
  download("https://sdmx.oecd.org/x")
  again <- sent$policies$retry_is_transient
  busy <- function(status, ...) httr2::response(status, headers = list(...))
  expect_true(again(busy(503L)))
  expect_true(again(busy(429L, `Retry-After` = "5")))
  expect_false(again(busy(429L)))
  expect_false(again(busy(429L, `Retry-After` = "1500")))
  expect_false(again(busy(503L, `Retry-After` = "3600")))
})

test_that("a table that has gone or changed is an error, even with a saved copy", {
  gone <- function(text) httr2::response(404L, body = charToRaw(text))
  tax <- text_of(fixture("tax"))
  first <- strsplit(tax, "\r\n")[[1]][1:2]
  cases <- list(
    list("NoRecordsFound", gone("NoRecordsFound")),
    list("Could not find Dataflow", gone("Could not find Dataflow and/or DSD related with this data request")),
    list("no longer has STANDARD_REVENUE", edited("tax", "STANDARD_REVENUE", "REVENUE")),
    list("UNIT_MEASURE is USD, not PT_B1GQ", edited("tax", "PT_B1GQ", "USD")),
    list("not numbers: n/a", edited("tax", "34\\.6465[0-9]*", "n/a")),
    list("dates cannot be read: 2025-26", edited("tax", ",2025,", ",2025-26,")),
    list("several figures", edited("tax", ",2025,", ",2024,")),
    list("no figures for this series", paste0(first[1], "\r\n"))
  )
  local_oecd()
  dir <- cache_dir()
  ask()
  Sys.setFileTime(list.files(dir, full.names = TRUE), Sys.time() - 86400 * 8)
  for (case in cases) {
    local_oecd(list(tax = case[[2]]), cache = dir)
    expect_error(ask(), case[[1]], class = "readoecd_error")
    expect_error(ask(), "Look for a new version of this package")
  }
  # GDP in billions would be out by a thousand
  local_oecd(list(gdp = edited("gdp", ",6,_Z", ",9,_Z")))
  expect_error(quiet(get_oecd_gdp()), "UNIT_MULT is 9, not 6")
})

test_that("a figure the OECD leaves blank is a missing row", {
  for (blank in c("", "NaN")) {
    local_oecd(list(tax = edited("tax", "34\\.6465[0-9]*", blank)))
    expect_warning(x <- ask(), "The last is for 2024")
    expect_length(x, 0)
  }
})

test_that("a folder that cannot be written to does not lose the data", {
  file <- withr::local_tempfile(lines = "not a folder")
  local_oecd(cache = file)
  expect_warning(x <- ask(), "Cannot save files")
  expect_equal(x, uk, tolerance = 1e-6)
})

test_that("clearing the cache leaves the user's own files alone", {
  local_oecd()
  dir <- cache_dir()
  ask()
  old <- c("gdp_all_2000.csv", "tax_0123456789abcdef0123456789abcdef.csv")  # from earlier versions
  for (f in old) writeLines("\"STRUCTURE\",\"STRUCTURE_ID\"", file.path(dir, f))
  mine <- c("thesis.docx", "gdp_growth_2024.csv", "readoecd_notes.txt", "results/model.csv")
  dir.create(file.path(dir, "results"))
  for (f in mine) writeLines("a,b", file.path(dir, f))

  expect_message(n <- clear_oecd_cache(), "Deleted 3 saved files")
  expect_equal(n, 3)
  expect_setequal(list.files(dir, recursive = TRUE), mine)
  expect_equal(quiet(clear_oecd_cache()), 0)
  withr::local_options(readoecd.cache_dir = 1)
  expect_error(clear_oecd_cache(), "readoecd.cache_dir")
})
