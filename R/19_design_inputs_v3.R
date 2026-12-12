# Design inputs for version 3 of the step 3 proposal. Exposure data only: adoption
# years (CNES EP panel), Census 2010 population and health regions, as saved by
# R/16_design_inputs.R. No hospital outcome data is read here.
#   1. Effective number of comparison units under the weights of the estimator.
#   2. Coefficients of the spillover discount: how much the main estimate moves per
#      unit of spillover effect at each year of exposure.
#   3. Sample sizes of the spillover analysis (exposed against clean comparison units).

source("R/00_setup.R")
source("R/17_pairwise_did.R")

u <- read_csv(file.path(paths$out, "design_universe_exposure.csv"),
              col_types = cols(mun6 = "c", region = "c", g = "i")) |>
  mutate(id = as.integer(mun6), lpop = log(pop2010),
         band = cut(pop2010, c(2e4, 4e4, 1e5, Inf), right = FALSE, labels = c("20-40k", "40-100k", "100k+")))
est_cells <- expand_grid(g = 2011:2016, e = 1:3) |> mutate(t = g + e, base = g - 1)
kish <- function(x) sum(x)^2 / sum(x^2)

# ---- 1. Effective number of comparison units ----
# Cell (g, t): cohort g against municipalities that do not adopt until t + 1 (main
# comparison) or, in addition, whose health region has no treated municipality until t
# (sensitivity). Comparison units weigh w * p / (1 - p): w is the analysis weight and p
# the propensity score, here a logit on log population only. More covariates tend to
# concentrate the weights further.
neff_cell <- function(d, gg, tt, weighted, clean) {
  dd <- d |> mutate(D = !is.na(g) & g == gg) |>
    filter(D | ((is.na(g) | g > tt + 1) & (!clean | other_first > tt)))
  if (sum(dd$D) < 5 || sum(!dd$D) < 5) return(NULL)
  w <- if (weighted) dd$pop2010 / mean(dd$pop2010) else rep(1, nrow(dd))
  ps <- suppressWarnings(glm.fit(cbind(1, dd$lpop), as.integer(dd$D), weights = w, family = binomial()))$fitted.values
  om <- (w * ps / (1 - ps))[!dd$D]
  tibble(g = gg, t = tt, treated = sum(dd$D), controls = sum(!dd$D), neff_controls = kish(om),
         top5_share = sum(sort(om, decreasing = TRUE)[1:5]) / sum(om))
}
scopes <- c(list(all = u), split(u, u$band))
neff <- expand_grid(scope = names(scopes), weighted = c(TRUE, FALSE), clean = c(FALSE, TRUE)) |>
  pmap(\(scope, weighted, clean) {
    d <- scopes[[scope]]
    # `by_cell` must not share a name with a column below: tibble() evaluates in sequence.
    by_cell <- pmap(est_cells |> select(g, t), \(g, t) neff_cell(d, g, t, weighted, clean)) |> list_rbind()
    tr <- d |> filter(!is.na(g), g <= 2016)
    tibble(scope = scope, weights = if_else(weighted, "population 2010", "none"),
           comparison = if_else(clean, "clean regions only", "all not yet treated"),
           cells = nrow(by_cell), treated = nrow(tr),
           treated_in_cells = sum(by_cell$treated) / 3,
           neff_treated = kish(if (weighted) tr$pop2010 else rep(1, nrow(tr))),
           controls_min = min(by_cell$controls), controls_median = median(by_cell$controls),
           neff_controls_min = min(by_cell$neff_controls), neff_controls_median = median(by_cell$neff_controls),
           top5_share_median = median(by_cell$top5_share))
  }) |> list_rbind()
write_csv(neff, file.path(paths$out, "design_effective_controls.csv"))
print(neff, n = 20, width = Inf)

# ---- 2. Coefficients of the spillover discount ----
# S_k(i, t) = 1 if municipality i has no team of its own at t and its region has had a
# treated municipality for k years (k = t - exposure year). If the spillover effect on
# the outcome is s(k), the main estimate is shifted by B = sum_k b_k * s(k), where b_k is
# the main estimator applied to S_k in place of the outcome (the estimator is linear in
# the outcome). b_k has two parts: comparison units that become exposed between the base
# year and t, and cohort units already exposed in the base year (their own team is
# assumed to replace, not add to, the spillover).
k_max <- 8L
panel <- u |> select(id, pop2010, lpop, g, other_first) |> cross_join(tibble(year = 2008:2019)) |>
  mutate(G_true = if_else(is.na(g), 0L, g),
         k = if_else(year >= other_first & (is.na(g) | year < g), pmin(year - other_first, k_max), NA_real_))
b_total <- map_dbl(0:k_max, \(kk) {
  res <- pw_att_gt(panel |> mutate(s = as.numeric(!is.na(k) & k == kk)), "s", "id", "year", "G_true",
                   cells = est_cells, control_rule = \(g, t, base, units) units$G > t + 1,
                   xformla = ~lpop, weightsname = "pop2010")
  pw_aggte_dynamic(res, min_e = 1, max_e = 3)$overall$att
})
# Cohort part: minus the population-weighted share of the cohorts 2011-2016 exposed for
# k years in their base year g - 1 (the same for the three event years).
tr <- u |> filter(!is.na(g), g <= 2016) |>
  mutate(k_base = if_else(g - 1 >= other_first, pmin(g - 1 - other_first, k_max), NA_real_))
b_cohort <- map_dbl(0:k_max, \(kk) -weighted.mean(!is.na(tr$k_base) & tr$k_base == kk, tr$pop2010))
spill <- tibble(k = 0:k_max, b_cohort = b_cohort, b_comparison = b_total - b_cohort, b_total = b_total)
spill <- bind_rows(spill |> mutate(k = as.character(k)),
                   spill |> summarise(k = "sum", across(-k, sum)))
write_csv(spill, file.path(paths$out, "design_spillover_discount_coefficients.csv"))
print(spill, n = 20)
cat("Cohorts 2011-2016 exposed in the base year: ", sum(!is.na(tr$k_base)), " of ", nrow(tr),
    "; population-weighted share: ", weighted.mean(!is.na(tr$k_base), tr$pop2010), "\n", sep = "")

# ---- 3. Sample sizes of the spillover analysis ----
# Exposure cohort h = year in which another municipality of the region first has a team.
# Cell (h, t): exposed = municipalities of cohort h without a team of their own until
# t + 1; comparison = municipalities without a team of their own until t + 1 in regions
# without any treated municipality until t + 1.
spill_cells <- expand_grid(h = 2011:2018, kk = 0:5) |> mutate(t = h + kk) |> filter(t <= 2019) |>
  pmap(\(h, kk, t) {
    own_free <- is.na(u$g) | u$g > t + 1
    ex <- own_free & u$other_first == h
    cl <- own_free & u$other_first > t + 1
    tibble(h = h, k = kk, t = t, exposed = sum(ex), exposed_neff_pop = kish(u$pop2010[ex]),
           clean = sum(cl), clean_neff_pop = kish(u$pop2010[cl]),
           clean_100k = sum(cl & u$pop2010 >= 1e5))
  }) |> list_rbind()
write_csv(spill_cells, file.path(paths$out, "design_spillover_cells.csv"))
spill_cells |> group_by(k) |>
  summarise(cohorts = n(), exposed = sum(exposed), clean_min = min(clean), clean_max = max(clean),
            clean_100k_min = min(clean_100k), .groups = "drop") |> print()
spill_cells |> filter(k == 0) |> print(n = 10)
