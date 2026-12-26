# Core utilities: cache management, API fetch, country validation

OECD_API_BASE <- "https://sdmx.oecd.org/public/rest/data"

# Cache directory (base R, no rappdirs)
oecd_cache_dir <- function() {
  getOption("readoecd.cache_dir", default = tools::R_user_dir("readoecd", "cache"))
}

# Cache lifetime in hours, from the readoecd.cache_ttl option. OECD
# datasets are updated as members report (monthly for the CPI and
# unemployment series), so a cached copy older than this is fetched again.
# The default is 7 days, which keeps repeat calls well under the API's
# rate limit.
oecd_cache_ttl <- function() {
  ttl <- getOption("readoecd.cache_ttl", default = 24 * 7)
  if (!is.numeric(ttl) || length(ttl) != 1L || is.na(ttl) || ttl < 0) {
    cli::cli_abort("Option {.code readoecd.cache_ttl} must be a single non-negative number of hours.")
  }
  ttl
}

# Cache file: the function's tag and the MD5 of the whole address, so two
# different requests never share a file and a long list of countries does not
# make a name too long for the disk.
oecd_cache_path <- function(tag, url) {
  tmp <- tempfile()
  on.exit(unlink(tmp))
  writeBin(charToRaw(enc2utf8(url)), tmp)
  file.path(oecd_cache_dir(), paste0(tag, "_", unname(tools::md5sum(tmp)), ".csv"))
}

# Write beside the final file, then move it there: an interrupted write never
# leaves half a file or destroys a good copy.
oecd_cache_write <- function(lines, path) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  part <- tempfile("part_", tmpdir = dirname(path))
  on.exit(unlink(part))
  ok <- tryCatch(suppressWarnings({
    writeLines(lines, part, useBytes = TRUE)
    file.rename(part, path)
  }), error = function(e) FALSE)
  if (!ok) {
    cli::cli_warn("Could not save the download in {.path {dirname(path)}}. The data are returned as usual.")
  }
}

# Every column is text except the value: a code must not become a number.
oecd_parse <- function(lines) {
  df <- utils::read.csv(
    text = lines, stringsAsFactors = FALSE, check.names = FALSE,
    colClasses = "character", na.strings = "", encoding = "UTF-8"
  )
  df$OBS_VALUE <- suppressWarnings(as.numeric(df$OBS_VALUE))
  df
}

# Send one request to the OECD. The reply comes back whatever its status.
oecd_send <- function(url, seconds) {
  req <- httr2::request(url)
  req <- httr2::req_timeout(req, seconds)
  # The OECD allows about 60 downloads an hour. This spaces out a loop over
  # countries or functions.
  req <- httr2::req_throttle(req, capacity = 5, fill_time_s = 5)
  req <- httr2::req_retry(
    req, max_tries = 3, backoff = ~ 5,
    is_transient = function(resp) {
      # httr2 sleeps for as long as the server asks, which can be an hour. A
      # long wait is reported instead.
      wait <- httr2::resp_retry_after(resp)
      httr2::resp_status(resp) >= 500L ||
        (httr2::resp_status(resp) == 429L && !is.na(wait) && wait <= 20)
    }
  )
  req <- httr2::req_error(req, is_error = function(resp) FALSE)
  tryCatch(
    httr2::req_perform(req),
    error = function(e) {
      cli::cli_abort(c(
        "Could not reach the OECD API.",
        "i" = "The OECD's service may be busy, or your connection may be down. Try again later.",
        "x" = "{conditionMessage(e)}"
      ), class = "readoecd_offline_error", call = NULL)
    }
  )
}

oecd_body <- function(resp) {
  if (httr2::resp_has_body(resp)) httr2::resp_body_string(resp) else ""
}

# Turn a refusal into an error that says what happened.
oecd_refused <- function(resp, tag) {
  status <- httr2::resp_status(resp)
  if (status == 429L) {
    cli::cli_abort(c(
      "The OECD's rate limit has been reached.",
      "i" = "It allows about 60 downloads an hour. Wait before trying again.",
      "i" = "Data already downloaded are still read from the cache."
    ), class = "readoecd_http_error", call = NULL)
  }
  if (status >= 500L) {
    cli::cli_abort(c(
      "The OECD API is temporarily unavailable (HTTP {status}).",
      "i" = "Try again later."
    ), class = "readoecd_http_error", call = NULL)
  }
  reply <- substr(trimws(gsub("<[^>]*>|[[:space:]]+", " ", oecd_body(resp))), 1L, 150L)
  cli::cli_abort(c(
    "The OECD API refused the request for {.val {tag}} (HTTP {status}).",
    if (nzchar(reply)) c("x" = "The OECD says: {reply}"),
    "i" = "The OECD has probably moved or changed this table. Check for a newer version of readoecd, or report it at {.url https://github.com/charlescoverdale/readoecd/issues}."
  ), class = "readoecd_http_error", call = NULL)
}

# Download one table, or read it from the cache. `key` is the OECD's key with
# COUNTRIES in place of the countries. The result has the OECD's own columns.
# NULL means the OECD has nothing for these countries and years.
oecd_fetch <- function(dataflow, key, tag, countries, start_year, refresh = FALSE) {
  areas <- if (is.null(countries)) "" else paste(countries, collapse = "+")
  url <- paste0(
    OECD_API_BASE, "/", dataflow, "/", sub("COUNTRIES", areas, key, fixed = TRUE),
    "?startPeriod=", start_year, "&format=csvfilewithlabels"
  )
  path <- oecd_cache_path(tag, url)
  if (!refresh && file.exists(path)) {
    age <- difftime(Sys.time(), file.info(path)$mtime, units = "hours")
    if (as.numeric(age) < oecd_cache_ttl()) {
      return(oecd_parse(readLines(path, warn = FALSE, encoding = "UTF-8")))
    }
  }

  cli::cli_inform("Downloading from OECD API...")
  resp <- oecd_send(url, 120)
  # The OECD answers 404 both when a table has gone and when it has no rows
  # for the request. Only the words differ.
  if (httr2::resp_status(resp) == 404L && grepl("NoRecordsFound", oecd_body(resp), fixed = TRUE)) {
    return(NULL)
  }
  if (httr2::resp_status(resp) != 200L) oecd_refused(resp, tag)

  lines <- strsplit(oecd_body(resp), "\r?\n")[[1L]]
  needed <- c("REF_AREA", "Reference area", "TIME_PERIOD", "OBS_VALUE")
  if (length(lines) == 0L || !all(vapply(needed, grepl, TRUE, x = lines[[1L]], fixed = TRUE))) {
    cli::cli_abort("The OECD API sent something other than data for {.val {tag}}. Try again later.",
                   class = "readoecd_http_error", call = NULL)
  }
  if (length(lines) < 2L) return(NULL)
  df <- oecd_parse(lines)
  oecd_cache_write(lines, path)
  df
}

# The result every get_oecd_*() function returns: members only, no blanks,
# in order, and one row for each country and period.
#
# More than one row means the OECD has split the table in a way this version
# does not know about. The rows cannot be told apart in the result, so that is
# an error.
oecd_result <- function(df, countries, series, unit, period = "year") {
  if (is.null(df)) {
    df <- data.frame(REF_AREA = character(), `Reference area` = character(),
                     TIME_PERIOD = character(), OBS_VALUE = numeric(), check.names = FALSE)
  }
  df <- df[df$REF_AREA %in% list_oecd_countries()$iso3 & !is.na(df$OBS_VALUE), , drop = FALSE]
  if (anyDuplicated(df[c("REF_AREA", "TIME_PERIOD")])) {
    cli::cli_abort(c(
      "The OECD now gives several values for the same country and period in {.val {series}}.",
      "i" = "The table has changed. Please report it at {.url https://github.com/charlescoverdale/readoecd/issues}."
    ), class = "readoecd_table_error", call = NULL)
  }
  oecd_say_missing(countries, unique(df$REF_AREA))
  df <- df[order(df$REF_AREA, df$TIME_PERIOD), , drop = FALSE]
  out <- data.frame(
    country      = df$REF_AREA,
    country_name = df[["Reference area"]],
    when         = if (period == "year") as.integer(df$TIME_PERIOD) else df$TIME_PERIOD,
    series       = rep_len(series, nrow(df)),
    value        = df$OBS_VALUE,
    unit         = rep_len(unit, nrow(df)),
    stringsAsFactors = FALSE
  )
  names(out)[3L] <- period
  rownames(out) <- NULL
  out
}

# Say which countries came back with nothing. `countries` is NULL for all.
oecd_say_missing <- function(countries, got) {
  members <- list_oecd_countries()
  asked <- if (is.null(countries)) members$iso3 else countries
  none <- members$name[members$iso3 %in% setdiff(asked, got)]
  if (length(none) == 0L) return(invisible())
  if (length(none) == length(asked)) {
    cli::cli_abort("The OECD has no data for {none} in this table and period.",
                   class = "readoecd_no_data", call = NULL)
  }
  if (is.null(countries)) {
    cli::cli_inform("The OECD has no data for {none} in this table and period.")
  } else {
    cli::cli_warn("The OECD has no data for {none} in this table and period.", call = NULL)
  }
}

# The earliest year: one whole number.
validate_start_year <- function(start_year) {
  ok <- length(start_year) == 1L && !is.na(start_year) &&
    grepl("^[12][0-9]{3}$", trimws(as.character(start_year)))
  if (!ok) cli::cli_abort("{.arg start_year} must be one year, such as {.val {2000}}.", call = NULL)
  as.integer(start_year)
}

#' List OECD member countries
#'
#' Returns a data frame of the 38 OECD member countries with their ISO 3166-1
#' alpha-3 codes and English names. No network call is required.
#'
#' @return A data frame with columns:
#' \describe{
#'   \item{iso3}{ISO 3166-1 alpha-3 country code (character)}
#'   \item{name}{English country name (character)}
#' }
#'
#' @examples
#' list_oecd_countries()
#'
#' @family utilities
#' @export
list_oecd_countries <- function() {
  data.frame(
    iso3 = c(
      "AUS", "AUT", "BEL", "CAN", "CHL", "COL", "CRI", "CZE",
      "DNK", "EST", "FIN", "FRA", "DEU", "GRC", "HUN", "ISL",
      "IRL", "ISR", "ITA", "JPN", "KOR", "LVA", "LTU", "LUX",
      "MEX", "NLD", "NZL", "NOR", "POL", "PRT", "SVK", "SVN",
      "ESP", "SWE", "CHE", "TUR", "GBR", "USA"
    ),
    name = c(
      "Australia", "Austria", "Belgium", "Canada", "Chile", "Colombia",
      "Costa Rica", "Czech Republic", "Denmark", "Estonia", "Finland",
      "France", "Germany", "Greece", "Hungary", "Iceland", "Ireland",
      "Israel", "Italy", "Japan", "Korea", "Latvia", "Lithuania",
      "Luxembourg", "Mexico", "Netherlands", "New Zealand", "Norway",
      "Poland", "Portugal", "Slovak Republic", "Slovenia", "Spain",
      "Sweden", "Switzerland", "Turkiye", "United Kingdom", "United States"
    ),
    stringsAsFactors = FALSE
  )
}

# Check country codes. NULL stands for every member.
validate_countries <- function(countries) {
  if (identical(countries, "all")) return(NULL)
  if (!is.character(countries) || length(countries) == 0L) {
    cli::cli_abort("{.arg countries} must be {.val all} or one or more ISO3 codes, such as {.val AUS}.",
                   call = NULL)
  }
  valid <- list_oecd_countries()$iso3
  countries <- unique(toupper(trimws(countries)))
  bad <- setdiff(countries, valid)
  if (length(bad) > 0) {
    cli::cli_abort(c(
      "{.val {bad}} {?is/are} not valid OECD member ISO3 code{?s}.",
      "i" = "Run {.fn list_oecd_countries} to see all 38 member codes.",
      "i" = "Partner countries such as China and India are not included."
    ), call = NULL)
  }
  countries
}

#' Check OECD API connectivity
#'
#' Tests the OECD API by making a small live request. Useful for diagnosing
#' connectivity issues or confirming the API is responding normally.
#'
#' @return Invisibly returns `TRUE` if the API is reachable, otherwise throws
#'   an error.
#'
#' @examples
#' \dontrun{
#' check_oecd_api()
#' }
#'
#' @family utilities
#' @export
check_oecd_api <- function() {
  resp <- oecd_send(paste0(
    OECD_API_BASE,
    "/OECD.SDD.TPS,DSD_LFS@DF_IALFS_UNE_M,1.0/",
    "AUS..PT_LF_SUB._Z.Y._T.Y_GE15._Z.M",
    "?startPeriod=2024&lastNObservations=1&format=csvfilewithlabels"
  ), 30)
  if (httr2::resp_status(resp) != 200L) oecd_refused(resp, "check")
  cli::cli_inform("OECD API is reachable.")
  invisible(TRUE)
}

# The files in the cache folder that this package wrote. The default folder
# is the package's own. A folder set with options(readoecd.cache_dir = ) may
# also hold the user's work, so there only files with the names this package
# gives them count. Names that a user might also choose are checked against
# the first line of the file.
.oecd_cache_files <- function(dir) {
  files <- list.files(dir, full.names = TRUE)
  own <- tools::R_user_dir("readoecd", "cache")
  if (normalizePath(dir, mustWork = FALSE) == normalizePath(own, mustWork = FALSE)) {
    return(files)
  }
  pattern <- paste0(
    "^(cpi|deficit|edu|gdp|health|inequality|productivity|tax|",
    "trade|une)_(.+_[0-9]{4}|[0-9a-f]{32})\\.csv$"
  )
  files <- files[grepl(pattern, basename(files)) & !dir.exists(files)]
  ours <- vapply(files, function(f) {
    head <- tryCatch(readLines(f, n = 1L, warn = FALSE), error = function(e) "")
    length(head) == 1L && grepl('^"?(STRUCTURE|DATAFLOW)"?,', head)
  }, logical(1L))
  files[ours]
}

# How many other files and folders are in the cache folder.
.oecd_cache_others <- function(dir) {
  length(setdiff(list.files(dir), basename(.oecd_cache_files(dir))))
}

#' Clear the readoecd local cache
#'
#' Deletes all files cached by `readoecd` on your local machine. After
#' clearing, the next call to any `get_oecd_*()` function will re-download
#' from the OECD API.
#'
#' Cached files are used for 7 days and then downloaded again; set
#' `options(readoecd.cache_ttl = )` to a number of hours to change this.
#'
#' In a folder set with `options(readoecd.cache_dir = )`, only files that
#' readoecd downloaded are deleted. Anything else there is left alone.
#'
#' @return Invisibly returns the number of files deleted.
#'
#' @examples
#' \donttest{
#' op <- options(readoecd.cache_dir = file.path(tempdir(), "readoecd"))
#' clear_oecd_cache()
#' options(op)
#' }
#'
#' @family utilities
#' @export
clear_oecd_cache <- function() {
  d <- oecd_cache_dir()
  if (!dir.exists(d)) {
    cli::cli_inform("Cache directory does not exist -- nothing to clear.")
    return(invisible(0L))
  }
  files <- .oecd_cache_files(d)
  others <- .oecd_cache_others(d)
  n <- length(files)
  if (n == 0L) {
    cli::cli_inform("Cache is already empty.")
    return(invisible(0L))
  }
  file.remove(files)
  cli::cli_inform("Cleared {n} cached file{?s}.")
  if (others > 0L) {
    cli::cli_inform("Left {others} other file{?s} or folder{?s} there alone.")
  }
  invisible(n)
}
