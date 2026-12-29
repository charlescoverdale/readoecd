#' From a table to the result
#'
#' Keeps the countries and years asked for, in order, and tells the user what is
#' missing. A figure that the OECD does not have is a row that is not there, never an
#' `NA`, so gaps are named too.
#' @param x From `oecd_table()`.
#' @param asked From `check_request()`.
#' @param period What to call the column with the date: `"year"` or `"period"`.
#' @noRd
oecd_result <- function(x, asked, series, unit, period = "year") {
  members <- list_oecd_countries()
  x <- x[x$country %in% members$iso3, , drop = FALSE]
  ends <- sort(as.vector(tapply(x$period, x$country, max)))
  usual <- ends[ceiling(length(ends) / 2)]
  x <- x[x$country %in% asked$codes, , drop = FALSE]
  x <- x[order(x$country, x$period), , drop = FALSE]
  last <- tapply(x$period, x$country, max)
  x <- x[as.integer(substr(x$period, 1L, 4L)) >= asked$start, , drop = FALSE]
  rownames(x) <- NULL

  say_missing(x, asked, last, usual)
  say_breaks(x)

  out <- data.frame(
    country      = x$country,
    country_name = members$name[match(x$country, members$iso3)],
    when         = if (period == "year") as.integer(x$period) else x$period,
    series       = rep_len(series, nrow(x)),
    value        = x$value,
    unit         = rep_len(unit, nrow(x)),
    status       = unname(STATUS[x$status]),
    stringsAsFactors = FALSE
  )
  other <- is.na(out$status) & !x$status %in% c("A", NA)
  out$status[other] <- paste0("other (", x$status[other], ")")
  names(out)[3L] <- period
  out
}

# The OECD's marks on a figure, in words. "A" is an ordinary one, and stays NA. Its list
# (CL_OBS_STATUS) has others, such as "S" for strikes and special events. No table here
# used one in December 2026.
STATUS <- c(B = "break", E = "estimated", F = "forecast", P = "provisional", U = "low reliability")

# "Japan (2020)", for codes and something to say about each
label <- function(codes, what = NULL) {
  members <- list_oecd_countries()
  out <- members$name[match(codes, members$iso3)]
  if (is.null(what)) out else paste0(out, " (", what, ")")
}

# Count months or years, so that a gap is a step of more than one
steps <- function(period) {
  n <- as.integer(substr(period, 1L, 4L))
  if (length(period) && nchar(period[1L]) > 4L) n <- n * 12L + as.integer(substr(period, 6L, 7L)) - 1L
  n
}

#' Say which countries have no figures, or stop early, and where there are gaps
#' @param last The last period in the whole table, for each country asked for.
#' @param usual The last period of the middle one of all the members.
#' @noRd
say_missing <- function(x, asked, last, usual) {
  absent <- setdiff(asked$codes, names(last))
  early <- setdiff(names(last), x$country)
  lines <- c(
    if (length(absent)) "The OECD's table has no figures for {label(absent)}.",
    if (length(early) == length(asked$codes) && length(early) > 1L) {
      "The OECD has no figures from {asked$start} on. The last are for {max(last)}."
    } else if (length(early)) {
      "The OECD has no figures from {asked$start} on for {label(early)}. The last {?is/are} for {unname(last[early])}."
    }
  )
  # Asking for a country by name and not getting it deserves a warning
  if (length(lines) && asked$named) {
    cli::cli_warn(lines, class = "readoecd_warning_no_data", call = NULL)
  } else if (length(lines)) {
    cli::cli_inform(lines)
  }

  # The OECD sometimes moves a country, or everything, to another table, and leaves
  # the old one as it was
  last <- last[names(last) %in% x$country]
  now <- if (any(nchar(last) > 4L)) format(today(), "%Y-%m") else format(today(), "%Y")
  limit <- if (nchar(now) > 4L) 12L else 3L
  old <- names(last)[steps(now) - steps(last) > limit]
  if (length(old)) {
    cli::cli_warn(c(
      "The latest figures are old for {label(old, last[old])}.",
      "i" = "The OECD may have moved them to another table. Look for a new version of this package."
    ), class = "readoecd_warning_old", call = NULL)
  }

  # Countries that stop before most others in the table, or go on after them. Taking
  # the last row of each would then mix years. Months differ by two or three as a rule.
  behind <- if (length(last)) steps(usual) - steps(last)
  slack <- if (any(nchar(usual) > 4L)) 3L else 0L
  early <- setdiff(names(last)[behind > slack], old)
  late <- names(last)[behind < -slack]
  if (length(early) || length(late)) {
    cli::cli_inform(c(
      "Most countries' figures go up to {usual}.",
      if (length(early)) "They stop earlier for {label(early, last[early])}.",
      if (length(late)) "They go on longer for {label(late, last[late])}."
    ))
  }

  n <- nrow(x)
  gap <- which(x$country[-1L] == x$country[-n] & diff(steps(x$period)) > 1L)
  if (length(gap)) {
    cli::cli_inform("There is a gap in the figures for {label(x$country[gap], paste('after', x$period[gap]))}. The OECD has none for that time.")
  }
}

say_breaks <- function(x) {
  b <- x[x$status %in% "B", , drop = FALSE]
  if (nrow(b)) {
    cli::cli_inform("The OECD marks a break in the series for {label(b$country, b$period)}. Figures before and after may not be comparable.")
  }
}
