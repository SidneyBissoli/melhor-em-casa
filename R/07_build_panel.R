# Build the municipality x month x team-type panel and the register-quality
# checks. Input: data-raw/derived/ep/*.parquet (script 06).
# Status rule (checked here, condition 5): a record is an ACTIVE team when
# DT_DESAT == "900001" (value observed in the files; TP_DESAT.CNV and
# MOTDESAT.CNV in TAB_CNES label TP_DESAT "0" and MOTDESAT "00" as "EQUIPE AINDA
# ATIVA"). TP_DESAT "1" = temporary deactivation, "2" = definitive.

source("R/00_setup.R")
suppressPackageStartupMessages(library(arrow))

derived <- file.path(root, "data-raw", "derived", "ep")
ds <- open_dataset(derived)

# Month index helpers: "AAMM" (file competence) and "AAAAMM" (dates in the file).
ym_comp <- function(x) (2000L + as.integer(str_sub(x, 1, 2))) * 12L + as.integer(str_sub(x, 3, 4)) - 1L
ym_date <- function(x) as.integer(str_sub(x, 1, 4)) * 12L + as.integer(str_sub(x, 5, 6)) - 1L
ym_label <- function(m) sprintf("%02d/%d", m %% 12L + 1L, m %/% 12L)

panel_types <- c("22", "23", "46", "47", "77")
look_types <- c(panel_types, "78", "79", "80", "81")

# ---- 1. Code presence over the whole register (all team types) ----
type_counts <- ds |> count(comp, TIPO_EQP) |> collect() |> arrange(comp, TIPO_EQP)
write_csv(type_counts, file.path(paths$logs, "ep_type_counts_national.csv"))

all_comps <- sort(unique(type_counts$comp))
code_presence <- type_counts |>
  filter(TIPO_EQP %in% look_types) |>
  group_by(TIPO_EQP) |>
  summarise(first = min(comp), last = max(comp), n_comps = n_distinct(comp), .groups = "drop") |>
  mutate(comps_missing_after_first = map2_int(first, n_comps, \(f, n) sum(all_comps >= f) - n))
write_csv(code_presence, file.path(paths$logs, "ep_code_presence.csv"))
print(code_presence)

# ---- 2. Duplicates ----
dup_id <- ds |> count(uf, comp, IDEQUIPE) |> filter(n > 1) |> collect()
dup_prog <- ds |>
  filter(TIPO_EQP %in% look_types) |>
  count(uf, comp, IDEQUIPE, TIPO_EQP) |> filter(n > 1) |> collect()
na_id <- ds |> filter(is.na(IDEQUIPE) | IDEQUIPE == "") |> count(comp) |> collect()
dup_summary <- tibble(
  check = c("IDEQUIPE repeated within file (all types)", "files with such repeats",
            "IDEQUIPE x type repeated within file (codes 22-81)", "records with empty IDEQUIPE"),
  value = c(sum(dup_id$n - 1L), n_distinct(dup_id$uf, dup_id$comp),
            sum(dup_prog$n - 1L), sum(na_id$n))
)
write_csv(dup_id, file.path(paths$logs, "ep_duplicate_idequipe.csv"))
print(dup_summary)

# ---- 3. Program-code records (kept at record level for later scripts) ----
# The Distrito Federal is registered by administrative region (CODUFMUN 5300xx);
# the IBGE municipality is Brasilia (530010). CODUFMUN is kept as in the file.
rec <- ds |> filter(TIPO_EQP %in% look_types) |> collect() |>
  mutate(m = ym_comp(comp),
         mun6 = if_else(str_sub(CODUFMUN, 1, 2) == "53", "530010", CODUFMUN),
         status = case_when(DT_DESAT == "900001" ~ "active",
                            TP_DESAT == "1" ~ "deact_temp",
                            TP_DESAT == "2" ~ "deact_def",
                            .default = "other"))
write_parquet(rec, file.path(paths$out, "ep_program_records.parquet"))

# ---- 4. Test of the active rule on the program codes, whole panel (condition 5) ----
rule_check <- rec |>
  filter(TIPO_EQP %in% panel_types) |>
  mutate(dt_desat_class = case_when(DT_DESAT == "900001" ~ "900001",
                                    str_detect(DT_DESAT, "^(19|20)\\d{2}(0[1-9]|1[0-2])$") ~ "valid AAAAMM",
                                    is.na(DT_DESAT) | DT_DESAT == "" ~ "empty",
                                    .default = "other")) |>
  count(TIPO_EQP, dt_desat_class, TP_DESAT, MOTDESAT, name = "records")
write_csv(rule_check, file.path(paths$logs, "active_rule_check.csv"))
rule_violations <- rec |>
  filter(TIPO_EQP %in% panel_types) |>
  summarise(
    active_with_reason = sum(status == "active" & !(MOTDESAT %in% c("00", "0", "") & TP_DESAT %in% c("0", ""))),
    inactive_without_type = sum(status != "active" & TP_DESAT %in% c("0", "", NA)),
    desat_before_ativa = sum(status != "active" & DT_DESAT < DT_ATIVA, na.rm = TRUE),
    ativa_after_comp = sum(ym_date(DT_ATIVA) > m, na.rm = TRUE),
    desat_after_comp = sum(status != "active" & ym_date(DT_DESAT) > m, na.rm = TRUE)
  )
write_csv(rule_violations, file.path(paths$logs, "active_rule_violations.csv"))
print(rule_violations)

# ---- 5. Panel: municipality x month x type, zero-filled ----
ibge_mun <- read_csv(file.path(paths$out, "ibge_municipalities.csv"), col_types = cols(.default = "c"))
mun_ep <- rec |> distinct(mun6) |> pull()
mun_not_ibge <- setdiff(mun_ep, ibge_mun$mun6)
cat("CODUFMUN not in IBGE list:", length(mun_not_ibge), str_c(mun_not_ibge, collapse = " "), "\n")

counts <- rec |>
  filter(TIPO_EQP %in% panel_types) |>
  count(mun6, comp, type = TIPO_EQP, status) |>
  pivot_wider(names_from = status, values_from = n, values_fill = 0L)
for (s in c("active", "deact_temp", "deact_def", "other")) if (!s %in% names(counts)) counts[[s]] <- 0L

panel <- expand_grid(mun6 = union(ibge_mun$mun6, mun_ep), comp = all_comps, type = panel_types) |>
  left_join(counts, by = c("mun6", "comp", "type")) |>
  mutate(across(c(active, deact_temp, deact_def, other), \(x) replace_na(x, 0L)),
         n_records = active + deact_temp + deact_def + other,
         m = ym_comp(comp)) |>
  select(mun6, comp, m, type, n_records, n_active = active, n_deact_temp = deact_temp,
         n_deact_def = deact_def, n_other = other)
write_parquet(panel, file.path(paths$out, "panel_mun_month_type.parquet"))

# Per municipality x type: first competence with an active team, first with any
# record, and the smallest declared activation date (condition 7).
mun_type_summary <- rec |>
  filter(TIPO_EQP %in% panel_types) |>
  group_by(mun6, type = TIPO_EQP) |>
  summarise(first_comp_any_record = ym_label(min(m)),
            first_comp_active = if (any(status == "active")) ym_label(min(m[status == "active"])) else NA_character_,
            min_dt_ativa = ym_label(min(ym_date(DT_ATIVA), na.rm = TRUE)),
            n_team_ids = n_distinct(IDEQUIPE), .groups = "drop")
write_csv(mun_type_summary, file.path(paths$out, "mun_type_summary.csv"))

# ---- 6. National monthly series by type, and check against TabNet ----
series <- panel |>
  group_by(comp, m, type) |>
  # mun_with_active first: summarise() evaluates in order and would see the sums.
  summarise(mun_with_active = sum(n_active > 0),
            across(c(n_records, n_active, n_deact_temp, n_deact_def), sum), .groups = "drop") |>
  mutate(month = ym_label(m))
write_csv(series, file.path(paths$out, "series_national_by_type.csv"))

months_pt <- c("Jan", "Fev", "Mar", "Abr", "Mai", "Jun", "Jul", "Ago", "Set", "Out", "Nov", "Dez")
tabnet <- read_csv(file.path(paths$raw_tabnet, "national_series_by_type.csv"), col_types = cols(.default = "c")) |>
  mutate(m = as.integer(str_sub(row, 1, 4)) * 12L + match(str_sub(row, 6, 8), months_pt) - 1L,
         n_tabnet = as.integer(n)) |>
  select(m, type, n_tabnet)
tabnet_check <- series |>
  filter(type %in% c("22", "23", "46", "47")) |>
  inner_join(tabnet, by = c("m", "type")) |>
  mutate(diff = n_records - n_tabnet)
write_csv(tabnet_check, file.path(paths$logs, "series_vs_tabnet.csv"))
cat("Series vs TabNet: months compared", n_distinct(tabnet_check$m),
    "; cells with difference", sum(tabnet_check$diff != 0), "\n")
print(filter(tabnet_check, diff != 0), n = 50)
