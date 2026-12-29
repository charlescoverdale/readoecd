# A stand-in for the OECD, so that no test needs the internet. The files are small
# extracts of its replies on 28 December 2026.

quiet <- function(x) suppressMessages(x)
fixture <- function(name) testthat::test_path("files", paste0(name, ".csv"))
text_of <- function(path) paste0(paste(readLines(path), collapse = "\r\n"), "\r\n")

# `replies`: by name of table, what to send in place of its file: text, or a status
# code, or a whole httr2 response. Returns a function that gives the tables asked for
# so far.
local_oecd <- function(replies = list(), cache = withr::local_tempdir(.local_envir = env),
                       date = as.Date("2026-12-28"), env = parent.frame()) {
  urls <- vapply(TABLES, table_url, "")
  asked <- character()
  httr2::local_mocked_responses(function(req) {
    name <- names(urls)[urls == req$url]
    asked <<- c(asked, name)
    x <- replies[[name]]
    if (is.null(x)) x <- text_of(fixture(name))
    if (inherits(x, "httr2_response")) x
    else if (is.numeric(x)) httr2::response(as.integer(x), url = req$url)
    else httr2::response(200L, url = req$url, body = charToRaw(x))
  }, env = env)
  testthat::local_mocked_bindings(today = function() date, .env = env)
  withr::local_options(readoecd.cache_dir = cache, readoecd.cache_ttl = NULL, .local_envir = env)
  function() asked
}

# A table's file with some text replaced
edited <- function(name, from, to) {
  text <- text_of(fixture(name))
  stopifnot(grepl(from, text))
  gsub(from, to, text)
}

at <- function(x, country, when) x$value[x$country == country & x[[3]] == when]
