# Validation against the 2019 study (RSP), Cavalcante 2021 and Albuquerque 2025.
# Sources read on 12/12/2026 (data-raw/validation/):
# - RSP 2019 (PMC6863111): "23 dos 5.570 municipios" in 2011, 90 in 2012, 184 in 2013;
#   treatment from CNES, team types and reference month not stated.
# - Cavalcante 2021, Tabela 1 (p. 24): municipalities with 20.000-150.000 inhabitants
#   (Census 2010, 1.586), Ministry habilitation history (12/2011-06/2020), yearly counts
#   with at least one team; Tabela 2: 19 municipalities with an interruption 2011-2019.
# - Albuquerque 2025, Tabela 2 note: 6.389 treated municipality-years (CNES, absorbing
#   "ano que iniciou o programa"), panel of 5.571 municipalities, 2011-2024.
# Expected sign (declared before computing): CNES >= habilitation sources (Cavalcante);
# no sign expected for the two CNES-based sources. Tolerance: +-10% (approved).

source("R/00_setup.R")
suppressPackageStartupMessages(library(arrow))

panel <- read_parquet(file.path(paths$out, "panel_mun_month_type.parquet")) |>
  filter(type %in% c("22", "23", "46")) |>
  mutate(year = 2000L + as.integer(str_sub(comp, 1, 2)), month = as.integer(str_sub(comp, 3, 4)))
pop2010 <- read_csv(file.path(paths$out, "ibge_population.csv"), col_types = cols(mun6 = "c")) |>
  filter(source == "censo2010") |> select(mun6, pop2010 = pop)

# Yearly municipality indicator under one definition: types, count column, reference
# (December stock or any month of the year).
yearly <- function(types, col, ref) {
  q <- panel |> filter(type %in% types, .data[[col]] > 0)
  if (ref == "december") q <- q |> filter(month == 12L)
  q |> distinct(year, mun6)
}
defs <- expand_grid(types = list(c("22", "46"), c("22", "23", "46")),
                    col = c("n_active", "n_records"), ref = c("december", "any_month")) |>
  mutate(label = str_c(map_chr(types, \(t) str_c(t, collapse = "/")), " ", col, " ", ref),
         data = pmap(list(types, col, ref), yearly))

# ---- 1. RSP 2019 ----
rsp_pub <- tibble(year = 2011:2013, published = c(23L, 90L, 184L))
rsp <- defs |> mutate(res = map(data, \(d) d |> filter(year <= 2013) |> count(year, name = "cnes"))) |>
  select(label, res) |> unnest(res) |> left_join(rsp_pub, by = "year") |>
  mutate(diff = cnes - published)
write_csv(rsp, file.path(paths$out, "validation_study2019_definitions.csv"))
rsp |> select(label, year, cnes) |> pivot_wider(names_from = year, values_from = cnes) |> print()

# ---- 2. Cavalcante 2021 ----
cav_univ <- pop2010 |> filter(pop2010 >= 20000, pop2010 <= 150000)
cat("Cavalcante universe (20.000-150.000, Census 2010):", nrow(cav_univ), "(published 1.586)\n")
cav_pub <- tibble(year = 2011:2019,
                  any_team = c(1L, 24L, 74L, 184L, 217L, 222L, 251L, 273L, 298L),
                  emad1 = c(1L, 24L, 65L, 122L, 139L, 141L, 161L, 171L, 179L),
                  emad2 = c(0L, 0L, 8L, 60L, 76L, 75L, 83L, 96L, 109L),
                  emap = c(0L, 19L, 61L, 147L, 176L, 176L, 205L, 220L, 233L))
cav_count <- function(types, col, ref) {
  yearly(types, col, ref) |> semi_join(cav_univ, by = "mun6") |> filter(year <= 2019) |> count(year)
}
cav <- expand_grid(col = c("n_active", "n_records"), ref = c("december", "any_month")) |>
  mutate(res = map2(col, ref, \(c, r) {
    list(any_team = cav_count(c("22", "23", "46"), c, r), emad1 = cav_count("22", c, r),
         emad2 = cav_count("46", c, r), emap = cav_count("23", c, r)) |>
      imap(\(d, nm) rename(d, cnes = n) |> mutate(series = nm)) |> list_rbind()
  })) |> unnest(res) |>
  left_join(cav_pub |> pivot_longer(-year, names_to = "series", values_to = "published"),
            by = c("year", "series")) |>
  mutate(diff = cnes - published, pct = 100 * diff / published, within_10pct = abs(pct) <= 10)
write_csv(cav, file.path(paths$out, "validation_cavalcante2021_table1.csv"))
cav |> filter(series == "any_team") |> select(col, ref, year, cnes, published) |>
  pivot_wider(names_from = year, values_from = cnes) |> print(width = Inf)

# Interruptions, Cavalcante's way: yearly 0/1 series 2011-2019 (December stock, any team),
# a municipality "interrupts" if a 1 is followed by a 0 in a later year.
interrupt_count <- function(col, ref) {
  ind <- yearly(c("22", "23", "46"), col, ref) |> semi_join(cav_univ, by = "mun6") |>
    filter(year <= 2019) |> mutate(on = 1L) |>
    complete(mun6, year = 2011:2019, fill = list(on = 0L)) |> arrange(mun6, year)
  ind |> group_by(mun6) |>
    summarise(interrupted = any(on == 0L & cummax(on) == 1L & lag(cummax(on), default = 0L) == 1L),
              ever = any(on == 1L), .groups = "drop") |>
    summarise(ever = sum(ever), interrupted = sum(interrupted)) |> mutate(col = col, ref = ref)
}
cav_int <- expand_grid(col = c("n_active", "n_records"), ref = c("december", "any_month")) |>
  pmap(\(col, ref) interrupt_count(col, ref)) |> list_rbind() |>
  mutate(published_ever = 298L, published_interrupted = 19L)
write_csv(cav_int, file.path(paths$out, "validation_cavalcante2021_interruptions.csv"))
print(cav_int)

# ---- 3. Albuquerque 2025 ----
# Absorbing treatment from the first year with a team; treated municipality-years 2011-2024.
alb <- defs |> mutate(treated_years = map_int(data, \(d) {
  first <- d |> filter(year <= 2024) |> group_by(mun6) |> summarise(g = min(year))
  sum(2024L - first$g + 1L)
}), published = 6389L, diff = treated_years - published, pct = 100 * diff / published,
within_10pct = abs(pct) <= 10) |> select(label, treated_years, published, diff, pct, within_10pct)
write_csv(alb, file.path(paths$out, "validation_albuquerque2025.csv"))
print(alb)
