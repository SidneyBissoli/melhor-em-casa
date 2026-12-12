# Shared paths and helpers for step 2 (CNES adoption series).
# Every numbered script sources this file. Run scripts from the project root.

suppressPackageStartupMessages({
  library(tidyverse)
})

root <- normalizePath(".", winslash = "/")
stopifnot(file.exists(file.path(root, "R", "00_setup.R")))

paths <- list(
  raw_ep   = file.path(root, "data-raw", "cnes", "ep"),
  raw_doc  = file.path(root, "data-raw", "cnes", "doc"),
  raw_ibge = file.path(root, "data-raw", "ibge"),
  raw_tabnet = file.path(root, "data-raw", "tabnet"),
  out      = file.path(root, "data"),
  logs     = file.path(root, "logs")
)
walk(paths, dir.create, recursive = TRUE, showWarnings = FALSE)

ftp_cnes <- "ftp://ftp.datasus.gov.br/dissemin/publicos/CNES/200508_"

# Program team codes (TabNet label table and Portarias SAS 672/2011, 761/2013,
# GM/MS 3.005/2024); 47 is kept for investigation, not as a program team.
team_codes <- c("22", "23", "46", "47", "77")

ufs <- c("AC", "AL", "AM", "AP", "BA", "CE", "DF", "ES", "GO", "MA", "MG", "MS",
         "MT", "PA", "PB", "PE", "PI", "PR", "RJ", "RN", "RO", "RR", "RS", "SC",
         "SE", "SP", "TO")

# Competences as "AAMM" strings, inclusive range.
competences <- function(from = "1108", to = "2610") {
  d <- seq(as.Date(str_c("20", from, "01"), "%Y%m%d"), as.Date(str_c("20", to, "01"), "%Y%m%d"), by = "month")
  format(d, "%y%m")
}

# Brazilian number format for human-facing tables.
fmt_br <- function(x, digits = 0) {
  formatC(x, format = "f", digits = digits, big.mark = ".", decimal.mark = ",")
}
