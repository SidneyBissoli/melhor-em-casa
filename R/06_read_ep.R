# Read every EP file (all UFs, 08/2011 to the last competence) in parallel and
# write one Parquet file per UF x competence with the team-level columns needed
# downstream (all team types, so that code presence, duplicates and the
# late-insertion test can be checked on the whole register, not only on the
# program codes). Also writes per-file metadata (columns, row counts) to detect
# layout changes.
# Field names confirmed in the files themselves (IDEQUIPE, ID_AREA; the layout
# IT_CNES_1706 section 2.7 calls them ID_EQUIPE and AREA_EQP).

source("R/00_setup.R")
suppressPackageStartupMessages(library(arrow))

derived <- file.path(root, "data-raw", "derived", "ep")
dir.create(derived, recursive = TRUE, showWarnings = FALSE)

keep_cols <- c("CNES", "CODUFMUN", "IDEQUIPE", "TIPO_EQP", "ID_AREA", "NOME_EQP",
               "DT_ATIVA", "DT_DESAT", "TP_DESAT", "MOTDESAT", "COMPETEN",
               "TP_UNID", "ESFERA_A", "NATUREZA", "NAT_JUR", "TP_PREST", "TPGESTAO")

files <- tibble(path = list.files(paths$raw_ep, "^EP[A-Z]{2}\\d{4}\\.dbc$", full.names = TRUE)) |>
  mutate(file = basename(path), uf = str_sub(file, 3, 4), comp = str_sub(file, 5, 8)) |>
  filter(comp >= "1108")
cat("Files to read:", nrow(files), "\n")

read_one <- function(path, file, uf, comp) {
  d <- microdatasus::read_dbc(path, as_character = TRUE)
  cols <- names(d)
  out <- d |>
    select(any_of(keep_cols)) |>
    mutate(across(everything(), as.character), uf = uf, comp = comp)
  for (m in setdiff(keep_cols, cols)) out[[m]] <- NA_character_
  arrow::write_parquet(out, file.path(derived, str_c(str_sub(file, 1, 8), ".parquet")))
  tibble::tibble(file = file, uf = uf, comp = comp, n_rows = nrow(d), n_cols = length(cols),
                 cols = paste(cols, collapse = "|"),
                 missing_keep = paste(setdiff(keep_cols, cols), collapse = "|"))
}

# Explicit parallelism: one R worker per core minus two.
t0 <- Sys.time()
future::plan(future::multisession, workers = max(1, parallel::detectCores() - 2))
meta <- furrr::future_pmap(select(files, path, file, uf, comp), read_one,
                           .options = furrr::furrr_options(seed = NULL)) |> list_rbind()
future::plan(future::sequential)
cat(sprintf("Read %d files in %.0f s\n", nrow(meta),
            as.numeric(difftime(Sys.time(), t0, units = "secs"))))

write_csv(meta, file.path(paths$logs, "ep_file_meta.csv"))

# Layout changes: distinct column sets and the competences where each appears.
layouts <- meta |>
  group_by(cols) |>
  summarise(n_files = n(), first = min(comp), last = max(comp), n_cols = first(n_cols),
            .groups = "drop") |>
  arrange(first) |>
  mutate(layout_id = row_number())
write_csv(layouts, file.path(paths$logs, "ep_layouts.csv"))
print(select(layouts, layout_id, n_cols, n_files, first, last))
