# Step 4: noise-free checks of the spillover estimator and coverage simulations (i) and (ii).
# Real adoption and exposure structure of the design universe (cohorts, Census 2010
# population, health regions, exposure years); the outcome is SIMULATED. No hospital
# outcome data is read here.
# Criterion, scenarios, seeds and number of draws were fixed and pushed before any code of
# this step was written or run: logs/passo4_prerun.txt (commit c5db605).
# Usage (from the project root):
#   Rscript R/22_coverage_simulation_passo4.R checks
#       noise-free checks (item 3) and propensity score diagnostics (item 5)
#   Rscript R/22_coverage_simulation_passo4.R timing <draws per scenario> <workers>
#       times a few draws of every scenario; nothing is saved and no estimate is printed
#   Rscript R/22_coverage_simulation_passo4.R run <workers>
#       the two simulations; refuses to start unless every required check has closed

source("R/00_setup.R")
source("R/21_spillover.R")
suppressPackageStartupMessages(library(furrr))

draws_fixed <- 2000L
seeds <- c(i = 2026121201L, ii = 2026121202L)
seed_checks <- 2026121203L
args <- commandArgs(trailingOnly = TRUE)
mode <- if (length(args) >= 1) args[1] else "checks"
stopifnot("mode must be checks, timing or run" = mode %in% c("checks", "timing", "run"))

# ---- Design: universe, exposure and the deterministic parts of the outcome ----
u <- read_csv(file.path(paths$out, "design_universe_exposure.csv"),
              col_types = cols(mun6 = "c", region = "c", g = "i")) |>
  mutate(id = as.integer(mun6), lpop = log(pop2010), G_own = if_else(is.na(g), 0L, g),
         own = if_else(is.na(g), Inf, as.numeric(g)), H = other_first) |>
  arrange(id)
stopifnot("every municipality needs a health region" = !anyNA(u$region),
          "exposure years start in 2011" = min(u$H) >= 2011)
b <- sp_read_coefficients(file.path(paths$out, "design_spillover_discount_coefficients.csv"))
years <- 2008:2019
n <- nrow(u)
nk <- length(years)
sigma <- 0.06
truth_main <- -0.060

# Year-major panel: rows 1..n are 2008, the next n are 2009, and so on, so that an n x nk
# matrix maps onto it with as.numeric().
design <- tibble(id = rep(u$id, nk), year = rep(years, each = n), G_own = rep(u$G_own, nk),
                 own = rep(u$own, nk), H = rep(u$H, nk), lpop = rep(u$lpop, nk),
                 pop2010 = rep(u$pop2010, nk), region = rep(u$region, nk))
tau_e <- function(e) if_else(e >= 0, -0.04 - 0.01 * pmin(e, 3), 0)
trend_part <- 0.01 * (design$year - 2008) + 0.004 * (design$lpop - mean(u$lpop)) * (design$year - 2008)
tau_part <- if_else(design$G_own > 0, tau_e(design$year - design$G_own), 0)

# Spillover term for s = (s(0), ..., s(8)) under three hypotheses about municipalities that
# adopt a team of their own (before adoption the three coincide: s(t - h) from h on):
#   replace    the own team replaces the spillover: zero from the adoption year on
#              (indicator S_k of R/19_design_inputs_v3.R, which produced the b_k)
#   keep_base  the municipality keeps, after adoption, the spillover it had in the year before
#   continue   the spillover keeps evolving with k after adoption, and starts if the region's
#              first other team comes after the own adoption
spill_part <- function(s, hyp) {
  s_at <- function(k) {
    out <- numeric(length(k))
    ok <- is.finite(k) & k >= 0
    stopifnot("k above 8" = all(k[ok] <= 8))
    out[ok] <- s[k[ok] + 1]
    out
  }
  now <- s_at(design$year - design$H)
  if (hyp == "continue") return(now)
  post <- design$year >= design$own
  out <- if_else(post, 0, now)
  if (hyp == "keep_base") out[post] <- s_at((design$own - 1 - design$H)[post])
  out
}

# Contribution of the treated cohorts 2011-2016 to the main estimate when the outcome is the
# spillover term alone: population-weighted mean, over each cohort, of the change in the term
# between the base year g - 1 and t = g + e; cohorts weighted by population within each event
# year, then the mean of the three event years (the aggregation of pw_aggte_dynamic).
treated_part <- function(s, hyp) {
  S <- matrix(spill_part(s, hyp), n, nk)
  col <- \(year) year - min(years) + 1
  pop_g <- map_dbl(2011:2016, \(g) sum(u$pop2010[u$G_own == g]))
  map_dbl(1:3, \(e) {
    per_g <- map_dbl(2011:2016, \(g) {
      i <- u$G_own == g
      weighted.mean(S[i, col(g + e)] - S[i, col(g - 1)], u$pop2010[i])
    })
    sum(per_g * pop_g) / sum(pop_g)
  }) |> mean()
}

panel_with <- function(y) design |> mutate(y = y)

# ---- Item 3: noise-free checks ----
if (mode == "checks") {
  set.seed(seed_checks)
  fx <- rep(rnorm(n, 0, 0.3), nk)
  s_var <- -0.01 * (1:9)  # s(k) = -0.01 * (k + 1): a different value at every k
  w5 <- b$comparison[6:9] / sum(b$comparison[6:9])
  check <- function(item, quantity, estimate, target, required = TRUE) {
    tibble(item = item, quantity = quantity, estimate = estimate, target = target,
           diff = estimate - target, required = required)
  }

  # 3a. Known spillover s_var (replace), program effect tau(e), no noise.
  dat_a <- panel_with(fx + trend_part + tau_part + spill_part(s_var, "replace"))
  sp_a <- sp_estimate(dat_a, "y", b)
  k_cells <- sp_a$cells$k
  checks_a <- bind_rows(
    check("3a", str_c("s_hat(", 0:8, ")"), sp_a$s$att[1:9], s_var),
    check("3a", "s_hat(5+)", sp_a$s$att[10], sum(s_var[6:9] * w5)),
    check("3a", "largest |cell effect - s(k)| over the 44 cells",
          max(abs(sp_a$cells$att - s_var[k_cells + 1])), 0),
    check("3a", "B_hat by bands minus B_hat year by year",
          sum(b$comparison[1:5] * sp_a$s$att[1:5]) + sum(b$comparison[6:9]) * sp_a$s$att[10], sp_a$B),
    check("3a", "B_hat", sp_a$B, sum(b$comparison * s_var)),
    check("3a", "pre-exposure trend statistic", sp_a$trend, 0))

  # 3b. Known spillover s_var, NO program effect, no noise: shift of the main estimate.
  th_replace <- me_estimate(panel_with(fx + trend_part + spill_part(s_var, "replace")), "y")
  th_keep <- me_estimate(panel_with(fx + trend_part + spill_part(s_var, "keep_base")), "y")
  th_continue <- me_estimate(panel_with(fx + trend_part + spill_part(s_var, "continue")), "y")
  checks_b <- bind_rows(
    check("3b", "sum of both columns, hypothesis replace: theta_hat", th_replace$att, sum(b$total * s_var)),
    check("3b", "treated part under replace equals the cohort column",
          treated_part(s_var, "replace"), sum(b$cohort * s_var)),
    check("3b", "controls column, hypothesis keep_base: theta_hat", th_keep$att, sum(b$comparison * s_var)),
    check("3b", "controls column, hypothesis continue: theta_hat", th_continue$att, sum(b$comparison * s_var),
          required = FALSE),
    check("3b", "continue: theta_hat minus controls column equals the treated part",
          th_continue$att - sum(b$comparison * s_var), treated_part(s_var, "continue")))

  # 3c. Data-generating process of simulation (ii): tau(e) and constant spillover s (replace).
  truth_ii <- function(s) truth_main + s * sum(b$cohort)
  checks_c <- map(c(0, -0.02), \(s) {
    dat <- panel_with(fx + trend_part + tau_part + spill_part(rep(s, 9), "replace"))
    th <- me_estimate(dat, "y")
    sp <- sp_estimate(dat, "y", b, trend = FALSE)
    lab <- str_c("s = ", s)
    bind_rows(
      check("3c", str_c(lab, ": theta_hat"), th$att, truth_main + s * sum(b$total)),
      check("3c", str_c(lab, ": B_hat"), sp$B, s * sum(b$comparison)),
      check("3c", str_c(lab, ": theta_hat - B_hat"), th$att - sp$B, truth_ii(s)),
      # The pre-run record wrote the value with 15 decimals: informational, not machine rounding.
      check("3c", str_c(lab, ": theta_hat - B_hat against the value written in the pre-run record"),
            th$att - sp$B, if (s == 0) -0.060 else -0.052901564993719, required = FALSE))
  }) |> list_rbind()

  # What theta_hat - B_hat targets, set against the effect of the own team in potential
  # outcomes, in the process of (ii) with s = -0.02: without a team of its own, a treated
  # municipality would receive s in every year from h on, so Y(0) includes s * 1{h <= t};
  # with it, the spillover stops (replace). Shares are population-weighted and aggregated
  # as the estimator aggregates the cells.
  share_base <- -sum(b$cohort)
  share_t <- share_base + treated_part(rep(1, 9), "continue")
  contrast <- tibble(s = -0.02, target_theta_minus_B = truth_ii(-0.02),
                     att_potential_outcomes = truth_main - (-0.02) * share_t,
                     share_exposed_in_base = share_base, share_exposed_in_t = share_t) |>
    mutate(difference = target_theta_minus_B - att_potential_outcomes)
  checks <- bind_rows(checks_a, checks_b, checks_c) |>
    mutate(closes = abs(diff) < 1e-12)
  write_csv(checks, file.path(paths$out, "passo4_noise_free_checks.csv"))
  write_csv(contrast, file.path(paths$out, "passo4_target_contrast.csv"))
  print(checks |> mutate(across(c(estimate, target), \(x) signif(x, 8))), n = 50, width = Inf)
  print(contrast, width = Inf)

  # Sample of the spillover analysis, against section 4.3 of step 3.
  cells <- sp_a$cells |> select(h = g, t, k, n_exposed = n_treated, n_clean = n_control,
                                neff_exposed = neff_treated, neff_clean = neff_control, share_in_k)
  write_csv(cells, file.path(paths$out, "passo4_spillover_cells.csv"))
  cells |> group_by(k) |> summarise(cells = n(), exposed = sum(n_exposed), .groups = "drop") |> print()
  cells |> distinct(t, n_clean) |> arrange(t) |> print()
  sp_a$trend_cells |> distinct(g, n_treated, n_control) |> print()
  cells |> filter(h %in% c(2016, 2018)) |> print(width = Inf)

  # Item 5: propensity score of every cell (main 18, spillover 44, trend 15).
  ps <- bind_rows(
    pw_ps_diagnostics(design, "G_own", me_cells, \(g, t, base, units) units$G > t + 1) |>
      mutate(analysis = "main estimand"),
    pw_ps_diagnostics(design, "H", sp_cells, sp_rule_clean, sp_rule_exposed) |>
      mutate(analysis = "spillover"),
    pw_ps_diagnostics(design, "H", sp_trend_cells, sp_rule_trend_clean, sp_rule_trend_exposed) |>
      mutate(analysis = "pre-exposure trend")) |>
    relocate(analysis)
  write_csv(ps, file.path(paths$out, "passo4_ps_diagnostics.csv"))
  ps |> group_by(analysis) |>
    summarise(cells = n(), not_converged = sum(!converged), cells_with_ps_one = sum(n_ps_one > 0),
              cells_with_trimming = sum(n_trimmed > 0), max_ps_control = max(max_ps_control),
              min_treated = min(n_treated), min_control = min(n_control), .groups = "drop") |>
    print(width = Inf)
  cat("Required checks that do not close:", sum(checks$required & !checks$closes), "\n")
  quit(save = "no")
}

# ---- Simulations ----
scenarios <- tribble(
  ~sim, ~scenario, ~shape, ~lambda, ~s,
  "i", "i1", 1L, 0.1, 0,
  "i", "i2", 1L, 0.3, 0,
  "i", "i3", 1L, 0.5, 0,
  "i", "i4", 5L, 0.1, 0,
  "i", "i5", 5L, 0.3, 0,
  "i", "i6", 5L, 0.5, 0,
  "ii", "ii1", 1L, 0, 0,
  "ii", "ii2", 1L, 0, -0.02,
  "ii", "ii3", 5L, 0, 0,
  "ii", "ii4", 5L, 0, -0.02,
  "ii", "ii5", 1L, 0.1, -0.02,
  "ii", "ii6", 1L, 0.3, -0.02,
  "ii", "ii7", 1L, 0.5, -0.02,
  "ii", "ii8", 5L, 0.1, -0.02,
  "ii", "ii9", 5L, 0.3, -0.02,
  "ii", "ii10", 5L, 0.5, -0.02) |>
  mutate(truth = if_else(sim == "i", truth_main, truth_main + s * sum(b$cohort)))

regions <- sort(unique(u$region))
reg_index <- match(u$region, regions)
spill_indicator <- spill_part(rep(1, 9), "replace")

# AR(1) within rows of a matrix of unit-variance innovations (stationary, unit variance).
ar1 <- function(z, rho) {
  for (j in seq_len(ncol(z))[-1]) z[, j] <- rho * z[, j - 1] + sqrt(1 - rho^2) * z[, j]
  z
}

# Municipal noise, shapes 1 and 5 of R/20_coverage_simulation.R (unit variance at the median
# population), plus the regional component: normal, variance lambda (in units of sigma^2),
# independent across years on shape 1 and AR(1) of 0.5 across years on shape 5.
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

# One draw: simulated panel and the fit of the scenario. Draws order: unit effects, municipal
# noise, regional component. Warnings are counted, errors are recorded, nothing is retried.
one_draw <- function(sim, shape, lambda, s) {
  fx <- rnorm(n, 0, 0.3)
  eps <- sigma * draw_noise(shape, lambda)
  dat <- panel_with(rep(fx, nk) + trend_part + tau_part + s * spill_indicator + as.numeric(eps))
  n_warn <- 0L
  fit <- tryCatch(withCallingHandlers({
    th <- me_estimate(dat, "y")
    if (sim == "i") {
      se <- sp_se(th$inf, th$units$region)
      tibble(est = th$att, se_mun = se[["se_mun"]], se_reg = se[["se_reg"]])
    } else {
      sp <- sp_estimate(dat, "y", b, trend = FALSE)
      dd <- sp_discounted(th, sp)
      e <- dd$est
      tibble(est = e$est[3], se_mun = e$se_mun[3], se_reg = e$se_reg[3],
             theta = e$est[1], se_theta_mun = e$se_mun[1], se_theta_reg = e$se_reg[1],
             B = e$est[2], se_B_mun = e$se_mun[2], se_B_reg = e$se_reg[2],
             cov_mun = dd$cov_mun, cov_reg = dd$cov_reg)
    }
  }, warning = \(w) {
    n_warn <<- n_warn + 1L
    invokeRestart("muffleWarning")
  }), error = \(e) tibble(error = conditionMessage(e)))
  fit |> mutate(n_warnings = n_warn)
}

run_sim <- function(which_sim, n_draws, workers, seed) {
  grid <- scenarios |> filter(sim == which_sim) |> select(sim, scenario, shape, lambda, s) |>
    expand_grid(draw = seq_len(n_draws))
  plan(multisession, workers = workers)
  on.exit(plan(sequential))
  started <- Sys.time()
  out <- future_pmap(grid |> select(sim, shape, lambda, s), one_draw,
                     .options = furrr_options(seed = seed, packages = "tidyverse")) |> list_rbind()
  list(draws = bind_cols(grid |> select(scenario, draw), out), started = started, finished = Sys.time())
}

if (mode == "timing") {
  n_try <- as.integer(args[2])
  workers <- as.integer(args[3])
  elapsed <- map_dbl(c("i", "ii"), \(w) {
    r <- run_sim(w, n_try, workers, seed = 1L)
    as.numeric(difftime(r$finished, r$started, units = "secs"))
  })
  per_draw <- elapsed / (c(6, 10) * n_try)
  total <- sum(per_draw * c(6, 10) * draws_fixed)
  cat("Timing run with ", workers, " workers: ", n_try, " draws per scenario.\n",
      "Seconds per draw (wall time, parallel): (i) ", round(per_draw[1], 3), "; (ii) ", round(per_draw[2], 3), "\n",
      "Estimated total for 2,000 draws per scenario: ", round(total / 60), " minutes. Nothing saved.\n", sep = "")
  quit(save = "no")
}

# ---- Run: only after every required noise-free check has closed ----
workers <- if (length(args) >= 2) as.integer(args[2]) else 16L
checks <- read_csv(file.path(paths$out, "passo4_noise_free_checks.csv"), show_col_types = FALSE)
stopifnot("run the checks first; every required check must close" = all(checks$closes[checks$required]))

res_i <- run_sim("i", draws_fixed, workers, seeds[["i"]])
write_csv(res_i$draws, file.path(paths$out, "passo4_sim_i_draws.csv"))
res_ii <- run_sim("ii", draws_fixed, workers, seeds[["ii"]])
write_csv(res_ii$draws, file.path(paths$out, "passo4_sim_ii_draws.csv"))

# ---- Summary, by scenario and by standard error ----
z <- qnorm(0.975)
# Smallest multiplier with two-sided coverage of at least 95% and the lower limit above the
# true value in at most 2.5% of the draws (no floor of 1.96 here).
min_multiplier <- function(tstat) {
  m <- length(tstat)
  max(sort(abs(tstat))[ceiling(0.95 * m)], sort(tstat)[m - floor(0.025 * m)])
}
draws <- bind_rows(res_i$draws, res_ii$draws) |>
  left_join(scenarios |> select(scenario, sim, truth), by = "scenario") |>
  mutate(se_max = pmax(se_mun, se_reg))
failed <- draws |> filter(is.na(est)) |> count(scenario, name = "failed_draws")
summ <- draws |> filter(!is.na(est)) |>
  pivot_longer(c(se_mun, se_reg, se_max), names_to = "se_type", values_to = "se") |>
  mutate(err = est - truth, tstat = err / se) |>
  group_by(sim, scenario, se_type) |>
  summarise(n_draws = n(), truth = first(truth), bias = mean(err), sd_estimates = sd(est),
            mean_se = mean(se), coverage = mean(abs(tstat) <= z), lower_above_truth = mean(tstat > z),
            upper_below_truth = mean(tstat < -z), min_multiplier = min_multiplier(tstat),
            n_B_positive = if (first(sim) == "ii") sum(B > 0) else NA_integer_,
            n_warnings = sum(n_warnings), .groups = "drop") |>
  mutate(se_ratio = mean_se / sd_estimates, mcse_bias = sd_estimates / sqrt(n_draws),
         mcse_coverage = sqrt(coverage * (1 - coverage) / n_draws),
         passes = if_else(se_type == "se_max", coverage >= 0.93 & lower_above_truth <= 0.035, NA)) |>
  left_join(failed, by = "scenario") |>
  mutate(failed_draws = replace_na(failed_draws, 0L)) |>
  arrange(match(scenario, scenarios$scenario), match(se_type, c("se_mun", "se_reg", "se_max")))
write_csv(summ, file.path(paths$out, "passo4_coverage_summary.csv"))
fmt_time <- \(x) format(x, "%Y-%m-%d %H:%M:%S")
write_csv(tibble(sim = c("i", "ii"), seed = unname(seeds), draws_per_scenario = draws_fixed,
                 scenarios = c(6L, 10L), workers = workers,
                 started = c(fmt_time(res_i$started), fmt_time(res_ii$started)),
                 finished = c(fmt_time(res_i$finished), fmt_time(res_ii$finished)),
                 r = as.character(getRversion()), drdid = as.character(packageVersion("DRDID")),
                 furrr = as.character(packageVersion("furrr"))),
          file.path(paths$out, "passo4_simulation_meta.csv"))
print(summ |> select(scenario, se_type, n_draws, bias, se_ratio, coverage, lower_above_truth,
                     upper_below_truth, min_multiplier, n_B_positive, passes), n = 60, width = Inf)
