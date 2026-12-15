# Step 4b: noise-free check of the complete discount and coverage simulations of
# theta_hat - D_hat (16 scenarios) and of theta_hat - B_hat (6 new scenarios).
# Real adoption and exposure structure of the design universe; the outcome is SIMULATED.
# No hospital outcome data is read here.
# Decisions, criterion, scenarios, seeds and number of draws were fixed and pushed before any
# code of this step was written or run: logs/passo4b_prerun.txt (commit 5723a20).
# The data-generating process is that of R/22_coverage_simulation_passo4.R, copied here
# line for line (R/22 runs on sourcing, so it cannot be sourced), in the same order of random
# draws, so that block A reproduces the published draws of step 4.
# Usage (from the project root):
#   Rscript R/24_coverage_simulation_passo4b.R checks
#       noise-free check of item 4
#   Rscript R/24_coverage_simulation_passo4b.R timing <draws per scenario> <workers>
#       times a few draws of every scenario with another seed; nothing is saved or printed
#   Rscript R/24_coverage_simulation_passo4b.R run <workers>
#       blocks A and B; refuses to start unless the check of item 4 has closed, and stops
#       before any summary if block A does not reproduce the published draws

source("R/00_setup.R")
source("R/23_discount_complete.R")
suppressPackageStartupMessages(library(furrr))

draws_fixed <- 2000L
seeds <- c(A = 2026121202L, B = 2026121204L)
seed_checks <- 2026121205L
seed_timing <- 1L
args <- commandArgs(trailingOnly = TRUE)
mode <- if (length(args) >= 1) args[1] else "checks"
stopifnot("mode must be checks, timing or run" = mode %in% c("checks", "timing", "run"))

# ---- Design: universe, exposure and the deterministic parts of the outcome (as in R/22) ----
u <- read_csv(file.path(paths$out, "design_universe_exposure.csv"),
              col_types = cols(mun6 = "c", region = "c", g = "i")) |>
  mutate(id = as.integer(mun6), lpop = log(pop2010), G_own = if_else(is.na(g), 0L, g),
         own = if_else(is.na(g), Inf, as.numeric(g)), H = other_first) |>
  arrange(id)
stopifnot("every municipality needs a health region" = !anyNA(u$region),
          "exposure years start in 2011" = min(u$H) >= 2011)
b <- sp_read_coefficients(file.path(paths$out, "design_spillover_discount_coefficients.csv"))
cf <- dc_read_coefficients(file.path(paths$out, "passo4b_discount_coefficients.csv"))
stopifnot("coefficient file must match R/23" =
            isTRUE(all.equal(cf, dc_coefficients(u, b), tolerance = 1e-14, check.attributes = FALSE)))
d <- cf$d
years <- 2008:2019
n <- nrow(u)
nk <- length(years)
sigma <- 0.06
truth_main <- -0.060

design <- tibble(id = rep(u$id, nk), year = rep(years, each = n), G_own = rep(u$G_own, nk),
                 own = rep(u$own, nk), H = rep(u$H, nk), lpop = rep(u$lpop, nk),
                 pop2010 = rep(u$pop2010, nk), region = rep(u$region, nk))
tau_e <- function(e) if_else(e >= 0, -0.04 - 0.01 * pmin(e, 3), 0)
trend_part <- 0.01 * (design$year - 2008) + 0.004 * (design$lpop - mean(u$lpop)) * (design$year - 2008)
tau_part <- if_else(design$G_own > 0, tau_e(design$year - design$G_own), 0)

# s(k) at k = t - h, zero where k is not finite or negative (as in R/22).
s_at <- function(s, k) {
  out <- numeric(length(k))
  ok <- is.finite(k) & k >= 0
  stopifnot("k above 8" = all(k[ok] <= 8))
  out[ok] <- s[k[ok] + 1]
  out
}

# Spillover term under the three hypotheses of R/22 (replace, keep_base, continue).
spill_part <- function(s, hyp) {
  now <- s_at(s, design$year - design$H)
  if (hyp == "continue") return(now)
  post <- design$year >= design$own
  out <- if_else(post, 0, now)
  if (hyp == "keep_base") out[post] <- s_at(s, (design$own - 1 - design$H)[post])
  out
}

panel_with <- function(y) design |> mutate(y = y)

# ---- Item 4: noise-free check ----
if (mode == "checks") {
  set.seed(seed_checks)
  fx <- rep(rnorm(n, 0, 0.3), nk)
  s_var <- -0.01 * (1:9)  # s(k) = -0.01 * (k + 1)
  base_y <- fx + trend_part

  # Effect of the own team in potential outcomes, computed straight from the process:
  # Y(1) is the outcome of the hypothesis (program effect tau(e) and the spillover term of the
  # hypothesis); Y(0) is the same municipality without a team of its own, receiving s(t - h)
  # whenever h <= t. Mean of Y(1) - Y(0) over the cohorts 2011-2016 at t = g + e, weighted by
  # population within each event year e, then the mean of e = 1, 2, 3 (the aggregation of
  # pw_aggte_dynamic).
  y0 <- base_y + s_at(s_var, design$year - design$H)
  treated <- design$G_own >= 2011 & design$G_own <= 2016
  po_effect <- function(y1) {
    map_dbl(1:3, \(e) {
      i <- treated & design$year == design$G_own + e
      weighted.mean((y1 - y0)[i], design$pop2010[i])
    }) |> mean()
  }
  # Parts of the same aggregate, for the table of the data-generating process.
  po_part <- function(x) po_effect(x + y0)

  checks <- map(c("replace", "keep_base", "continue"), \(hyp) {
    spill <- spill_part(s_var, hyp)
    y1 <- base_y + tau_part + spill
    dat <- panel_with(y1)
    th <- me_estimate(dat, "y")
    sp <- sp_estimate(dat, "y", b, trend = FALSE)
    dd <- dc_discounted(th, sp, d)
    tibble(hypothesis = hyp,
           theta_hat = th$att, B_hat = sp$B, D_hat = dd$est$est[2],
           theta_minus_D_hat = dd$est$est[3],
           po_effect = po_effect(y1),
           diff = theta_minus_D_hat - po_effect,
           # Components of the potential-outcome effect (each the same aggregate of one term).
           po_tau = po_part(tau_part),
           po_spill_with_team = po_part(spill),
           po_spill_without_team = -po_part(s_at(s_var, design$year - design$H)),
           sum_a_s = sum(cf$a * s_var),
           # Informational: the parts of the estimator against their known values.
           max_abs_s_hat_minus_s = max(abs(sp$s$att[1:9] - s_var)),
           D_hat_minus_sum_d_s = dd$est$est[2] - sum(d * s_var),
           B_hat_minus_sum_b_s = sp$B - sum(b$comparison * s_var))
  }) |> list_rbind() |>
    mutate(closes = abs(diff) < 1e-12)

  # Informational, not required by the prompt: the registered true value of theta_hat - D_hat
  # in the process of the simulations (replace, constant s = -0.02).
  dat_c <- panel_with(base_y + tau_part + spill_part(rep(-0.02, 9), "replace"))
  th_c <- me_estimate(dat_c, "y")
  dd_c <- dc_discounted(th_c, sp_estimate(dat_c, "y", b, trend = FALSE), d)
  truth_c <- tibble(s = -0.02, theta_minus_D_hat = dd_c$est$est[3],
                    formula = truth_main - (-0.02) * sum(cf$a),
                    registered = -0.0471542958) |>
    mutate(diff_formula = theta_minus_D_hat - formula, diff_registered = theta_minus_D_hat - registered)

  write_csv(checks, file.path(paths$out, "passo4b_noise_free_checks.csv"))
  write_csv(truth_c, file.path(paths$out, "passo4b_truth_check.csv"))
  print(checks |> select(hypothesis, theta_hat, B_hat, D_hat, theta_minus_D_hat, po_effect, diff, closes),
        width = Inf, digits = 12)
  print(checks |> select(hypothesis, po_tau, po_spill_with_team, po_spill_without_team, sum_a_s,
                         max_abs_s_hat_minus_s, D_hat_minus_sum_d_s, B_hat_minus_sum_b_s),
        width = Inf, digits = 12)
  print(truth_c, width = Inf, digits = 12)
  cat("Hypotheses that do not close at machine rounding:", sum(!checks$closes), "\n")
  quit(save = "no")
}

# ---- Simulations ----
truth_D <- function(s) truth_main - s * sum(cf$a)
truth_B <- function(s) truth_main + s * sum(b$cohort)
scenarios <- tribble(
  ~block, ~scenario, ~shape, ~lambda, ~s,
  "A", "ii1", 1L, 0, 0,
  "A", "ii2", 1L, 0, -0.02,
  "A", "ii3", 5L, 0, 0,
  "A", "ii4", 5L, 0, -0.02,
  "A", "ii5", 1L, 0.1, -0.02,
  "A", "ii6", 1L, 0.3, -0.02,
  "A", "ii7", 1L, 0.5, -0.02,
  "A", "ii8", 5L, 0.1, -0.02,
  "A", "ii9", 5L, 0.3, -0.02,
  "A", "ii10", 5L, 0.5, -0.02,
  "B", "ii11", 1L, 0.1, 0,
  "B", "ii12", 1L, 0.3, 0,
  "B", "ii13", 1L, 0.5, 0,
  "B", "ii14", 5L, 0.1, 0,
  "B", "ii15", 5L, 0.3, 0,
  "B", "ii16", 5L, 0.5, 0) |>
  mutate(truth_tmb = truth_B(s), truth_tmd = truth_D(s))

regions <- sort(unique(u$region))
reg_index <- match(u$region, regions)
spill_indicator <- spill_part(rep(1, 9), "replace")

# AR(1) within rows of a matrix of unit-variance innovations (as in R/22).
ar1 <- function(z, rho) {
  for (j in seq_len(ncol(z))[-1]) z[, j] <- rho * z[, j - 1] + sqrt(1 - rho^2) * z[, j]
  z
}

# Municipal noise of shapes 1 and 5 plus the regional component (as in R/22).
draw_noise <- function(shape, lambda) {
  municipal <- if (shape == 1L) {
    matrix(rnorm(n * nk), n, nk)
  } else {
    ar1(matrix(rt(n * nk, df = 3) / sqrt(3), n, nk), 0.5) * sqrt(median(u$pop2010) / u$pop2010)
  }
  if (lambda == 0) return(municipal)
  z <- matrix(rnorm(length(regions) * nk), length(regions), nk)
  if (shape == 5L) z <- ar1(z, 0.5)
  municipal + sqrt(lambda) * z[reg_index, ]
}

# One draw: the simulated panel of R/22 (same draws in the same order: unit effects, municipal
# noise, regional component) and both discounted estimates from the same fits. Columns:
# tmb = theta_hat - B_hat, tmd = theta_hat - D_hat. Warnings are counted, errors recorded,
# nothing is retried.
one_draw <- function(shape, lambda, s) {
  fx <- rnorm(n, 0, 0.3)
  eps <- sigma * draw_noise(shape, lambda)
  dat <- panel_with(rep(fx, nk) + trend_part + tau_part + s * spill_indicator + as.numeric(eps))
  n_warn <- 0L
  fit <- tryCatch(withCallingHandlers({
    th <- me_estimate(dat, "y")
    sp <- sp_estimate(dat, "y", b, trend = FALSE)
    eb <- sp_discounted(th, sp)
    ed <- dc_discounted(th, sp, d)
    tibble(est_tmb = eb$est$est[3], se_tmb_mun = eb$est$se_mun[3], se_tmb_reg = eb$est$se_reg[3],
           est_tmd = ed$est$est[3], se_tmd_mun = ed$est$se_mun[3], se_tmd_reg = ed$est$se_reg[3],
           theta = eb$est$est[1], se_theta_mun = eb$est$se_mun[1], se_theta_reg = eb$est$se_reg[1],
           B = eb$est$est[2], se_B_mun = eb$est$se_mun[2], se_B_reg = eb$est$se_reg[2],
           D = ed$est$est[2], se_D_mun = ed$est$se_mun[2], se_D_reg = ed$est$se_reg[2],
           cov_B_mun = eb$cov_mun, cov_B_reg = eb$cov_reg,
           cov_D_mun = ed$cov_mun, cov_D_reg = ed$cov_reg,
           cor_D_mun = ed$cor_mun, cor_D_reg = ed$cor_reg)
  }, warning = \(w) {
    n_warn <<- n_warn + 1L
    invokeRestart("muffleWarning")
  }), error = \(e) tibble(error = conditionMessage(e)))
  fit |> mutate(n_warnings = n_warn)
}

run_block <- function(which_block, n_draws, workers, seed) {
  grid <- scenarios |> filter(block == which_block) |> select(scenario, shape, lambda, s) |>
    expand_grid(draw = seq_len(n_draws))
  plan(multisession, workers = workers)
  on.exit(plan(sequential))
  started <- Sys.time()
  out <- future_pmap(grid |> select(shape, lambda, s), one_draw,
                     .options = furrr_options(seed = seed, packages = "tidyverse")) |> list_rbind()
  list(draws = bind_cols(grid |> select(scenario, draw), out), started = started, finished = Sys.time())
}

if (mode == "timing") {
  n_try <- as.integer(args[2])
  workers <- as.integer(args[3])
  elapsed <- map_dbl(c("A", "B"), \(w) {
    r <- run_block(w, n_try, workers, seed = seed_timing)
    as.numeric(difftime(r$finished, r$started, units = "secs"))
  })
  n_sc <- c(10, 6)
  per_draw <- elapsed / (n_sc * n_try)
  total <- sum(per_draw * n_sc * draws_fixed)
  cat("Timing run with ", workers, " workers and seed ", seed_timing, ": ", n_try, " draws per scenario.\n",
      "Seconds per draw (wall time, parallel): block A ", round(per_draw[1], 3), "; block B ",
      round(per_draw[2], 3), "\n",
      "Estimated total for 2,000 draws per scenario: ", round(total / 60), " minutes. Nothing saved.\n", sep = "")
  quit(save = "no")
}

# ---- Run: only after the check of item 4 has closed ----
workers <- if (length(args) >= 2) as.integer(args[2]) else 16L
stopifnot("at least 16 workers" = workers >= 16)
checks <- read_csv(file.path(paths$out, "passo4b_noise_free_checks.csv"), show_col_types = FALSE)
stopifnot("run the check of item 4 first; it must close in the three hypotheses" =
            nrow(checks) == 3 && all(checks$closes))
fmt_time <- \(x) format(x, "%Y-%m-%d %H:%M:%S")

# Block A, then its comparison with the published draws of step 4, before any summary.
res_A <- run_block("A", draws_fixed, workers, seeds[["A"]])
write_csv(res_A$draws, file.path(paths$out, "passo4b_sim_A_draws.csv"))
published <- read_csv(file.path(paths$out, "passo4_sim_ii_draws.csv"), show_col_types = FALSE)
cmp <- res_A$draws |>
  full_join(published |> select(scenario, draw, est, se_mun, se_reg), by = c("scenario", "draw"))
repro <- tibble(column = c("est", "se_mun", "se_reg"),
                new = c("est_tmb", "se_tmb_mun", "se_tmb_reg")) |>
  mutate(n_draws = nrow(cmp),
         n_missing = map2_int(column, new, \(x, y) sum(is.na(cmp[[x]]) | is.na(cmp[[y]]))),
         max_abs_diff = map2_dbl(column, new, \(x, y) max(abs(cmp[[x]] - cmp[[y]]))))
write_csv(repro, file.path(paths$out, "passo4b_block_A_reproduction.csv"))
print(repro, width = Inf)
if (nrow(cmp) != 20000 || any(repro$n_missing > 0) || any(repro$max_abs_diff > 1e-10)) {
  stop("block A does not reproduce the published draws of step 4; no summary is computed")
}
cat("Block A reproduces the published draws (largest difference ", format(max(repro$max_abs_diff)),
    "). Running block B.\n", sep = "")

res_B <- run_block("B", draws_fixed, workers, seeds[["B"]])
write_csv(res_B$draws, file.path(paths$out, "passo4b_sim_B_draws.csv"))
write_csv(tibble(block = c("A", "B"), seed = unname(seeds), draws_per_scenario = draws_fixed,
                 scenarios = c(10L, 6L), workers = workers,
                 started = c(fmt_time(res_A$started), fmt_time(res_B$started)),
                 finished = c(fmt_time(res_A$finished), fmt_time(res_B$finished)),
                 r = as.character(getRversion()), drdid = as.character(packageVersion("DRDID")),
                 furrr = as.character(packageVersion("furrr"))),
          file.path(paths$out, "passo4b_simulation_meta.csv"))

# ---- Summary, by quantity, scenario and standard error ----
z <- qnorm(0.975)
# Smallest multiplier with two-sided coverage of at least 95% and the lower limit above the
# true value in at most 2.5% of the draws (no floor of 1.96), as in R/22.
min_multiplier <- function(tstat) {
  m <- length(tstat)
  max(sort(abs(tstat))[ceiling(0.95 * m)], sort(tstat)[m - floor(0.025 * m)])
}
draws <- bind_rows(res_A$draws, res_B$draws) |>
  left_join(scenarios |> select(scenario, block, truth_tmb, truth_tmd), by = "scenario")
failed <- draws |> filter(is.na(est_tmd)) |> count(scenario, name = "failed_draws")
# theta_hat - D_hat in the 16 scenarios; theta_hat - B_hat in the six new ones only (for
# ii1 to ii10 the published result of step 4 stands).
long <- bind_rows(
  draws |> transmute(quantity = "theta_minus_D", scenario, est = est_tmd, se_mun = se_tmd_mun,
                     se_reg = se_tmd_reg, truth = truth_tmd, B, D, cor_D_mun, cor_D_reg, n_warnings),
  draws |> filter(block == "B") |>
    transmute(quantity = "theta_minus_B", scenario, est = est_tmb, se_mun = se_tmb_mun,
              se_reg = se_tmb_reg, truth = truth_tmb, B, D, cor_D_mun, cor_D_reg, n_warnings)) |>
  filter(!is.na(est)) |>
  mutate(se_max = pmax(se_mun, se_reg))
summ <- long |>
  pivot_longer(c(se_mun, se_reg, se_max), names_to = "se_type", values_to = "se") |>
  mutate(err = est - truth, tstat = err / se) |>
  group_by(quantity, scenario, se_type) |>
  summarise(n_draws = n(), truth = first(truth), bias = mean(err), sd_estimates = sd(est),
            mean_se = mean(se), coverage = mean(abs(tstat) <= z), lower_above_truth = mean(tstat > z),
            upper_below_truth = mean(tstat < -z), min_multiplier = min_multiplier(tstat),
            n_D_positive = sum(D > 0), n_B_positive = sum(B > 0),
            mean_cor_theta_D_mun = mean(cor_D_mun), mean_cor_theta_D_reg = mean(cor_D_reg),
            n_warnings = sum(n_warnings), .groups = "drop") |>
  mutate(se_ratio = mean_se / sd_estimates, mcse_bias = sd_estimates / sqrt(n_draws),
         mcse_coverage = sqrt(coverage * (1 - coverage) / n_draws),
         passes = if_else(se_type == "se_max", coverage >= 0.93 & lower_above_truth <= 0.035, NA)) |>
  left_join(failed, by = "scenario") |>
  mutate(failed_draws = replace_na(failed_draws, 0L)) |>
  arrange(desc(quantity), match(scenario, scenarios$scenario), match(se_type, c("se_mun", "se_reg", "se_max")))
write_csv(summ, file.path(paths$out, "passo4b_coverage_summary.csv"))
print(summ |> select(quantity, scenario, se_type, n_draws, bias, se_ratio, coverage, lower_above_truth,
                     upper_below_truth, min_multiplier, passes), n = 100, width = Inf)
print(summ |> filter(se_type == "se_max") |>
        select(quantity, scenario, n_D_positive, n_B_positive, mean_cor_theta_D_mun, mean_cor_theta_D_reg,
               n_warnings, failed_draws), n = 30, width = Inf)
