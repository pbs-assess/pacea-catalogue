# Build the pacea catalogue from the R console or Rscript.
#
# From the R console:
#   source("processing-scripts/build-climate-indices.R")
#
# Clean rebuild:
#   source("processing-scripts/build-climate-indices.R",
#          local = new.env())
#
# Command line:
#   Rscript processing-scripts/build-climate-indices.R --clean

build_pacea_catalogue <- function(clean = FALSE, serve = FALSE) {
  script_file <- NULL

  for (frame in rev(sys.frames())) {
    candidate <- tryCatch(frame$ofile, error = function(e) NULL)
    if (!is.null(candidate)) {
      script_file <- candidate
      break
    }
  }

  if (is.null(script_file)) {
    script_file <- grep("^--file=", commandArgs(FALSE), value = TRUE)
    if (length(script_file) > 0) {
      script_file <- sub("^--file=", "", script_file[1])
    } else {
      script_file <- file.path(getwd(), "processing-scripts",
                               "build-climate-indices.R")
    }
  }

  script_file <- normalizePath(script_file, mustWork = TRUE)
  repo_root <- normalizePath(file.path(dirname(script_file), ".."),
                             mustWork = TRUE)

  old_wd <- setwd(repo_root)
  on.exit(setwd(old_wd), add = TRUE)

  required <- c("pacea", "bookdown", "dplyr", "knitr")
  missing <- required[
    !vapply(required, requireNamespace, logical(1), quietly = TRUE)
  ]

  if (length(missing) > 0) {
    stop(
      "Missing R package(s): ", paste(missing, collapse = ", "),
      call. = FALSE
    )
  }

  if (clean && dir.exists("docs")) {
    unlink("docs", recursive = TRUE, force = TRUE)
  }

  bookdown::render_book(
    input = ".",
    output_format = "bookdown::bs4_book",
    quiet = FALSE
  )

  message("Bookdown created in: ", normalizePath("docs", mustWork = TRUE))

  if (serve) {
    bookdown::serve_book(".")
  }

  invisible(normalizePath("docs", mustWork = TRUE))
}

# Allow command-line arguments when run with Rscript.
cli_args <- commandArgs(trailingOnly = TRUE)
cli_clean <- "--clean" %in% cli_args
cli_serve <- "--serve" %in% cli_args

# Running from Rscript or sourcing the script starts a build. Calling
# build_pacea_catalogue() directly is also supported.
build_pacea_catalogue(clean = cli_clean, serve = cli_serve)
