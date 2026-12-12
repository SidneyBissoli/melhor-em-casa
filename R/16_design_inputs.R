# Inputs for the step 3 proposal (definitions to be fixed). Exposure data only:
# CNES EP panel (step 2), Census 2010 population, federal funding values of the
# norms (passo 0, section 3) and the TabNet health-region table shipped in
# TAB_CNES.zip (CNV/BR_regsaudmun.cnv, generated 09/12/2026). No hospital outcome
# data is read here.

source("R/00_setup.R")
suppressPackageStartupMessages(library(arrow))

ym <- function(y, mth) y * 12L + mth - 1L
panel <- read_parquet(file.path(paths$out, "panel_mun_month_type.parquet")) |>
  mutate(year = m %/% 12L, month = m %% 12L + 1L)
wide <- panel |> select(mun6, m, year, month, type, n_active, n_records) |>
  pivot_wider(names_from = type, values_from = c(n_active, n_records), names_sep = "_") |>
  mutate(emad = n_active_22 + n_active_46, emad_rec = n_records_22 + n_records_46,
         other = n_active_47 + n_active_77)
pop <- read_csv(file.path(paths$out, "ibge_population.csv"), col_types = cols(mun6 = "c")) |>
  filter(source == "censo2010") |> select(mun6, pop2010 = pop)

# ---- 1. Adoption (first month with an active 22/46 team) and exclusions ----
adopt <- wide |> filter(emad > 0) |> group_by(mun6) |> summarise(g_m = min(m), .groups = "drop") |>
  mutate(g = g_m %/% 12L, g_month = g_m %% 12L + 1L)
# A municipality is contaminated by codes 47/77 if it has an active 47/77 team in a
# month without an active 22/46 team.
other_only <- wide |> filter(other > 0, emad == 0) |> group_by(mun6) |>
  summarise(first_other_only = min(year), first_other_only_m = min(m), .groups = "drop")
mun <- pop |> left_join(adopt, by = "mun6") |> left_join(other_only, by = "mun6")
univ0 <- mun |> filter(pop2010 >= 20000)
cat("Universe >= 20k (Census 2010):", nrow(univ0), "\n")
cat("  with 47/77 active and no 22/46 in the same month, ever:", sum(!is.na(univ0$first_other_only)),
    "; up to 2019:", sum(univ0$first_other_only <= 2019, na.rm = TRUE), "\n")
univ0 |> filter(!is.na(first_other_only)) |>
  count(status = case_when(is.na(g) ~ "never 22/46", g > first_other_only ~ "47/77 before 22/46",
                           TRUE ~ "47/77 after an exit of 22/46")) |> print()
# Version asked for in the review: only the 19 municipalities that never had 22/46.
univ0 |> filter(!(is.na(g) & !is.na(first_other_only))) |>
  mutate(grp = case_when(is.na(g) ~ "never", g <= 2019 ~ "treated 2011-2019", TRUE ~ "treated after 2019")) |>
  count(grp) |> print()
# Rule proposed: drop a municipality if it had 47/77 without 22/46 before its own adoption
# of 22/46 (contaminated as a comparison unit) or never adopted 22/46. Municipalities
# with 47/77 only after an exit of 22/46 stay (they are treated, absorbing).
univ1 <- univ0 |> filter(is.na(first_other_only_m) | (!is.na(g_m) & first_other_only_m > g_m))
cohort_group <- function(d) d |>
  mutate(grp = case_when(is.na(g) ~ "never", g <= 2019 ~ "treated 2011-2019", TRUE ~ "treated after 2019"))
cat("After excluding 47/77-only municipalities:", nrow(univ1), "\n")
univ1 |> cohort_group() |> count(grp) |> print()
univ1 |> count(g) |> print(n = 20)

# ---- 2. Common support for large municipalities ----
# Logit of adoption up to 2016 (cohorts of the main estimand) against not adopting up
# to 2020 (comparison units still available at t = 2019 with one year of anticipation).
cs <- univ1 |> filter(is.na(g) | g <= 2016 | g >= 2021) |>
  mutate(d = as.integer(!is.na(g) & g <= 2016), lp = log(pop2010))
fit1 <- glm(d ~ lp, family = binomial, data = cs)
fit2 <- glm(d ~ lp + I(lp^2), family = binomial, data = cs)
grid <- tibble(lp = seq(log(2e4), log(1.2e7), length.out = 4000))
cut_at <- function(fit) {
  p <- predict(fit, grid, type = "response")
  exp(grid$lp[which(p >= 0.9)[1]])
}
cat("Population where fitted P(adopt by 2016) reaches 0.9: linear", round(cut_at(fit1)),
    "; quadratic", round(cut_at(fit2)), "\n")
univ1 |> mutate(band = cut(pop2010, c(2e4, 4e4, 1e5, 1.5e5, 2e5, 3e5, 5e5, 1e6, Inf), right = FALSE, dig.lab = 8),
                st = case_when(is.na(g) ~ "never", g <= 2016 ~ "g<=2016", g <= 2020 ~ "g 2017-2020", TRUE ~ "g>=2021")) |>
  count(band, st) |> pivot_wider(names_from = st, values_from = n, values_fill = 0) |>
  mutate(share_treated_2016 = `g<=2016` / (`g<=2016` + never + `g>=2021`)) |> print(width = Inf)
p_star <- round(cut_at(fit1), -3)
write_csv(tibble(rule = "logit(adopt<=2016 vs not adopted by 2020) ~ log(pop2010); p = 0.9",
                 cut_linear = cut_at(fit1), cut_quadratic = cut_at(fit2)),
          file.path(paths$out, "design_common_support.csv"))
univ <- univ1 |> filter(pop2010 < cut_at(fit1))
cat("Excluded by the common-support rule:", nrow(univ1) - nrow(univ), "\n")
univ1 |> filter(pop2010 >= cut_at(fit1)) |> cohort_group() |> count(grp) |> print()
cat("Final universe:", nrow(univ), "\n")
univ |> cohort_group() |> count(grp) |> print()
univ |> count(g) |> print(n = 20)
univ |> mutate(band = cut(pop2010, c(2e4, 4e4, 1e5, Inf), right = FALSE, dig.lab = 8), est = !is.na(g) & g <= 2016) |>
  count(band, est) |> pivot_wider(names_from = est, values_from = n, names_prefix = "cohort_2011_2016_") |> print()
write_csv(univ |> select(mun6, pop2010, g_m, g, g_month), file.path(paths$out, "design_universe.csv"))

# ---- 3. Adoption year: file of the month x declared activation date ----
rec <- read_parquet(file.path(paths$out, "ep_program_records.parquet"),
                    col_select = c("mun6", "m", "TIPO_EQP", "DT_ATIVA", "status")) |>
  filter(TIPO_EQP %in% c("22", "46")) |>
  mutate(dt_m = ym(as.integer(str_sub(DT_ATIVA, 1, 4)), as.integer(str_sub(DT_ATIVA, 5, 6))))
decl_first <- rec |> filter(status == "active") |> inner_join(adopt |> select(mun6, g_m), by = "mun6") |>
  filter(m == g_m) |> group_by(mun6) |> summarise(decl_first_m = min(dt_m), .groups = "drop")
decl_ever <- rec |> group_by(mun6) |> summarise(decl_ever_m = min(dt_m), .groups = "drop")
dates <- adopt |> left_join(decl_first, by = "mun6") |> left_join(decl_ever, by = "mun6") |>
  mutate(dy_first = decl_first_m %/% 12L - g, dy_ever = decl_ever_m %/% 12L - g,
         lag_first = g_m - decl_first_m, lag_ever = g_m - decl_ever_m)
date_tab <- function(d, label) {
  d |> summarise(set = label, n = n(),
                 same_year_first = sum(dy_first == 0), decl_1y_earlier_first = sum(dy_first == -1),
                 decl_2y_or_more_earlier_first = sum(dy_first <= -2), decl_later_first = sum(dy_first > 0),
                 same_year_ever = sum(dy_ever == 0), decl_1y_earlier_ever = sum(dy_ever == -1),
                 decl_2y_or_more_earlier_ever = sum(dy_ever <= -2), decl_later_ever = sum(dy_ever > 0),
                 median_lag_months_first = median(lag_first), p90_lag_months_first = quantile(lag_first, 0.9))
}
est_set <- univ |> filter(!is.na(g), g <= 2016)
date_out <- bind_rows(date_tab(dates, "all adopters (22/46)"),
                      date_tab(dates |> semi_join(univ |> filter(!is.na(g)), by = "mun6"), "final universe, all cohorts"),
                      date_tab(dates |> semi_join(est_set, by = "mun6"), "final universe, cohorts 2011-2016"))
write_csv(date_out, file.path(paths$out, "design_adoption_year_mismatch.csv"))
print(date_out, width = Inf)
dates |> semi_join(est_set, by = "mun6") |> count(dy_first) |> print()
# Share of the year before adoption (g - 1) already covered by the declared activation
# date: attenuation factor of the base period if the team worked before it was registered.
pre_cover <- dates |> semi_join(est_set, by = "mun6") |>
  mutate(months_pre = pmin(12L, pmax(0L, ym(g, 1L) - decl_first_m)))
cat("Mean share of year g-1 covered by the declared date:", mean(pre_cover$months_pre / 12),
    "; municipalities with any:", sum(pre_cover$months_pre > 0), "of", nrow(pre_cover), "\n")
write_csv(pre_cover |> summarise(n = n(), mun_with_pre_exposure = sum(months_pre > 0),
                                 mean_share_year_before = mean(months_pre / 12)),
          file.path(paths$out, "design_pre_exposure_declared.csv"))

# ---- 4. Exposure in event years 0 to 3 (cohorts 2011-2016) ----
ev <- wide |> inner_join(est_set |> select(mun6, g, g_m, pop2010), by = "mun6") |>
  mutate(e = year - g) |> filter(e >= 0, e <= 3)
expo <- ev |> group_by(mun6, g, e, pop2010) |>
  summarise(months_on = sum(emad > 0), .groups = "drop")
expo_tab <- expo |> group_by(e) |>
  summarise(mun_years = n(), mean_share_months = mean(months_on / 12),
            pw_share_months = weighted.mean(months_on / 12, pop2010),
            full_year = mean(months_on == 12), zero_months = mean(months_on == 0), .groups = "drop")
write_csv(expo_tab, file.path(paths$out, "design_exposure_by_event_year.csv"))
print(expo_tab)
expo |> filter(e >= 1) |> summarise(mean_share = mean(months_on / 12), pw_share = weighted.mean(months_on / 12, pop2010),
                                    mun_with_gap = n_distinct(mun6[months_on < 12]), mun = n_distinct(mun6)) |> print()

# ---- 5. Federal cost per inhabitant in event years 1 to 3 ----
# Monthly funding per team (passo 0, section 3): Portaria 2.527/2011 R$ 34.560 (EMAD) and
# R$ 6.000 (EMAP); Portaria 1.505/2013, from 06/2013, R$ 50.000 (EMAD 1), R$ 34.000
# (EMAD 2), R$ 6.000 (EMAP); Portaria 1.450/2023, from 09/2023, R$ 65.000, 44.200, 7.800.
cost <- ev |> filter(e >= 1) |>
  mutate(v22 = case_when(m < ym(2013L, 6L) ~ 34560, m < ym(2023L, 9L) ~ 50000, TRUE ~ 65000),
         v46 = if_else(m < ym(2023L, 9L), 34000, 44200),
         v23 = if_else(m < ym(2023L, 9L), 6000, 7800),
         cost = n_active_22 * v22 + n_active_46 * v46 + n_active_23 * v23) |>
  group_by(mun6, pop2010, g, e) |> summarise(cost = sum(cost), .groups = "drop") |>
  group_by(mun6, pop2010, g) |> summarise(cost_year = mean(cost), .groups = "drop") |>
  mutate(cost_pc = cost_year / pop2010,
         band = cut(pop2010, c(2e4, 4e4, 1e5, Inf), right = FALSE, dig.lab = 8))
cost_tab <- bind_rows(
  cost |> group_by(band = as.character(band)) |>
    summarise(n = n(), unweighted = mean(cost_pc), pop_weighted = sum(cost_year) / sum(pop2010),
              p10 = quantile(cost_pc, 0.1), p90 = quantile(cost_pc, 0.9), .groups = "drop"),
  cost |> summarise(band = "all", n = n(), unweighted = mean(cost_pc), pop_weighted = sum(cost_year) / sum(pop2010),
                    p10 = quantile(cost_pc, 0.1), p90 = quantile(cost_pc, 0.9)))
write_csv(cost_tab, file.path(paths$out, "design_cost_per_capita.csv"))
print(cost_tab)

# ---- 6. Comparison units exposed to a treated municipality in the same health region ----
cnv <- read_lines(file.path(paths$raw_doc, "tab_cnes", "CNV", "BR_regsaudmun.cnv"),
                  locale = locale(encoding = "latin1"))
reg_lines <- str_match(cnv, "^\\s*\\d+\\s+(\\d{5})\\s+(.+?)\\s{2,}([\\d,]+)\\s*$")
regions <- tibble(region = reg_lines[, 2], region_name = reg_lines[, 3], codes = reg_lines[, 4]) |>
  filter(!is.na(region)) |> separate_longer_delim(codes, ",") |> rename(mun6 = codes) |>
  mutate(mun6 = if_else(str_sub(mun6, 1, 2) == "53", "530010", mun6)) |> distinct(mun6, .keep_all = TRUE)
cat("Health regions:", n_distinct(regions$region), "; municipalities mapped:", nrow(regions),
    "; universe municipalities without region:", sum(!univ$mun6 %in% regions$mun6), "\n")
write_csv(regions, file.path(paths$out, "health_regions.csv"))
all_adopt <- adopt |> left_join(regions, by = "mun6")
# For each municipality: first adoption year among the OTHER municipalities of its region.
reg_first <- all_adopt |> filter(!is.na(region)) |> group_by(region) |>
  summarise(g1 = min(g), n_g1 = sum(g == min(g)), g2 = sort(c(g, Inf, Inf))[2], .groups = "drop")
u <- univ |> left_join(regions |> select(mun6, region), by = "mun6") |> left_join(reg_first, by = "region") |>
  mutate(other_first = case_when(is.na(g1) ~ Inf, is.na(g) ~ as.numeric(g1),
                                 g == g1 & n_g1 == 1 ~ as.numeric(g2), TRUE ~ as.numeric(g1)))
# Universe with health region and exposure year (first adoption by another municipality
# of the region; Inf if none), read by R/19_design_inputs_v3.R.
write_csv(u |> select(mun6, pop2010, g, region, other_first), file.path(paths$out, "design_universe_exposure.csv"))
contam <- map(2012:2019, \(t) {
  ctrl <- u |> filter(is.na(g) | g > t + 1)
  tibble(year = t, controls = nrow(ctrl), exposed = sum(ctrl$other_first <= t),
         clean = sum(ctrl$other_first > t), share_exposed = mean(ctrl$other_first <= t),
         pw_share_exposed = weighted.mean(ctrl$other_first <= t, ctrl$pop2010))
}) |> list_rbind()
write_csv(contam, file.path(paths$out, "design_control_exposure_by_region.csv"))
print(contam)
u |> filter(!is.na(g), g <= 2016) |> summarise(treated = n(), first_in_region = sum(other_first >= g)) |> print()
# Size of treated cohorts 2011-2016 and of clean comparison units in 2019, by population band.
u |> mutate(band = cut(pop2010, c(2e4, 4e4, 1e5, Inf), right = FALSE, dig.lab = 8),
            role = case_when(!is.na(g) & g <= 2016 ~ "treated_2011_2016",
                             (is.na(g) | g > 2020) & other_first > 2019 ~ "clean_control_2019",
                             is.na(g) | g > 2020 ~ "exposed_control_2019", TRUE ~ "other")) |>
  count(band, role) |> pivot_wider(names_from = role, values_from = n, values_fill = 0) |> print()

# ---- 7. Narrow population bands around 20 thousand (first stage of the 2019 study) ----
bands <- wide |> filter(month == 12L, year %in% 2011:2013) |> inner_join(pop, by = "mun6") |>
  mutate(band = cut(pop2010, c(1e4, 1.5e4, 2e4, 2.5e4, 3e4, 4e4), right = FALSE, dig.lab = 8)) |> filter(!is.na(band)) |>
  group_by(year, band) |>
  summarise(mun = n(), with_active = sum(emad > 0), with_record = sum(emad_rec > 0), .groups = "drop")
write_csv(bands, file.path(paths$out, "size_narrow_bands_2011_2013.csv"))
print(bands, n = 30)
