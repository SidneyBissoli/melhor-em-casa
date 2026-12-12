# Code 47 ("ECD - EQUIPE DE CUIDADOS DOMICILIARES" in TAB_CNES tipoeqpC.cnv /
# EQUIPE.dbf) by UF and municipality, with the establishment hosting it, and
# the presence of codes 77-81 (absent from the TAB_CNES label tables).
# Establishment type labels from TAB_CNES CNV/TP_ESTAB.CNV.

source("R/00_setup.R")
suppressPackageStartupMessages(library(arrow))

ym_comp <- function(x) (2000L + as.integer(str_sub(x, 1, 2))) * 12L + as.integer(str_sub(x, 3, 4)) - 1L
ibge <- read_csv(file.path(paths$out, "ibge_municipalities.csv"), col_types = cols(.default = "c"))
pop <- read_csv(file.path(paths$out, "ibge_population.csv"), col_types = cols(mun6 = "c", .default = "?"))

# Establishment type labels (fixed-width CNV: label then code at the end of the line).
tp <- read_lines(file.path(paths$raw_doc, "tab_cnes", "CNV", "TP_ESTAB.CNV"), locale = locale(encoding = "latin1"))[-1] |>
  str_squish() |>
  str_match("^\\d+ (.*) (\\d{2})$") |>
  (\(m) tibble(TP_UNID = m[, 3], tp_unid_label = m[, 2]))()

rec <- read_parquet(file.path(paths$out, "ep_program_records.parquet"))
panel <- read_parquet(file.path(paths$out, "panel_mun_month_type.parquet"))
last_comp <- max(rec$comp)

# ---- Code 47 ----
r47 <- rec |> filter(TIPO_EQP == "47")
by_uf_year <- r47 |>
  filter(str_sub(comp, 3, 4) == "12" | comp == last_comp) |>
  count(comp, uf, status) |>
  pivot_wider(names_from = status, values_from = n, values_fill = 0L)
write_csv(by_uf_year, file.path(paths$out, "type47_by_uf_december.csv"))

last47 <- r47 |>
  filter(comp == last_comp) |>
  left_join(tp, by = "TP_UNID") |>
  mutate(mun_name = ibge$mun_name[match(mun6, ibge$mun6)])
by_mun <- last47 |>
  group_by(uf, mun6, mun_name) |>
  summarise(n_records = n(), n_active = sum(status == "active"),
            establishment_types = str_c(sort(unique(tp_unid_label)), collapse = "; "),
            esfera = str_c(sort(unique(ESFERA_A)), collapse = ";"),
            nat_jur = str_c(sort(unique(NAT_JUR)), collapse = ";"),
            first_dt_ativa = min(DT_ATIVA), .groups = "drop")
# Does the municipality also have an active program EMAD (22/46) in the same month?
emad_last <- panel |> filter(comp == last_comp, type %in% c("22", "46")) |>
  group_by(mun6) |> summarise(emad_active = sum(n_active))
by_mun <- by_mun |>
  left_join(emad_last, by = "mun6") |>
  left_join(pop |> filter(year == 2010) |> select(mun6, pop2010 = pop), by = "mun6") |>
  arrange(desc(n_active), uf, mun_name)
write_csv(by_mun, file.path(paths$out, "type47_by_mun_last.csv"))
print(by_mun, n = Inf, width = Inf)
cat("\nCode 47 in", last_comp, "by establishment type:\n")
last47 |> count(TP_UNID, tp_unid_label, status) |> print(n = Inf)

# Monthly national count of code 47 by status, and UF where the 2022 rise happened.
r47 |> filter(comp >= "2206", comp <= "2301") |> count(comp, uf) |>
  pivot_wider(names_from = comp, values_from = n, values_fill = 0L) |> print(width = Inf)

# ---- Codes 77-81 ----
codes_hi <- rec |> filter(TIPO_EQP %in% c("77", "78", "79", "80", "81")) |>
  group_by(TIPO_EQP) |>
  summarise(first_comp = comp[which.min(ym_comp(comp))], last_comp = comp[which.max(ym_comp(comp))],
            records_last = sum(comp == last_comp), active_last = sum(comp == last_comp & status == "active"),
            mun_last = n_distinct(mun6[comp == last_comp]), .groups = "drop")
write_csv(codes_hi, file.path(paths$out, "codes_77_81_presence.csv"))
print(codes_hi)
# Most frequent team names per code in the last file (administrative names, used
# only as a hint of what the unlabelled codes are).
rec |> filter(TIPO_EQP %in% c("77", "78", "79", "80", "81"), comp == last_comp) |>
  mutate(name = str_squish(str_remove_all(str_to_upper(NOME_EQP), "[0-9]"))) |>
  count(TIPO_EQP, name, sort = TRUE) |> slice_head(n = 8, by = TIPO_EQP) |> print(n = Inf)

# ---- SAMU / UPA identification: establishment types present in the TP_ESTAB table ----
print(filter(tp, TP_UNID %in% c("42", "73", "76", "77", "20", "21")))
