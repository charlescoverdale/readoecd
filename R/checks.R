# Checks on what the user types.

# How to show a value in an error message, whatever it is
shown <- function(x) {
  if (is.null(x)) return("NULL")
  if (!is.atomic(x)) return(paste0("an object of class ", class(x)[1L]))
  if (!length(x)) return("nothing")
  if (is.character(x)) x <- ifelse(is.na(x), "NA", paste0("\"", x, "\""))
  toString(utils::head(format(x, trim = TRUE), 5L))
}

# Check the arguments that every get_oecd_*() function has, before anything is
# downloaded. `named` is FALSE if the user asked for every member.
check_request <- function(countries, start_year, refresh) {
  codes <- check_countries(countries)
  check_flag(refresh, "refresh")
  list(codes = codes, named = length(codes) < nrow(list_oecd_countries()), start = check_start_year(start_year))
}

# The codes asked for, in capitals and without repeats, or every member's
check_countries <- function(countries) {
  members <- list_oecd_countries()$iso3
  if (is.factor(countries)) countries <- as.character(countries)
  ok <- is.character(countries) && length(countries) > 0L
  if (ok && identical(tolower(trimws(countries)), "all")) return(members)
  codes <- if (ok) unique(toupper(trimws(countries))) else NA
  bad <- if (ok) countries[!toupper(trimws(countries)) %in% members] else countries
  if (!ok || length(bad)) {
    cli::cli_abort(c(
      "{.arg countries} must be {.val all}, or three-letter codes of OECD members such as {.val AUS}.",
      "x" = "Got {shown(bad)}.",
      "i" = "{.fn list_oecd_countries} gives the codes."
    ), call = NULL)
  }
  codes
}

check_start_year <- function(start_year) {
  now <- as.integer(format(today(), "%Y"))
  ok <- (is.numeric(start_year) || is.character(start_year)) && length(start_year) == 1L &&
    grepl("^[0-9]{4}$", trimws(as.character(start_year)))
  if (!ok || as.integer(start_year) < 1900L || as.integer(start_year) > now) {
    cli::cli_abort(c("{.arg start_year} must be one year from 1900 to {now}, such as {.val {2000}}.",
                     "x" = "Got {shown(start_year)}."), call = NULL)
  }
  as.integer(start_year)
}

check_flag <- function(x, arg) {
  if (!is.logical(x) || length(x) != 1L || is.na(x)) {
    cli::cli_abort(c("{.arg {arg}} must be {.code TRUE} or {.code FALSE}.",
                     "x" = "Got {shown(x)}."), call = NULL)
  }
}

# So that tests can set the date
today <- function() Sys.Date()
