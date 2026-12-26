# How the package asks the OECD for data and reads the reply. No network.

old_options <- options(readoecd.cache_dir = tempfile("readoecd-cache-"))

# Answer each request with the next of `bodies` (the last one repeats), and
# remember the addresses asked for.
fake_oecd <- function(bodies, status = 200L, headers = list(), env = parent.frame()) {
  seen <- new.env()
  seen$urls <- character()
  options(readoecd.cache_dir = tempfile("readoecd-cache-"))
  httr2::local_mocked_responses(function(req) {
    seen$urls <- c(seen$urls, req$url)
    body <- bodies[[min(length(seen$urls), length(bodies))]]
    httr2::response(status_code = status, url = req$url, headers = headers,
                    body = if (nzchar(body)) charToRaw(enc2utf8(body)) else raw())
  }, env = env)
  seen
}
quiet <- function(x) suppressMessages(x)

rows <- function(area, name, when, value, ...) {
  d <- data.frame(STRUCTURE = "DATAFLOW", REF_AREA = area, `Reference area` = name, TIME_PERIOD = when,
                  OBS_VALUE = value, ..., check.names = FALSE)
  con <- textConnection("out", "w", local = TRUE, encoding = "UTF-8")
  utils::write.csv(d, con, row.names = FALSE, na = "")
  close(con)
  paste0(paste(out, collapse = "\n"), "\n")
}
two <- rows(c("GBR", "AUS", "GBR", "OECD"), c("United Kingdom", "Australia", "United Kingdom", "OECD"),
            c(2021, 2020, 2020, 2020), c(1.5, 2.5, NA, 9))

functions <- list(
  gdp = get_oecd_gdp, cpi = get_oecd_cpi, tax = get_oecd_tax, deficit = get_oecd_deficit,
  health = get_oecd_health, education = get_oecd_education,
  productivity = get_oecd_productivity, current_account = get_oecd_current_account
)

test_that("each function asks for one series, not a whole table", {
  # Every part of the key that has several values in the table is filled in.
  keys <- c(
    gdp = "DF_TABLE1,2.0/A.AUS+GBR...B1GQ....USD_PPP.V..?",
    cpi = "DF_PRICES_ALL,1.0/AUS+GBR.A.N.CPI.PA._T.N.GY?",
    tax = "DF_RSOECD,2.0/AUS+GBR.TAX_REV.S13._T._T.PT_B1GQ.A?",
    deficit = "DF_NAAG,1.0/A.AUS+GBR.B9S13.PT_B1GQ.?",
    health = "DF_SHA,1.1/AUS+GBR.A.EXP_HEALTH.PT_B1GQ._T.._T.._T...?",
    education = "DF_UOE_FIN_INDIC_SOURCE_NATURE,3.2/AUS+GBR.EXP.ISCED11_1T8._T.INST_EDU.DIR_EXP._Z.PT_B1GQ.?",
    productivity = "DF_PDB,2.0/AUS+GBR.A.GDPHRS._T.USD_PPP_H.LR.N..PPP?",
    current_account = "DF_BOP,1.1/AUS+GBR.WXD.CA.B.T.A.USD_EXC.N?"
  )
  for (f in names(functions)) {
    seen <- fake_oecd(two)
    out <- quiet(functions[[f]](c("aus", " GBR", "AUS"), start_year = 2020))
    expect_match(seen$urls[1], keys[[f]], fixed = TRUE)
    expect_match(seen$urls[1], "startPeriod=2020", fixed = TRUE)
    expect_equal(out$country, c("AUS", "GBR"), info = f)
    expect_equal(out$country_name, c("Australia", "United Kingdom"), info = f)
    expect_equal(out$year, c(2020L, 2021L), info = f)
    expect_equal(out$value, c(2.5, 1.5), info = f)
    expect_named(out, c("country", "country_name", "year", "series", "value", "unit"))
  }
})

test_that("two values for one country and year are an error, not two rows", {
  # Until 0.3.5 get_oecd_education() returned over 100 rows for each country
  # and year, with nothing to tell them apart.
  twice <- rows("AUS", "Australia", c(2020, 2020), c(1, 2))
  for (f in setdiff(names(functions), "cpi")) {
    fake_oecd(twice)
    expect_error(quiet(functions[[f]]("AUS")), "several values", class = "readoecd_table_error")
  }
})

test_that("inflation comes from the old table, then the new one", {
  seen <- fake_oecd(list(
    rows(c("JPN", "JPN", "GBR"), c("Japan", "Japan", "United Kingdom"), c(2019, 2020, 2020), c(0.5, 0, 1)),
    rows(c("JPN", "JPN", "CHL"), c("Japan", "Japan", "Chile"), c(2020, 2021, 2021), c(0.1, -0.2, 4.5))
  ))
  out <- quiet(get_oecd_cpi(c("JPN", "GBR", "CHL"), start_year = 2019))
  expect_length(seen$urls, 2L)
  expect_match(seen$urls[2], "DF_PRICES_C2018_ALL,1.0/JPN+GBR+CHL.A.N.CPI.PA._T.N.GY?", fixed = TRUE)
  expect_equal(paste(out$country, out$year), c("CHL 2021", "GBR 2020", "JPN 2019", "JPN 2020", "JPN 2021"))
  expect_equal(out$value, c(4.5, 1, 0.5, 0, -0.2))
  # One table with nothing in it is not a failure.
  one <- oecd_parse(strsplit(rows("GBR", "United Kingdom", 2020, 1), "\n")[[1]])
  expect_equal(nrow(cpi_join(one, NULL)), 1L)
  expect_equal(nrow(cpi_join(NULL, one)), 1L)
  expect_null(cpi_join(NULL, NULL))
})

test_that("the Gini uses the current definition where a year has both", {
  fake_oecd(rows("FRA", "France", c(2019, 2020, 2020, 2021), c(0.29, 0.285, 0.278, 0.3),
                 DEFINITION = c("D_PREV", "D_PREV", "D_CUR", "D_CUR")))
  out <- quiet(get_oecd_inequality("FRA"))
  expect_equal(out$year, 2019:2021)
  expect_equal(out$value, c(0.29, 0.278, 0.3))
})

test_that("the productivity unit names the OECD's base year", {
  fake_oecd(rows("USA", "United States", 2024, 84.1, BASE_PER = "2020"))
  expect_equal(quiet(get_oecd_productivity("USA"))$unit, "USD PPP per hour, 2020 prices")
  fake_oecd(rows("USA", "United States", 2024, 84.1, BASE_PER = "2025"))
  expect_equal(quiet(get_oecd_productivity("USA"))$unit, "USD PPP per hour, 2025 prices")
})

test_that("unemployment keeps the month", {
  fake_oecd(rows("AUS", "Australia", c("2020-02", "2020-01"), c(5.1, 5.2)))
  out <- quiet(get_oecd_unemployment("AUS", start_year = 2020))
  expect_equal(out$period, c("2020-01", "2020-02"))
  expect_named(out, c("country", "country_name", "period", "series", "value", "unit"))
})

test_that("a member with no data is named", {
  fake_oecd(two)
  expect_warning(quiet(get_oecd_deficit(c("AUS", "GBR", "TUR"))), "Turkiye")
  fake_oecd(two)
  expect_message(get_oecd_deficit("all"), "The OECD has no data for")
  fake_oecd("NoRecordsFound", status = 404L)
  expect_error(quiet(get_oecd_deficit("TUR")), "no data for Turkiye", class = "readoecd_no_data")
})

test_that("each kind of refusal says what happened", {
  fake_oecd("Could not find Dataflow and/or DSD related with this data request", status = 404L)
  expect_error(quiet(get_oecd_gdp("AUS")), "Could not find Dataflow", class = "readoecd_http_error")
  fake_oecd("Not enough key values in query, expecting 5 got {3}", status = 403L)
  expect_error(quiet(get_oecd_gdp("AUS")), "Not enough key values", class = "readoecd_http_error")
  fake_oecd("", status = 429L)
  expect_error(quiet(get_oecd_gdp("AUS")), "rate limit", class = "readoecd_http_error")
  fake_oecd("", status = 503L)
  expect_error(quiet(get_oecd_gdp("AUS")), "temporarily unavailable", class = "readoecd_http_error")
  fake_oecd("<html>Sorry</html>")
  expect_error(quiet(get_oecd_gdp("AUS")), "other than data", class = "readoecd_http_error")
  fake_oecd("")
  expect_error(quiet(get_oecd_gdp("AUS")), "other than data", class = "readoecd_http_error")
  expect_false(dir.exists(getOption("readoecd.cache_dir")))
  httr2::local_mocked_responses(function(req) stop("Could not resolve host {x}"))
  expect_error(quiet(get_oecd_gdp("AUS")), "Could not reach", class = "readoecd_offline_error")
  expect_error(quiet(check_oecd_api()), "Could not reach", class = "readoecd_offline_error")
})

test_that("a long list of countries works, and has the same rows as \"all\"", {
  members <- list_oecd_countries()
  body <- rows(members$iso3, members$name, 2020, seq_len(38))
  fake_oecd(body)
  named <- quiet(get_oecd_gdp(members$iso3))
  fake_oecd(body)
  expect_equal(quiet(get_oecd_gdp("all")), named)
  expect_equal(nrow(named), 38L)
  expect_lt(max(nchar(list.files(getOption("readoecd.cache_dir")))), 60)
})

test_that("the cache answers the second call, keeps requests apart and can be cleared", {
  seen <- fake_oecd(two)
  first <- quiet(get_oecd_tax(c("AUS", "GBR")))
  expect_equal(quiet(get_oecd_tax(c("AUS", "GBR"))), first)
  expect_length(seen$urls, 1L)
  quiet(get_oecd_tax(c("AUS", "GBR"), refresh = TRUE))
  quiet(get_oecd_tax(c("AUS", "GBR"), start_year = 1991))
  expect_length(seen$urls, 3L)
  dir <- getOption("readoecd.cache_dir")
  expect_length(list.files(dir), 2L)
  op <- options(readoecd.cache_ttl = 1)
  on.exit(options(op))
  Sys.setFileTime(list.files(dir, full.names = TRUE), Sys.time() - 2 * 3600)
  quiet(get_oecd_tax(c("AUS", "GBR")))
  expect_length(seen$urls, 4L)
  quiet(clear_oecd_cache())
  expect_length(list.files(dir), 0L)
})

test_that("a cache folder that cannot be written does not lose the data", {
  fake_oecd(two)
  file <- tempfile()
  writeLines("a file, not a folder", file)
  options(readoecd.cache_dir = file)
  expect_warning(out <- quiet(get_oecd_tax(c("AUS", "GBR"))), "Could not save")
  expect_equal(nrow(out), 2L)
})

test_that("bad countries and years are refused before anything is sent", {
  seen <- fake_oecd(two)
  for (bad in list(NULL, character(), NA, 1, "GB", "CHN", "", c("AUS", "all"))) {
    expect_error(get_oecd_gdp(bad))
  }
  for (bad in list(NULL, NA, "last year", 20, c(2000, 2001), 2000.5, Inf, "2020-01")) {
    expect_error(get_oecd_gdp("AUS", start_year = bad), "start_year")
  }
  expect_length(seen$urls, 0L)
  expect_equal(validate_start_year("2000"), 2000L)
})

test_that("names keep their accents", {
  fake_oecd(rows("TUR", "T\u00fcrkiye", 2020, 1))
  expect_equal(quiet(get_oecd_gdp("TUR"))$country_name, "T\u00fcrkiye")
  expect_equal(quiet(get_oecd_gdp("TUR"))$country_name, "T\u00fcrkiye")
})

options(old_options)
