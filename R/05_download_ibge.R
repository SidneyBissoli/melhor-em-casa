# Municipal population (IBGE) for the size classification of item 6, and the
# IBGE municipality list (names) to match the 2026 Ministry spreadsheet.
# Tables confirmed in SIDRA metadata (API v3 /agregados/{t}/metadados, 12/12/2026):
#   1378 - Censo Demografico 2010, variable 93 "Populacao residente" (classifications left
#          unspecified, so the API returns the "Total" category of each one);
#   6579 - Estimativas de Populacao, variable 9324 "Populacao residente estimada"
#          (no 2007, 2010, 2022, 2023 in the table; we need 2011, 2012, 2013, 2016, 2025, 2026).
# Raw JSON is kept in data-raw/ibge/; tidy CSVs go to data/.

source("R/00_setup.R")
suppressPackageStartupMessages(library(jsonlite))

api <- "https://servicodados.ibge.gov.br/api"

get_json <- function(url, dest) {
  if (!file.exists(dest)) curl::curl_download(url, dest, quiet = TRUE)
  fromJSON(dest, simplifyVector = FALSE)
}

# Flatten one /agregados response (one variable) to municipality x period.
flatten_agregado <- function(js) {
  series <- js[[1]]$resultados[[1]]$series
  map(series, \(s) tibble(
    mun7 = s$localidade$id,
    mun_name = s$localidade$nome,
    period = names(s$serie),
    pop = suppressWarnings(as.numeric(unlist(s$serie)))
  )) |> list_rbind()
}

# Explicit parallelism: the seven requests run concurrently (one worker each).
reqs <- tribble(
  ~table, ~var, ~period,
  "1378", "93", "2010",
  "6579", "9324", "2011",
  "6579", "9324", "2012",
  "6579", "9324", "2013",
  "6579", "9324", "2016",
  "6579", "9324", "2025",
  "6579", "9324", "2026"
) |>
  mutate(
    url = str_c(api, "/v3/agregados/", table, "/periodos/", period, "/variaveis/", var,
                "?localidades=N6[all]"),
    dest = file.path(paths$raw_ibge, str_c("sidra_", table, "_", period, ".json"))
  )

future::plan(future::multisession, workers = nrow(reqs))
pop <- furrr::future_pmap(reqs, \(table, var, period, url, dest) {
  flatten_agregado(get_json(url, dest)) |> mutate(table = table)
}) |> list_rbind()
future::plan(future::sequential)

pop <- pop |>
  mutate(mun6 = str_sub(mun7, 1, 6), year = as.integer(period),
         source = if_else(table == "1378", "censo2010", "estimativa")) |>
  select(mun7, mun6, mun_name, year, source, pop)

# Checks: one value per municipality and year; national totals for the log.
stopifnot(!anyDuplicated(select(pop, mun7, year)))
pop |> group_by(year, source) |>
  summarise(n_mun = n(), n_na = sum(is.na(pop)), total = sum(pop, na.rm = TRUE), .groups = "drop") |>
  mutate(total = fmt_br(total)) |> print()
write_csv(pop, file.path(paths$out, "ibge_population.csv"))

# ---- Municipality list (localidades API) ----
mun <- get_json(str_c(api, "/v1/localidades/municipios"),
                file.path(paths$raw_ibge, "localidades_municipios.json"))
mun_tbl <- map(mun, \(m) tibble(
  mun7 = as.character(m$id), mun6 = str_sub(as.character(m$id), 1, 6), mun_name = m$nome,
  uf = m$microrregiao$mesorregiao$UF$sigla %||% m$`regiao-imediata`$`regiao-intermediaria`$UF$sigla
)) |> list_rbind()
cat("Municipalities in IBGE list:", nrow(mun_tbl), "\n")
write_csv(mun_tbl, file.path(paths$out, "ibge_municipalities.csv"))
