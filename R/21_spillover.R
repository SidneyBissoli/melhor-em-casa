# Spillover estimator of step 3 (docs/passo3_fixacao_definicoes.md, section 4.3, frozen
# definitions) and the discounted estimate of section 4.4, built on the pairwise doubly
# robust functions of R/17_pairwise_did.R, which are used unchanged. Functions only:
# R/22_coverage_simulation_passo4.R runs the noise-free checks and the coverage simulations.
#
# Panel expected by every function: one row per municipality-year, balanced, with columns
#   id      municipality
#   year    calendar year
#   pop2010 Census 2010 population (analysis weight)
#   lpop    log of pop2010 (covariate of the simulations; the real covariates enter by xformla)
#   region  health region (December 2026 division)
#   G_own   own adoption year, 0 if never (cohort variable of the main estimand)
#   own     own adoption year, Inf if never
#   H       exposure year: first year in which ANOTHER municipality of the region has a team
#           22 or 46 (any municipality, inside or outside the universe), Inf if none

source("R/17_pairwise_did.R")

# ---- Main estimand (sections 2 and 10) ----
# Cohorts 2011-2016, event years 1 to 3, base year g - 1, comparison units that do not adopt
# until t + 1; mean of the three event-year effects, cohorts weighted by population.
me_cells <- expand_grid(g = 2011:2016, e = 1:3) |> mutate(t = g + e, base = g - 1)

me_estimate <- function(data, yname, xformla = ~lpop, weightsname = "pop2010") {
  res <- pw_att_gt(data, yname, "id", "year", "G_own", cells = me_cells,
                   control_rule = \(g, t, base, units) units$G > t + 1,
                   xformla = xformla, weightsname = weightsname)
  ag <- pw_aggte_dynamic(res, min_e = 1, max_e = 3)
  list(att = ag$overall$att, inf = ag$inf_overall, cells = res$cells, units = res$units)
}

# ---- Spillover cells and groups (section 4.3) ----
# Cell (h, t): exposure cohort h = 2011-2018, year t = h-2019, base year h - 1, k = t - h.
sp_cells <- expand_grid(g = 2011:2018, t = 2011:2019) |> filter(t >= g) |>
  mutate(base = g - 1, k = t - g)

# Exposed group of cell (h, t): cohort h without a team of their own until t + 1 (a
# municipality leaves its cohort from the year before its own adoption).
sp_rule_exposed <- function(g, t, base, units) units$own > t + 1
# Clean controls of year t: no team of their own until t + 1, in a region with no other
# treated municipality until t + 1.
sp_rule_clean <- function(g, t, base, units) units$own > t + 1 & units$H > t + 1

# Pre-exposure trend test: cohorts 2012-2016, years h - 4, h - 3 and h - 2 against h - 1,
# with the groups of the cell k = 3 of each cohort (exposed without a team of their own
# until h + 4; clean controls until h + 4), whatever the year of the cell.
sp_trend_cells <- expand_grid(g = 2012:2016, e = -4:-2) |> mutate(t = g + e, base = g - 1)
sp_rule_trend_exposed <- function(g, t, base, units) units$own > g + 4
sp_rule_trend_clean <- function(g, t, base, units) units$own > g + 4 & units$H > g + 4

# Coefficients b_k of the discount (data/design_spillover_discount_coefficients.csv), k = 0 to 8:
# `comparison` is the main discount (controls only), `total` the sensitivity (both parts).
sp_read_coefficients <- function(path) {
  b <- read_csv(path, col_types = cols(k = "c", .default = "d")) |> filter(k != "sum") |>
    mutate(k = as.integer(k)) |> arrange(k)
  stopifnot("coefficients must cover k = 0 to 8" = identical(b$k, 0:8))
  list(comparison = b$b_comparison, cohort = b$b_cohort, total = b$b_total)
}

# Population of each cell's treated group, unit by unit: n x cells matrix of
# w_i * 1{i in the treated group of the cell} (w normalized as in pw_att_gt).
sp_members <- function(res, treated_rule) {
  u <- res$units
  pmap(res$cells |> select(g, t, base), \(g, t, base) u$w * (u$G == g & treated_rule(g, t, base, u))) |>
    do.call(what = cbind)
}

# Weighted mean of the effects of the cells in `idx`, with weights proportional to the
# population of each cell's treated group, and its influence function. As in
# did::aggte, the influence function includes the estimation of the weights.
sp_weighted_mean <- function(att, inf, members, idx) {
  m <- members[, idx, drop = FALSE]
  pc <- colMeans(m)
  centered <- sweep(m, 2, pc)
  wif <- centered / sum(pc) - rowSums(centered) %*% t(pc / sum(pc)^2)
  list(att = sum(att[idx] * pc / sum(pc)), share = pc / sum(pc),
       inf = as.numeric(inf[, idx, drop = FALSE] %*% (pc / sum(pc)) + wif %*% att[idx]))
}

# Standard errors clustered by municipality and by health region, and the larger of the two.
sp_se <- function(inf, region) {
  se_mun <- pw_se(inf)
  se_reg <- pw_se(inf, cluster = region)
  c(se_mun = se_mun, se_reg = se_reg, se_max = max(se_mun, se_reg))
}

# ---- Spillover estimator ----
# s_hat(k), k = 0 to 8: population-weighted mean of the cells with t - h = k. Band "5+": mean
# of s_hat(5) to s_hat(8) with the weights of the discount, so that the discount by bands
# equals the discount year by year. B_hat = sum_k b_k * s_hat(k), controls only;
# B_total is the sensitivity with both parts. With trend = TRUE, also the pre-exposure trend
# statistic: mean of the effects in exposure years -4, -3 and -2 against -1.
sp_estimate <- function(data, yname, b, xformla = ~lpop, weightsname = "pop2010", trend = TRUE) {
  res <- pw_att_gt(data, yname, "id", "year", "H", cells = sp_cells, control_rule = sp_rule_clean,
                   xformla = xformla, weightsname = weightsname, treated_rule = sp_rule_exposed)
  members <- sp_members(res, sp_rule_exposed)
  idx_k <- map(0:8, \(kk) which(res$cells$k == kk))
  by_k <- map(idx_k, \(idx) sp_weighted_mean(res$cells$att, res$inf, members, idx))
  s_att <- map_dbl(by_k, "att")
  s_inf <- do.call(cbind, map(by_k, "inf"))
  w5 <- b$comparison[6:9] / sum(b$comparison[6:9])
  region <- res$units$region
  s_tab <- tibble(k = c(as.character(0:8), "5+"),
                  att = c(s_att, sum(s_att[6:9] * w5)),
                  inf = c(map(1:9, \(j) s_inf[, j]), list(as.numeric(s_inf[, 6:9] %*% w5)))) |>
    mutate(se = map(inf, sp_se, region = region)) |> unnest_wider(se) |> select(-inf)
  share_in_k <- numeric(nrow(res$cells))
  share_in_k[unlist(idx_k)] <- unlist(map(by_k, "share"))
  cells <- res$cells |> mutate(share_in_k = share_in_k)
  out <- list(cells = cells, s = s_tab, s_inf = s_inf, units = res$units,
              B = sum(b$comparison * s_att), B_inf = as.numeric(s_inf %*% b$comparison),
              B_total = sum(b$total * s_att), B_total_inf = as.numeric(s_inf %*% b$total))
  if (trend) {
    tr <- pw_att_gt(data, yname, "id", "year", "H", cells = sp_trend_cells, control_rule = sp_rule_trend_clean,
                    xformla = xformla, weightsname = weightsname, treated_rule = sp_rule_trend_exposed)
    tr_members <- sp_members(tr, sp_rule_trend_exposed)
    tr_e <- tr$cells$t - tr$cells$g
    by_e <- map(-4:-2, \(ee) sp_weighted_mean(tr$cells$att, tr$inf, tr_members, which(tr_e == ee)))
    stopifnot("same units in both fits" = identical(tr$units$id, res$units$id))
    out$trend_cells <- tr$cells
    out$trend <- mean(map_dbl(by_e, "att"))
    out$trend_inf <- rowMeans(do.call(cbind, map(by_e, "inf")))
  }
  out
}

# Main estimate, discount and discounted estimate, with standard errors and the covariance
# between theta_hat and B_hat, all from the same influence functions.
sp_discounted <- function(theta, sp) {
  stopifnot("theta and spillover fits must share the unit order" = identical(theta$units$id, sp$units$id))
  region <- sp$units$region
  n <- length(theta$inf)
  cov_mun <- sum(theta$inf * sp$B_inf) / n^2
  cov_reg <- sum(rowsum(theta$inf, region) * rowsum(sp$B_inf, region)) / n^2
  est <- tibble(quantity = c("theta", "B", "theta_minus_B"),
                est = c(theta$att, sp$B, theta$att - sp$B),
                inf = list(theta$inf, sp$B_inf, theta$inf - sp$B_inf)) |>
    mutate(se = map(inf, sp_se, region = region)) |> unnest_wider(se) |> select(-inf)
  list(est = est, cov_mun = cov_mun, cov_reg = cov_reg,
       cor_mun = cov_mun / (est$se_mun[1] * est$se_mun[2]),
       cor_reg = cov_reg / (est$se_reg[1] * est$se_reg[2]))
}

# ---- Propensity score diagnostics (form: "Assumption Violation/Model Non-Convergence") ----
# Fits the propensity score of each cell exactly as DRDID::drdid_panel 1.4.1 does
# (fastglm, method 3, weights normalized within the cell) and reports convergence, the
# largest score among comparison units, comparison units whose score is capped at
# 1 - 1e-6 ("probability 1"), and comparison units trimmed at DRDID's trim.level of 0.995.
# The score depends only on group membership, covariates and weights, never on the
# outcome, so the diagnostics hold for every simulated draw.
pw_ps_diagnostics <- function(data, gname, cells, control_rule, treated_rule = NULL,
                              xformla = ~lpop, weightsname = "pop2010", trim_level = 0.995) {
  d <- as_tibble(data) |> arrange(year, id)
  w <- d[[weightsname]] / mean(d[[weightsname]])
  mm <- model.matrix(xformla, data = d)
  rows <- split(seq_len(nrow(d)), d$year)
  units <- d[rows[[1]], ]
  units$G <- as.numeric(units[[gname]])
  units$G[is.na(units$G) | units$G == 0] <- Inf
  pmap(cells |> select(g, t, base), \(g, t, base) {
    cohort <- units$G == g
    treated <- if (is.null(treated_rule)) cohort else cohort & treated_rule(g, t, base, units)
    keep <- which(treated | (control_rule(g, t, base, units) & !cohort))
    re <- rows[[as.character(min(t, base))]][keep]
    D <- as.integer(treated[keep])
    iw <- w[re] / mean(w[re])
    fit <- suppressWarnings(DRDID:::fastglm_fit(mm[re, , drop = FALSE], D, stats::binomial(), iw, method = 3))
    ps <- fit$fitted.values
    tibble(g = g, t = t, base = base, n_treated = sum(D), n_control = sum(D == 0),
           converged = fit$converged, max_ps_control = max(ps[D == 0]),
           n_ps_one = sum(ps[D == 0] >= 1 - 1e-6), n_trimmed = sum(ps[D == 0] >= trim_level))
  }) |> list_rbind()
}
