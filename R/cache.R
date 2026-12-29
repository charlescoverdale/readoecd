# Saved copies of the OECD's tables, one file for each.

cache_dir <- function() {
  dir <- getOption("readoecd.cache_dir", default = tools::R_user_dir("readoecd", "cache"))
  if (!is.character(dir) || length(dir) != 1L || is.na(dir) || !nzchar(dir)) {
    cli::cli_abort("The option {.code readoecd.cache_dir} must be the path of one folder.", call = NULL)
  }
  dir
}

# How many hours a saved copy is used for
cache_ttl <- function() {
  ttl <- getOption("readoecd.cache_ttl", default = 24 * 7)
  if (!is.numeric(ttl) || length(ttl) != 1L || is.na(ttl) || ttl < 0) {
    cli::cli_abort("The option {.code readoecd.cache_ttl} must be a number of hours, 0 or more.", call = NULL)
  }
  ttl
}

saved_path <- function(name) file.path(cache_dir(), paste0("readoecd_", name, ".csv"))

# The file goes to a temporary name first, and takes its place only when it is
# complete, so a failure here never damages a good copy
save_table <- function(lines, path) {
  dir <- dirname(path)
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  tmp <- tempfile("readoecd_part_", tmpdir = dir)
  on.exit(unlink(tmp))
  ok <- tryCatch(suppressWarnings({
    writeLines(lines, tmp, useBytes = TRUE)
    file.rename(tmp, path)
  }), error = function(e) FALSE)
  if (!ok) {
    cli::cli_warn("Cannot save files in {.path {dir}}, so this table will be downloaded again next time.",
                  call = NULL)
  }
}

#' Delete saved files
#'
#' The tables that this package downloads are saved in
#' `tools::R_user_dir("readoecd", "cache")` and used for 7 days. This deletes them, so
#' the next call downloads the table again.
#'
#' To save files elsewhere, use `options(readoecd.cache_dir = "path")`. In that folder
#' only files that this package saved are deleted. To change how long they are used
#' for, set `options(readoecd.cache_ttl = )` to a number of hours.
#'
#' @return The number of files deleted, invisibly.
#'
#' @examples
#' op <- options(readoecd.cache_dir = file.path(tempdir(), "readoecd"))
#' clear_oecd_cache()
#' options(op)
#' @export
clear_oecd_cache <- function() {
  deleted <- sum(file.remove(saved_files(cache_dir())))
  cli::cli_inform("Deleted {deleted} saved file{?s}.")
  invisible(deleted)
}

# The default folder is the package's own. A folder that the user chose may hold their
# work too, so there only names that this package gives to files count. Files from
# earlier versions had names that a user might also choose, such as gdp_all_2000.csv,
# so their first line is checked as well.
saved_files <- function(dir) {
  files <- list.files(dir, full.names = TRUE)
  files <- files[!dir.exists(files)]
  own <- tools::R_user_dir("readoecd", "cache")
  if (normalizePath(dir, mustWork = FALSE) == normalizePath(own, mustWork = FALSE)) return(files)
  new <- grepl("^readoecd_(part_[0-9a-f]+|[a-z0-9_]+[.]csv)$", basename(files))
  old <- grepl(paste0("^(cpi|deficit|edu|gdp|health|inequality|productivity|tax|trade|une)_",
                      "(.+_[0-9]{4}|[0-9a-f]{32})[.]csv$"), basename(files))
  old[old] <- vapply(files[old], function(f) {
    first <- tryCatch(readLines(f, n = 1L, warn = FALSE), error = function(e) "")
    length(first) == 1L && grepl('^"?(STRUCTURE|DATAFLOW)"?,', first)
  }, NA)
  files[new | old]
}
