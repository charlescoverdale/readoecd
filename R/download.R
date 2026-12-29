# Fetching a table from the OECD. oecd_table() is the only way in.

OECD_API <- "https://sdmx.oecd.org/public/rest/data/"
ISSUES <- "https://github.com/charlescoverdale/readoecd/issues"

# The tables this package reads. `series` names every dimension of the table, in the
# OECD's order, and picks one code for each, so that the reply is one figure for each
# country and period. The same codes are then looked for in the reply. `times` is the
# power of ten that figures are in.
#
# The address does not name a version, so the OECD sends the current one. It leaves old
# versions online without updating them: version 1.0 of the tax table stops at 2022.
TABLES <- list(
  # B1GQ gross domestic product, USD_PPP dollars at purchasing power parities,
  # V current prices, N a level and not a change, T0102 the table by expenditure
  gdp = list(
    title  = "GDP",
    flow   = "OECD.SDD.NAD,DSD_NAMAIN10@DF_TABLE1",
    series = c(FREQ = "A", REF_AREA = "", SECTOR = "S1", COUNTERPART_SECTOR = "S1",
               TRANSACTION = "B1GQ", INSTR_ASSET = "_Z", ACTIVITY = "_Z", EXPENDITURE = "_Z",
               UNIT_MEASURE = "USD_PPP", PRICE_BASE = "V", TRANSFORMATION = "N",
               TABLE_IDENTIFIER = "T0102"),
    times  = "6"
  ),
  # N (methodology) each country's own index, PA per cent a year, _T all items,
  # N (adjustment) not seasonally adjusted, GY the change on a year earlier
  cpi_1999 = list(
    title  = "consumer prices (COICOP 1999)",
    flow   = "OECD.SDD.TPS,DSD_PRICES@DF_PRICES_ALL",
    series = c(REF_AREA = "", FREQ = "A", METHODOLOGY = "N", MEASURE = "CPI", UNIT_MEASURE = "PA",
               EXPENDITURE = "_T", ADJUSTMENT = "N", TRANSFORMATION = "GY")
  ),
  cpi_2018 = list(
    title  = "consumer prices (COICOP 2018)",
    flow   = "OECD.SDD.TPS,DSD_PRICES_COICOP2018@DF_PRICES_C2018_ALL",
    series = c(REF_AREA = "", FREQ = "A", METHODOLOGY = "N", MEASURE = "CPI", UNIT_MEASURE = "PA",
               EXPENDITURE = "_T", ADJUSTMENT = "N", TRANSFORMATION = "GY")
  ),
  # PT_LF_SUB per cent of the labour force, Y seasonally adjusted, _T both sexes,
  # Y_GE15 15 years or over
  unemployment = list(
    title  = "unemployment rates",
    flow   = "OECD.SDD.TPS,DSD_LFS@DF_IALFS_UNE_M",
    series = c(REF_AREA = "", MEASURE = "UNE_LF_M", UNIT_MEASURE = "PT_LF_SUB",
               TRANSFORMATION = "_Z", ADJUSTMENT = "Y", SEX = "_T", AGE = "Y_GE15",
               ACTIVITY = "_Z", FREQ = "M")
  ),
  # S13 general government, _T all taxes, PT_B1GQ per cent of GDP
  tax = list(
    title  = "tax revenue",
    flow   = "OECD.CTP.TPS,DSD_REV_COMP_OECD@DF_RSOECD",
    series = c(REF_AREA = "", MEASURE = "TAX_REV", SECTOR = "S13", STANDARD_REVENUE = "_T",
               CTRY_SPECIFIC_REVENUE = "_T", UNIT_MEASURE = "PT_B1GQ", FREQ = "A")
  )
)

table_url <- function(tab) {
  paste0(OECD_API, tab$flow, ",/", paste(tab$series, collapse = "."), "?format=csvfile")
}

#' Get a table: every country and period
#'
#' A copy saved in the last week is used as it is. Otherwise the table is downloaded.
#' If that fails for a reason that should pass, the last saved copy is used, with a
#' warning that gives its date. If the OECD has moved or changed the table, that is an
#' error: a saved copy would only get older.
#' @param name A name in `TABLES`.
#' @param refresh `TRUE` downloads the table again, and never uses a saved copy.
#' @return A data frame with `country`, `period`, `value` and `status`.
#' @noRd
oecd_table <- function(name, refresh) {
  tab <- TABLES[[name]]
  path <- saved_path(name)
  max_age <- cache_ttl()
  saved <- if (!refresh && file.exists(path)) {
    tryCatch(read_table(readLines(path, warn = FALSE), tab), readoecd_failure = function(e) NULL)
  }
  age <- as.numeric(difftime(Sys.time(), file.mtime(path), units = "hours"))
  if (!is.null(saved) && age < max_age) return(saved)

  tryCatch({
    cli::cli_inform("Downloading {tab$title} from the OECD.")
    lines <- download(table_url(tab))
    x <- read_table(lines, tab)
    save_table(lines, path)
    x
  }, readoecd_failure = function(e) {
    if (e$temporary && !is.null(saved)) {
      date <- as.Date(file.mtime(path))
      cli::cli_warn(c(
        "Could not download {tab$title} from the OECD. Using the copy saved on {date}, which may be out of date.",
        "x" = "{conditionMessage(e)}"
      ), class = "readoecd_warning_saved_copy", call = NULL)
      return(saved)
    }
    cli::cli_abort(c(
      "Could not download {tab$title} from the OECD.",
      "x" = "{conditionMessage(e)}",
      "i" = if (e$temporary) e$advice else
        "Look for a new version of this package, or report it at {.url {ISSUES}}.",
      "i" = "Address: {.url {table_url(tab)}}"
    ), class = c(e$kind, "readoecd_error"), call = NULL)
  })
}

# Something went wrong between here and the OECD. `temporary` means that trying again
# later may help. oecd_table() turns this into a message.
fail <- function(message, kind, temporary = TRUE, advice = "Check your connection and try again later.") {
  stop(structure(
    class = c("readoecd_failure", "error", "condition"),
    list(message = message, call = NULL, kind = kind, temporary = temporary, advice = advice)
  ))
}

#' Send one request to the OECD
#' @return The lines of the reply, or a failure that says what went wrong.
#' @noRd
download <- function(url) {
  req <- httr2::request(url)
  req <- httr2::req_throttle(req, capacity = 5, fill_time_s = 5)
  req <- httr2::req_timeout(req, 60)
  req <- httr2::req_retry(
    req, max_tries = 3, retry_on_failure = TRUE, backoff = function(i) 2 * i,
    # httr2 waits as long as the server asks, which can be an hour. Report a long
    # wait instead.
    is_transient = function(r) {
      wait <- httr2::resp_retry_after(r)
      if (httr2::resp_status(r) == 429L) return(!is.na(wait) && wait <= 20)
      httr2::resp_status(r) >= 500L && (is.na(wait) || wait <= 20)
    }
  )
  req <- httr2::req_error(req, is_error = function(r) FALSE)

  resp <- tryCatch(httr2::req_perform(req), error = function(e) {
    # httr2 wraps the reason that curl gives
    reason <- conditionMessage(if (inherits(e$parent, "error")) e$parent else e)
    fail(paste0("No connection: ", reason), "readoecd_error_network")
  })
  status <- httr2::resp_status(resp)
  body <- if (httr2::resp_has_body(resp)) httr2::resp_body_raw(resp) else raw()
  text <- if (any(body == 0)) "" else rawToChar(body)
  Encoding(text) <- "UTF-8"

  if (status == 429L) {
    wait <- httr2::resp_retry_after(resp)
    when <- if (is.na(wait)) "an hour" else paste(max(1, ceiling(wait / 60)), "minutes")
    fail("You have reached the OECD's limit of about 60 downloads an hour from one connection.",
         "readoecd_error_limit", advice = paste0("Try again in ", when, "."))
  }
  if (status >= 500L) {
    fail(paste0("The OECD's service is not working (HTTP status ", status, ")."),
         "readoecd_error_upstream")
  }
  if (status != 200L && grepl("<html", text, ignore.case = TRUE)) {
    fail(paste0("The OECD's site blocked the request (HTTP status ", status, ")."), "readoecd_error_upstream",
         advice = "It blocks some VPNs and shared networks. Try again later, or from another connection.")
  }
  if (status != 200L) {
    said <- substr(trimws(gsub("<[^>]*>|[[:space:]]+", " ", text)), 1L, 150L)
    fail(paste0("The OECD refused the request (HTTP status ", status, ")",
                if (nzchar(said)) paste0(": ", said), "."),
         "readoecd_error_not_found", temporary = FALSE)
  }
  strsplit(text, "\r?\n")[[1L]]
}

#' Read a reply, and check that it is the series asked for
#' @noRd
read_table <- function(lines, tab) {
  changed <- function(...) fail(paste0(...), "readoecd_error_changed", temporary = FALSE)
  if (!length(lines) || !grepl("(^|,)\"?REF_AREA\"?(,|$)", lines[1L])) {
    fail("The reply was not a table.", "readoecd_error_upstream")
  }
  # Text everywhere, so that no code turns into a number. A line that is cut short is
  # an error.
  x <- tryCatch(
    utils::read.csv(text = lines, colClasses = "character", na.strings = "",
                    check.names = FALSE, fill = FALSE),
    error = function(e) fail("The reply was not complete.", "readoecd_error_upstream")
  )
  codes <- c(tab$series, UNIT_MULT = tab$times)
  codes <- codes[names(codes) != "REF_AREA"]
  absent <- setdiff(c(names(codes), "TIME_PERIOD", "OBS_VALUE", "OBS_STATUS"), names(x))
  if (length(absent)) changed("The table has changed: it no longer has ", toString(absent), ".")
  if (!nrow(x)) changed("The table has changed: it has no figures for this series.")
  for (n in names(codes)) {
    other <- setdiff(x[[n]], codes[[n]])
    if (length(other)) {
      changed("The table has changed: ", n, " is ", toString(utils::head(other, 3L)), ", not ", codes[[n]], ".")
    }
  }

  value <- suppressWarnings(as.numeric(x$OBS_VALUE))
  odd <- is.na(value) & !is.na(x$OBS_VALUE) & x$OBS_VALUE != "NaN"
  if (any(odd)) changed("Some figures are not numbers: ", toString(utils::head(x$OBS_VALUE[odd], 3L)), ".")
  form <- if (codes[["FREQ"]] == "M") "^[0-9]{4}-(0[1-9]|1[0-2])$" else "^[0-9]{4}$"
  odd <- !grepl(form, x$TIME_PERIOD)
  if (any(odd)) changed("Some dates cannot be read: ", toString(utils::head(x$TIME_PERIOD[odd], 3L)), ".")
  if (anyDuplicated(x[c("REF_AREA", "TIME_PERIOD")])) {
    changed("The table has changed: it has several figures for one country and period.")
  }

  x <- data.frame(country = x$REF_AREA, period = x$TIME_PERIOD, value = value, status = x$OBS_STATUS,
                  stringsAsFactors = FALSE)
  x[!is.na(x$value), , drop = FALSE]
}
