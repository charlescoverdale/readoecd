# Build README.md by running the code in README.Rmd with the installed package.
# Rscript data-raw/readme.R
#
# The example outputs are the OECD's figures on the day this runs.
knitr::knit("README.Rmd", "README.md", quiet = TRUE)
lines <- readLines("README.md")
end <- which(lines == "---")[2L]
lines <- lines[-seq_len(end + 1L)]
writeLines(lines, "README.md")
