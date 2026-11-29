# Build the pacea Quarto book from the R console or Rscript.
#
# From the R console:
#   source("processing-scripts/build-climate-indices.R")
#
# Clean build:
#   source("processing-scripts/build-climate-indices.R")
#   build_pacea_catalogue(clean = TRUE)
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

  find_quarto <- function() {
    on_path <- Sys.which("quarto")
    if (nzchar(on_path)) {
      return(unname(on_path))
    }

    candidates <- c(
      Sys.getenv("QUARTO_PATH"),
      file.path(Sys.getenv("ProgramFiles"), "Quarto", "bin", "quarto.exe"),
      file.path(Sys.getenv("LOCALAPPDATA"), "Programs", "Quarto", "bin", "quarto.exe"),
      file.path(Sys.getenv("ProgramFiles"), "RStudio", "resources", "app", "bin", "quarto", "bin", "quarto.exe")
    )

    candidates <- unique(candidates[nzchar(candidates)])
    existing <- candidates[file.exists(candidates)]
    if (length(existing) > 0) {
      return(normalizePath(existing[1], mustWork = TRUE))
    }

    stop("Quarto CLI was not found. Install Quarto or set QUARTO_PATH.",
         call. = FALSE)
  }

  quarto <- find_quarto()

  old_wd <- setwd(repo_root)
  on.exit(setwd(old_wd), add = TRUE)

  r_home <- "C:/Program Files/R/R-4.3.3"
  r_bin <- file.path(r_home, "bin", "x64")
  rscript <- file.path(r_home, "bin", "Rscript.exe")

  if (dir.exists(r_home)) {
    old_r_home <- Sys.getenv("R_HOME", unset = NA_character_)
    old_quarto_r <- Sys.getenv("QUARTO_R", unset = NA_character_)
    old_path <- Sys.getenv("PATH", unset = NA_character_)

    Sys.setenv(
      R_HOME = r_home,
      QUARTO_R = rscript,
      PATH = paste(r_bin, old_path, sep = ";")
    )

    on.exit({
      if (is.na(old_r_home)) Sys.unsetenv("R_HOME") else Sys.setenv(R_HOME = old_r_home)
      if (is.na(old_quarto_r)) Sys.unsetenv("QUARTO_R") else Sys.setenv(QUARTO_R = old_quarto_r)
      if (is.na(old_path)) Sys.unsetenv("PATH") else Sys.setenv(PATH = old_path)
    }, add = TRUE)
  }

  if (clean && dir.exists("docs")) {
    unlink("docs", recursive = TRUE, force = TRUE)
  }

  status <- system2(quarto, c("render"), stdout = "", stderr = "")
  if (!identical(status, 0L)) {
    stop("Quarto rendering failed.", call. = FALSE)
  }

  message("Quarto book created in: ", normalizePath("docs", mustWork = TRUE))

  if (serve) {
    status <- system2(quarto, c("preview", "--no-browser"), wait = TRUE)
    if (!identical(status, 0L)) {
      stop("Quarto preview failed.", call. = FALSE)
    }
  }

  invisible(normalizePath("docs", mustWork = TRUE))
}

# When sourced in R, definitions are loaded and the build starts automatically.
# This preserves convenient source() usage while keeping a function for options.
cli_args <- commandArgs(trailingOnly = TRUE)
cli_clean <- "--clean" %in% cli_args
cli_serve <- "--serve" %in% cli_args

build_pacea_catalogue(clean = cli_clean, serve = cli_serve)
