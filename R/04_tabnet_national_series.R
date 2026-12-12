# National monthly series of teams by type from TabNet (official tabulation),
# 04/2007 to the last competence.
# Used to (i) find the first competence of each code, (ii) test code 46 before
# 07/2013 and (iii) describe code 47. TabNet drops codes missing from its
# conversion table (e.g. 77), so it cannot validate them.

source("R/00_setup.R")
source("R/02_tabnet_client.R")

files <- tabnet_form_options("Arquivos")$value
type_opts <- tabnet_form_options("STipo_da_Equipe") |>
  mutate(code = str_extract(label, "^\\d{2}"))
type_vals <- type_opts |> filter(code %in% team_codes) |> pull(value)

by_year <- split(files, str_sub(files, 5, 6))
query_years <- function(linha, types = type_vals, coluna = "Tipo_da_Equipe", years = names(by_year)) {
  imap(by_year[years], \(f, yy) {
    res <- tryCatch(tabnet_query(linha, coluna, f, list(STipo_da_Equipe = types)),
                    error = \(e) {
                      message("Year ", yy, " failed as a block (", conditionMessage(e), "); querying month by month")
                      map(f, \(ff) tryCatch(tabnet_query(linha, coluna, ff, list(STipo_da_Equipe = types)),
                                             error = \(e2) { message("  ", ff, ": ", conditionMessage(e2)); NULL })) |>
                        compact() |> keep(\(d) nrow(d) > 0) |> map(\(d) rename(d, row = 1)) |>
                        bind_rows()
                    })
    if (nrow(res) == 0) return(NULL)
    res |>
      rename(row = 1) |>
      filter(row != "Total") |>
      select(-any_of("Total")) |>
      pivot_longer(-row, names_to = "col", values_to = "n") |>
      mutate(n = as.integer(n), year = str_c("20", yy))
  }) |> list_rbind()
}

nat <- query_years("Ano/mês_compet.") |>
  rename(type_label = col) |>
  mutate(type = str_extract(type_label, "^\\d{2}"), n = replace_na(n, 0L))
write_csv(nat, file.path(paths$raw_tabnet, "national_series_by_type.csv"))

# Code 47 by UF is taken from the raw files (script 06): TabNet raised
# EConvertError on UF x type snapshots after a burst of queries (12/12/2026).

months_pt <- c(Jan = 1, Fev = 2, Mar = 3, Abr = 4, Mai = 5, Jun = 6, Jul = 7, Ago = 8,
               Set = 9, Out = 10, Nov = 11, Dez = 12)
first_seen <- nat |> filter(n > 0) |>
  mutate(ym = sprintf("%s-%02d", str_sub(row, 1, 4), months_pt[str_sub(row, 6, 8)])) |>
  group_by(type_label) |>
  summarise(first = min(ym), last = max(ym), months_present = n())
print(first_seen, width = Inf)
