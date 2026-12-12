# Condition 8: late insertion. For each competence M, the count of active
# program teams observed in the file of M is compared with the count
# reconstructed for M from the dates declared in a later file L (L = M + 12 and
# L = last competence): records of L with DT_ATIVA <= M and (DT_DESAT ==
# "900001" or DT_DESAT > M). Reconstructed > observed means teams entered the
# register after M with an activation date at or before M (retroactive
# insertion); observed > reconstructed means teams present in M were later
# deleted or re-dated. Grouped by the FTP rewrite batch of the file of M.
# Also: lag between declared activation (DT_ATIVA) and first appearance of each
# IDEQUIPE in the files (IDEQUIPE is not stable over long horizons: see
# passo2_adocao_cnes.md, section 1, so long lags can be renumbering).

source("R/00_setup.R")
suppressPackageStartupMessages(library(arrow))

ym_comp <- function(x) (2000L + as.integer(str_sub(x, 1, 2))) * 12L + as.integer(str_sub(x, 3, 4)) - 1L
ym_date <- function(x) as.integer(str_sub(x, 1, 4)) * 12L + as.integer(str_sub(x, 5, 6)) - 1L
types <- c("22", "23", "46")

rec <- read_parquet(file.path(paths$out, "ep_program_records.parquet")) |>
  filter(TIPO_EQP %in% types) |>
  mutate(ativa_m = ym_date(DT_ATIVA),
         desat_m = if_else(DT_DESAT == "900001", .Machine$integer.max, ym_date(DT_DESAT)))

# Rewrite batch of each competence: modal FTP date over the 27 UF files.
listing <- list.files(paths$raw_ep, "^_listing_.*\\.csv$", full.names = TRUE) |> sort() |> last() |>
  read_csv(col_types = cols(.default = "c")) |>
  filter(str_detect(file, "^EP[A-Z]{2}\\d{4}\\.dbc$")) |>
  mutate(comp = str_sub(file, 5, 8), ftp_date = mdy(ftp_date))
batch <- listing |>
  count(comp, ftp_date) |>
  slice_max(n, by = comp, with_ties = FALSE) |>
  mutate(batch = case_when(ftp_date == ymd("2014-06-04") ~ "regravado em 04/06/2014",
                           ftp_date == ymd("2016-08-09") ~ "regravado em 09/08/2016",
                           ftp_date >= ymd("2016-08-10") & ftp_date <= ymd("2016-08-17") ~ "regravado em 11-17/08/2016",
                           .default = "data própria")) |>
  select(comp, ftp_date, batch)

comps <- sort(unique(rec$comp))
last_comp <- max(comps)

observed <- rec |> filter(desat_m == .Machine$integer.max) |> count(comp, mun6, type = TIPO_EQP, name = "obs")

reconstruct <- function(M, L) {
  mm <- ym_comp(M)
  rec |>
    filter(comp == L, ativa_m <= mm, desat_m > mm) |>
    count(mun6, type = TIPO_EQP, name = "rec") |>
    mutate(comp = M)
}

pairs <- tibble(M = comps) |>
  mutate(L12 = map_chr(M, \(x) { t <- ym_comp(x) + 12L; s <- sprintf("%02d%02d", t %/% 12L - 2000L, t %% 12L + 1L); if (s %in% comps) s else NA_character_ }),
         Llast = last_comp)

compare_with <- function(col) {
  p <- filter(pairs, !is.na(.data[[col]]), M != .data[[col]])
  rebuilt <- map2(p$M, p[[col]], reconstruct) |> list_rbind()
  full_join(filter(observed, comp %in% p$M), rebuilt, by = c("comp", "mun6", "type")) |>
    mutate(across(c(obs, rec), \(x) replace_na(x, 0L)), later_file = col)
}
cmp <- bind_rows(compare_with("L12"), compare_with("Llast")) |>
  left_join(batch, by = "comp")
cmp <- cmp |> mutate(retro = pmax(rec - obs, 0L), lost = pmax(obs - rec, 0L))
write_parquet(cmp, file.path(paths$out, "late_insertion_cells.parquet"))

by_batch <- cmp |>
  group_by(later_file, batch) |>
  summarise(n_comps = n_distinct(comp), cells_diff = sum(rec != obs), cells = n(), obs = sum(obs), rec = sum(rec),
            retro_inserted = sum(retro), lost_or_redated = sum(lost), .groups = "drop") |>
  mutate(pct_retro = 100 * retro_inserted / obs, pct_lost = 100 * lost_or_redated / obs)
write_csv(by_batch, file.path(paths$out, "late_insertion_by_batch.csv"))
print(by_batch, width = Inf)

by_year <- cmp |>
  filter(later_file == "L12") |>
  mutate(year = 2000L + as.integer(str_sub(comp, 1, 2))) |>
  group_by(year) |>
  summarise(retro_inserted = sum(retro), lost_or_redated = sum(lost), obs = sum(obs), rec = sum(rec),
            .groups = "drop")
write_csv(by_year, file.path(paths$out, "late_insertion_by_year_L12.csv"))
print(by_year)

# Municipality-level consequence: months where the municipality has no observed
# active EMAD (22/46) but the reconstruction from M + 12 says it had one.
mun_level <- cmp |>
  filter(later_file == "L12", type %in% c("22", "46")) |>
  group_by(comp, mun6, batch) |>
  summarise(obs = sum(obs), rec = sum(rec), .groups = "drop") |>
  summarise(mun_months_obs = sum(obs > 0), mun_months_rec = sum(rec > 0),
            rec_only = sum(rec > 0 & obs == 0), obs_only = sum(obs > 0 & rec == 0), .by = batch)
write_csv(mun_level, file.path(paths$out, "late_insertion_mun_level.csv"))
print(mun_level)

# ---- Lag between declared activation and first appearance ----
first_seen <- rec |>
  group_by(IDEQUIPE, type = TIPO_EQP) |>
  summarise(first_m = min(ym_comp(comp)), first_comp = comp[which.min(ym_comp(comp))],
            ativa_m = ativa_m[which.min(ym_comp(comp))], .groups = "drop") |>
  mutate(lag = first_m - ativa_m) |>
  filter(first_comp != min(comps)) |>  # left-censored: present in the first file read
  left_join(batch, by = c("first_comp" = "comp"))

lag_dist <- first_seen |>
  mutate(lag_class = cut(lag, c(-Inf, -1, 0, 1, 2, 3, 6, 12, 24, Inf), right = TRUE,
                         labels = c("negativa", "0", "1", "2", "3", "4-6", "7-12", "13-24", "25 ou mais"))) |>
  count(batch, lag_class) |>
  mutate(pct = 100 * n / sum(n), .by = batch)
write_csv(lag_dist, file.path(paths$out, "activation_lag_distribution.csv"))
print(lag_dist, n = Inf)
first_seen |> summarise(n = n(), median = median(lag), p90 = quantile(lag, 0.9), p99 = quantile(lag, 0.99),
                        .by = batch) |> print()
