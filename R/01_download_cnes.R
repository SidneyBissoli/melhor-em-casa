# Download CNES "EP" (teams) dissemination files and documentation from the
# DATASUS FTP. Usage (from project root):
#   Rscript R/01_download_cnes.R phase_a   # layout docs + pilot files
#   Rscript R/01_download_cnes.R phase_b   # all UFs, 08/2011 to last competence
# Files already present with the remote size are skipped (idempotent).

source("R/00_setup.R")
suppressPackageStartupMessages(library(curl))

phase <- commandArgs(trailingOnly = TRUE)[1]
stopifnot(phase %in% c("phase_a", "phase_b"))

# ---- Remote listing (kept as provenance: sizes and FTP modification dates) ----
read_listing <- function(dir_url) {
  txt <- rawToChar(curl_fetch_memory(str_c(dir_url, "/"))$content)
  tibble(line = str_split_1(txt, "\r?\n")) |>
    filter(line != "") |>
    mutate(
      parts = str_split(str_squish(line), " "),
      ftp_date = map_chr(parts, 1),
      ftp_time = map_chr(parts, 2),
      size = suppressWarnings(as.numeric(map_chr(parts, 3))),
      file = map_chr(parts, 4)
    ) |>
    select(file, size, ftp_date, ftp_time)
}

listing_ep <- read_listing(str_c(ftp_cnes, "/Dados/EP"))
write_csv(listing_ep, file.path(paths$raw_ep, str_c("_listing_", Sys.Date(), ".csv")))

# ---- Parallel download with explicit connection limit ----
download_files <- function(urls, dests, sizes, connections = 8) {
  keep <- !(file.exists(dests) & file.size(dests) == sizes)
  if (!any(keep)) return(tibble(url = urls, status = "already_present"))
  t0 <- Sys.time()
  # Explicit parallelism: one R worker per FTP connection, up to 3 attempts per file.
  future::plan(future::multisession, workers = min(connections, sum(keep)))
  res <- furrr::future_map2_dfr(urls[keep], dests[keep], \(u, d) {
    err <- NA_character_
    for (attempt in 1:3) {
      ok <- tryCatch({ curl::curl_download(u, d, quiet = TRUE); TRUE },
                     error = \(e) { err <<- conditionMessage(e); FALSE })
      if (ok) break
      Sys.sleep(5 * attempt)
    }
    tibble::tibble(success = ok, attempts = attempt, error = if (ok) NA_character_ else err)
  }, .options = furrr::furrr_options(seed = NULL))
  future::plan(future::sequential)
  elapsed <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  message(sprintf("Downloaded %d files, %.1f MB in %.0f s", sum(res$success),
                  sum(file.size(dests[keep]), na.rm = TRUE) / 1e6, elapsed))
  bind_cols(tibble(url = urls[keep], dest = dests[keep]), res,
            tibble(size_ok = file.size(dests[keep]) == sizes[keep], elapsed_total_s = elapsed))
}

if (phase == "phase_a") {
  doc <- tibble(
    file = c("IT_CNES_1706.pdf", "TAB_CNES.zip"),
    url = str_c(ftp_cnes, c("/Doc/", "/Auxiliar/"), file),
    size = c(743162, 128203430)
  )
  ep <- listing_ep |>
    filter(file %in% c(str_c("EPTO", c("1112", "1312", "2610"), ".dbc"), "EPRJ1112.dbc")) |>
    mutate(url = str_c(ftp_cnes, "/Dados/EP/", file))
  log <- bind_rows(
    download_files(doc$url, file.path(paths$raw_doc, doc$file), doc$size),
    download_files(ep$url, file.path(paths$raw_ep, ep$file), ep$size)
  )
} else {
  comps <- competences("1108", max(str_sub(listing_ep$file, 5, 8)))
  wanted <- expand_grid(uf = ufs, comp = comps) |>
    mutate(file = str_c("EP", uf, comp, ".dbc"))
  missing_remote <- anti_join(wanted, listing_ep, by = "file")
  write_csv(missing_remote, file.path(paths$logs, "ep_missing_remote.csv"))
  ep <- inner_join(wanted, listing_ep, by = "file") |>
    mutate(url = str_c(ftp_cnes, "/Dados/EP/", file))
  log <- download_files(ep$url, file.path(paths$raw_ep, ep$file), ep$size)
}

write_csv(log, file.path(paths$logs, str_c("download_", phase, "_", Sys.Date(), ".csv")))
if ("success" %in% names(log) && any(!log$success)) {
  warning("Failed downloads: ", sum(!log$success), " (see logs/)")
}
