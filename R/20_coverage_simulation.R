# Coverage of the analytical 95% interval of the main estimand, by simulation.
# Real adoption structure of the design universe (cohorts, Census 2010 population as
# weight and covariate, health regions); the outcome is SIMULATED. No hospital outcome
# data is read here.
# Criterion fixed before the run (passo3_fixacao_definicoes.md, section 10): coverage
# below 93% in any scenario, with the standard error clustered by municipality, moves
# the inference to the bootstrap.
# Usage: Rscript R/20_coverage_simulation.R [draws per scenario] [workers]
#   With a number of draws other than `draws_fixed` the script only times the fits:
#   nothing is saved and no estimate is printed.

source("R/00_setup.R")
source("R/17_pairwise_did.R")
suppressPackageStartupMessages(library(furrr))

draws_fixed <- 2000L
seed <- 20261212L
args <- commandArgs(trailingOnly = TRUE)
n_draws <- if (length(args) >= 1) as.integer(args[1]) else draws_fixed
workers <- if (length(args) >= 2) as.integer(args[2]) else 10L

u <- read_csv(file.path(paths$out, "design_universe_exposure.csv"),
              col_types = cols(mun6 = "c", region = "c", g = "i")) |>
  mutate(id = as.integer(mun6), lpop = log(pop2010), G_true = if_else(is.na(g), 0L, g)) |>
  arrange(id)
stopifnot("every municipality needs a health region" = !anyNA(u$region))
years <- 2008:2019
# Main estimand: cohorts 2011-2016, event years 1 to 3, base period g - 1, comparison
# units that do not adopt until t + 1, population weights, log population as covariate.
cells <- expand_grid(g = 2011:2016, e = 1:3) |> mutate(t = g + e, base = g - 1)
true_effect <- function(e) if_else(e >= 0, -0.04 - 0.01 * pmin(e, 3), 0)
truth <- mean(true_effect(1:3))
sigma <- 0.06
scenarios <- c("iid", "het", "ar1", "heavy", "het_ar1_heavy")

# AR(1) within unit from a units x years matrix of unit-variance innovations.
ar1 <- function(z, rho) {
  for (j in seq_len(ncol(z))[-1]) z[, j] <- rho * z[, j - 1] + sqrt(1 - rho^2) * z[, j]
  z
}

# Noise shapes (units x years). The effect is homogeneous within event time, so the
# estimation error and the influence function are linear in the noise: coverage depends
# on the shape of the noise, not on its scale.
#   iid            independent, homoskedastic, normal
#   het            variance inversely proportional to population
#   ar1            serial correlation of 0.5 within municipality
#   heavy          Student t with 3 degrees of freedom
#   het_ar1_heavy  the three together
draw_noise <- function(scenario, n, k, pop) {
  normal <- function() matrix(rnorm(n * k), n, k)
  t3 <- function() matrix(rt(n * k, df = 3) / sqrt(3), n, k)
  switch(scenario,
         iid = normal(),
         het = normal() * sqrt(median(pop) / pop),
         ar1 = ar1(normal(), 0.5),
         heavy = t3(),
         het_ar1_heavy = ar1(t3(), 0.5) * sqrt(median(pop) / pop))
}

# One simulated panel and one fit: unit effect, common trend, a trend that depends on
# log population, the known effect and the noise of the scenario.
one_draw <- function(scenario) {
  n <- nrow(u)
  k <- length(years)
  eps <- sigma * draw_noise(scenario, n, k, u$pop2010)
  dat <- tibble(id = rep(u$id, k), year = rep(years, each = n), G_true = rep(u$G_true, k),
                lpop = rep(u$lpop, k), pop2010 = rep(u$pop2010, k), region = rep(u$region, k)) |>
    mutate(e = if_else(G_true > 0L, year - G_true, -99L),
           y = rep(rnorm(n, 0, 0.3), k) + 0.01 * (year - 2008) +
             0.004 * (lpop - mean(lpop)) * (year - 2008) + true_effect(e) + as.numeric(eps))
  res <- pw_att_gt(dat, "y", "id", "year", "G_true", cells = cells,
                   control_rule = \(g, t, base, units) units$G > t + 1,
                   xformla = ~lpop, weightsname = "pop2010")
  ag <- pw_aggte_dynamic(res, min_e = 1, max_e = 3)
  tibble(scenario = scenario, att = ag$overall$att, se_mun = ag$overall$se,
         se_reg = pw_se(ag$inf_overall, cluster = res$units$region))
}

if (n_draws != draws_fixed) {
  elapsed <- system.time(walk(rep(scenarios, n_draws), one_draw))[["elapsed"]]
  cat("Timing run: ", length(scenarios) * n_draws, " fits, ",
      round(elapsed / (length(scenarios) * n_draws), 3), " s per fit. Nothing saved.\n", sep = "")
  quit(save = "no")
}

# ---- Simulation ----
# One L'Ecuyer-CMRG stream per fit (furrr_options(seed = )), so the result does not
# depend on the number of workers.
grid <- expand_grid(scenario = scenarios, draw = seq_len(n_draws))
started <- Sys.time()
plan(multisession, workers = workers)
sims <- future_map(grid$scenario, one_draw,
                   .options = furrr_options(seed = seed, packages = "tidyverse")) |> list_rbind()
plan(sequential)
finished <- Sys.time()
sims <- sims |> mutate(draw = grid$draw, .after = scenario)
write_csv(sims, file.path(paths$out, "coverage_simulation_draws.csv"))

# ---- Summary ----
# Flags are computed before summarise(): summarise() evaluates in sequence.
z <- qnorm(0.975)
flags <- sims |>
  mutate(err = att - truth, se_max = pmax(se_mun, se_reg),
         in_mun = abs(err) <= z * se_mun, in_reg = abs(err) <= z * se_reg, in_max = abs(err) <= z * se_max,
         lower_above_truth = err - z * se_mun > 0, upper_below_truth = err + z * se_mun < 0)
summ <- flags |> group_by(scenario) |>
  summarise(n_draws = n(), bias = mean(err), sd_estimates = sd(err),
            mean_se_mun = mean(se_mun), mean_se_reg = mean(se_reg),
            coverage_mun = mean(in_mun), coverage_reg = mean(in_reg), coverage_max = mean(in_max),
            lower_above_truth = mean(lower_above_truth), upper_below_truth = mean(upper_below_truth),
            .groups = "drop") |>
  mutate(truth = truth, mcse_bias = sd_estimates / sqrt(n_draws), bias_in_sd = bias / sd_estimates,
         se_ratio_mun = mean_se_mun / sd_estimates, se_ratio_reg = mean_se_reg / sd_estimates,
         mcse_coverage_mun = sqrt(coverage_mun * (1 - coverage_mun) / n_draws),
         below_93 = coverage_mun < 0.93) |>
  arrange(match(scenario, scenarios))
write_csv(summ, file.path(paths$out, "coverage_simulation_summary.csv"))
write_csv(tibble(seed = seed, draws_per_scenario = n_draws, scenarios = length(scenarios), workers = workers,
                 started = format(started, "%Y-%m-%d %H:%M:%S"), finished = format(finished, "%Y-%m-%d %H:%M:%S"),
                 elapsed_s = round(as.numeric(difftime(finished, started, units = "secs"))),
                 r = as.character(getRversion()), drdid = as.character(packageVersion("DRDID")),
                 furrr = as.character(packageVersion("furrr"))),
          file.path(paths$out, "coverage_simulation_meta.csv"))
print(summ, width = Inf)
cat("Elapsed:", round(as.numeric(difftime(finished, started, units = "secs"))), "s\n")
