# Never read from or write to the user's own cache.
options(readoecd.cache_dir = file.path(tempdir(), "readoecd-tests"))
