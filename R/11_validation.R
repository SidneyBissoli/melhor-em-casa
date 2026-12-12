# Validation of the CNES series against external counts. Signs are always
# CNES minus the external source. Tolerance (approved): +-5% for the 2026
# spreadsheet and Souza et al. 2026, on ACTIVE teams only; all-records counts
# are reported without judgement. Expected sign declared before computing:
# positive (CNES registers teams without federal habilitation).
# The 2019 study and Cavalcante 2021 are compared descriptively.

source("R/00_setup.R")
suppressPackageStartupMessages(library(arrow))

panel <- read_parquet(file.path(paths$out, "panel_mun_month_type.parquet"))
adoption <- read_csv(file.path(paths$out, "mun_adoption_dates.csv"), col_types = cols(mun6 = "c"))
events <- read_csv(file.path(paths$out, "mun_exit_events_2246.csv"), col_types = cols(mun6 = "c"))
ibge <- read_csv(file.path(paths$out, "ibge_municipalities.csv"), col_types = cols(.default = "c"))
ym_comp <- function(x) (2000L + as.integer(str_sub(x, 1, 2))) * 12L + as.integer(str_sub(x, 3, 4)) - 1L
# "MM/AAAA" labels written by script 08 back to month index.
ym_label_parse <- function(x) as.integer(str_sub(x, 4, 7)) * 12L + as.integer(str_sub(x, 1, 2)) - 1L
norm_name <- function(x) x |> stringi::stri_trans_general("Latin-ASCII") |> str_to_upper() |>
  str_replace_all("[-'`´]", " ") |> str_squish()

# ---- 1. Ministry spreadsheet 2026 x CNES 10/2026 ----
sheet <- readxl::read_excel(file.path(root, "references", "Equipes habilitadas do PMeC 2026.xlsx")) |>
  transmute(uf = UF, name = Município, type = str_sub(`Tipo Equipe`, 1, 2)) |>
  mutate(key = str_c(uf, "|", norm_name(name)))
ibge_key <- ibge |> mutate(key = str_c(uf, "|", norm_name(mun_name)))
sheet <- sheet |> left_join(select(ibge_key, key, mun6), by = "key")
unmatched <- sheet |> filter(is.na(mun6)) |> distinct(uf, name)
cat("Spreadsheet municipality names not matched to IBGE:", nrow(unmatched), "\n"); print(unmatched)

ref_comp <- "2610"
cnes_ref <- panel |> filter(comp == ref_comp, type %in% c("22", "23", "46", "77"))
by_type <- sheet |> count(type, name = "sheet") |>
  full_join(cnes_ref |> group_by(type) |> summarise(cnes_active = sum(n_active), cnes_records = sum(n_records)),
            by = "type") |>
  mutate(across(where(is.numeric), \(x) replace_na(x, 0L)),
         diff_active = cnes_active - sheet, pct_active = 100 * diff_active / sheet,
         within_5pct = abs(pct_active) <= 5,
         diff_records = cnes_records - sheet, pct_records = 100 * diff_records / sheet)
write_csv(by_type, file.path(paths$out, "validation_sheet2026_by_type.csv"))
print(by_type, width = Inf)

uf_of <- \(m) ibge$uf[match(m, ibge$mun6)]
by_uf <- sheet |> count(uf, type, name = "sheet") |>
  full_join(cnes_ref |> mutate(uf = uf_of(mun6)) |> group_by(uf, type) |>
              summarise(cnes_active = sum(n_active), cnes_records = sum(n_records), .groups = "drop"),
            by = c("uf", "type")) |>
  mutate(across(where(is.numeric), \(x) replace_na(x, 0L)), diff_active = cnes_active - sheet)
write_csv(by_uf, file.path(paths$out, "validation_sheet2026_by_uf.csv"))

by_mun <- sheet |> filter(!is.na(mun6)) |> count(mun6, type, name = "sheet") |>
  full_join(cnes_ref |> filter(n_records > 0) |> select(mun6, type, cnes_active = n_active, cnes_records = n_records),
            by = c("mun6", "type")) |>
  mutate(across(where(is.numeric), \(x) replace_na(x, 0L)), diff_active = cnes_active - sheet,
         uf = uf_of(mun6), mun_name = ibge$mun_name[match(mun6, ibge$mun6)])
write_csv(by_mun, file.path(paths$out, "validation_sheet2026_by_mun.csv"))

mun_match <- by_mun |>
  group_by(type) |>
  summarise(sheet_mun = sum(sheet > 0),
            sheet_mun_with_cnes_active = sum(sheet > 0 & cnes_active > 0),
            pct_sheet_in_cnes = 100 * sheet_mun_with_cnes_active / sheet_mun,
            cnes_active_mun = sum(cnes_active > 0),
            cnes_active_mun_not_in_sheet = sum(cnes_active > 0 & sheet == 0),
            .groups = "drop")
write_csv(mun_match, file.path(paths$out, "validation_sheet2026_mun_match.csv"))
print(mun_match)
write_csv(by_mun |> filter(cnes_active > 0, sheet == 0) |> arrange(uf, mun_name, type),
          file.path(paths$out, "validation_cnes_active_not_in_sheet.csv"))

# ---- 2. Souza et al. 2026 (habilitated teams, 2025): 1.346 EMAD, 794 EMAP, 985 municipalities ----
souza_comp <- "2512"
s <- panel |> filter(comp == souza_comp, type %in% c("22", "23", "46", "77"))
souza <- tibble(
  item = c("EMAD (22 + 46)", "EMAP (23)", "municípios com EMAD ou EMAP"),
  souza = c(1346L, 794L, 985L),
  cnes_active = c(sum(s$n_active[s$type %in% c("22", "46")]), sum(s$n_active[s$type == "23"]),
                  n_distinct(s$mun6[s$n_active > 0 & s$type %in% c("22", "23", "46")])),
  cnes_records = c(sum(s$n_records[s$type %in% c("22", "46")]), sum(s$n_records[s$type == "23"]),
                   n_distinct(s$mun6[s$n_records > 0 & s$type %in% c("22", "23", "46")]))
) |>
  mutate(diff_active = cnes_active - souza, pct_active = 100 * diff_active / souza,
         within_5pct = abs(pct_active) <= 5, diff_records = cnes_records - souza)
write_csv(souza, file.path(paths$out, "validation_souza2026.csv"))
print(souza, width = Inf)

# ---- 3. 2019 study: municipalities with the program in 2011, 2012, 2013 ----
mun_year <- panel |>
  filter(comp >= "1108", comp <= "1312") |>
  mutate(year = 2000L + as.integer(str_sub(comp, 1, 2)), dec = str_sub(comp, 3, 4) == "12") |>
  group_by(year, mun6) |>
  summarise(dec_2246 = any(dec & type %in% c("22", "46") & n_active > 0),
            dec_any = any(dec & type %in% c("22", "23", "46") & n_active > 0),
            yr_2246 = any(type %in% c("22", "46") & n_active > 0),
            yr_any = any(type %in% c("22", "23", "46") & n_active > 0),
            dec_2246_rec = any(dec & type %in% c("22", "46") & n_records > 0),
            yr_2246_rec = any(type %in% c("22", "46") & n_records > 0), .groups = "drop") |>
  group_by(year) |>
  summarise(across(-mun6, sum))
write_csv(mun_year, file.path(paths$out, "validation_study2019_municipalities.csv"))
print(mun_year)

# ---- 4. Cavalcante 2021: 298 implanted, 19 interrupted, 2011-2019 ----
end2019 <- ym_comp("1912")
cav <- tibble(gap = c(1L, 3L, 6L, 12L)) |>
  mutate(
    implanted_2246 = sum(ym_label_parse(adoption$first_2246) <= end2019, na.rm = TRUE),
    interrupted_any_exit = map_int(gap, \(g) events |> filter(gap == g, exit_m <= end2019) |> distinct(mun6) |> nrow()),
    interrupted_not_back_by_2019 = map_int(gap, \(g) events |>
      filter(gap == g, exit_m <= end2019, is.na(reentry_m) | reentry_m > end2019) |> distinct(mun6) |> nrow())
  )
write_csv(cav, file.path(paths$out, "validation_cavalcante2021.csv"))
print(cav)
