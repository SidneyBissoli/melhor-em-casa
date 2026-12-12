# Reproduces did::att_gt in its standard specification (not-yet-treated comparison
# group, no region restriction, doubly robust, varying base period) with the pairwise
# estimator of R/17_pairwise_did.R and reports the differences.
# No hospital outcome data is read here:
#   (1) mpdta, the example data shipped with did (county teen employment);
#   (2) the real adoption structure of the design universe (cohorts, Census 2010
#       population as weights and covariate) with a SIMULATED outcome.
# The same comparison must be repeated on the real outcomes before the pairwise
# estimator is used (blind check first, full data after the opening).

source("R/00_setup.R")
source("R/17_pairwise_did.R")
suppressPackageStartupMessages(library(did))

# Runs both estimators on `data` and returns the absolute differences.
compare_did <- function(data, label, yname, idname, tname, gname, xformla, weightsname = NULL,
                        min_e = 1, max_e = 3) {
  mp <- att_gt(yname = yname, tname = tname, idname = idname, gname = gname, xformla = xformla,
               data = as.data.frame(data), control_group = "notyettreated", weightsname = weightsname,
               bstrap = FALSE, cband = FALSE)
  ag_all <- aggte(mp, type = "dynamic", bstrap = FALSE, cband = FALSE)
  ag_win <- aggte(mp, type = "dynamic", min_e = min_e, max_e = max_e, bstrap = FALSE, cband = FALSE)

  periods <- sort(unique(data[[tname]]))
  cohorts <- sort(unique(data[[gname]]))
  cohorts <- cohorts[cohorts > periods[1] & cohorts <= max(periods)]
  pw <- pw_att_gt(data, yname, idname, tname, gname, cells = pw_cells_did(cohorts, periods),
                  control_rule = pw_rule_notyet, xformla = xformla, weightsname = weightsname)
  pw_all <- pw_aggte_dynamic(pw)
  pw_win <- pw_aggte_dynamic(pw, min_e = min_e, max_e = max_e)

  cells <- tibble(g = mp$group, t = mp$t, att_did = mp$att, se_did = mp$se) |>
    full_join(pw$cells |> select(g, t, att_pw = att, se_pw = se), by = c("g", "t"))
  stopifnot("the two estimators must produce the same cells" = !anyNA(cells))
  ev <- tibble(e = ag_all$egt, att_did = ag_all$att.egt, se_did = ag_all$se.egt) |>
    full_join(pw_all$by_e |> rename(att_pw = att, se_pw = se), by = "e")
  stopifnot("the two estimators must produce the same event times" = !anyNA(ev))
  diff_row <- function(quantity, a, b) {
    tibble(data = label, quantity = quantity, n = length(a), largest_value = max(abs(a)),
           max_abs_diff = max(abs(a - b)))
  }
  list(
    summary = bind_rows(
      diff_row("ATT(g,t)", cells$att_did, cells$att_pw),
      diff_row("se of ATT(g,t)", cells$se_did, cells$se_pw),
      diff_row("event-time effect", ev$att_did, ev$att_pw),
      diff_row("se of event-time effect", ev$se_did, ev$se_pw),
      diff_row(str_c("mean effect, e = ", min_e, " to ", max_e), ag_win$overall.att, pw_win$overall$att),
      diff_row(str_c("se of mean effect, e = ", min_e, " to ", max_e), ag_win$overall.se, pw_win$overall$se)),
    did = c(att = ag_win$overall.att, se = ag_win$overall.se), pw = pw)
}

# ---- 1. mpdta (did example data), without and with weights ----
data(mpdta, package = "did")
mp_dat <- as_tibble(mpdta) |> mutate(pop = exp(lpop))
c1 <- compare_did(mp_dat, "mpdta, no weights", "lemp", "countyreal", "year", "first.treat", ~lpop)
c2 <- compare_did(mp_dat, "mpdta, population weights", "lemp", "countyreal", "year", "first.treat", ~lpop,
                  weightsname = "pop")

# ---- 2. Real adoption structure, simulated outcome ----
# Design universe (1,599 municipalities), 2008-2019, cohorts 2011-2019; municipalities
# adopting after 2019 enter did as never treated. The outcome is simulated: unit effect,
# common trend, a trend that depends on log population, noise, and a known effect.
set.seed(20261212)
univ <- read_csv(file.path(paths$out, "design_universe.csv"), col_types = cols(mun6 = "c")) |>
  mutate(id = as.integer(mun6), lpop = log(pop2010), unit_fx = rnorm(n(), 0, 0.3))
true_effect <- function(e) if_else(e >= 0, -0.04 - 0.01 * pmin(e, 3), 0)
sim <- univ |> select(id, pop2010, lpop, g, unit_fx) |> cross_join(tibble(year = 2008:2019)) |>
  mutate(G = if_else(!is.na(g) & g <= 2019, g, 0L),
         e = if_else(G > 0, year - G, -99L),
         y = unit_fx + 0.01 * (year - 2008) + 0.004 * (lpop - mean(lpop)) * (year - 2008) +
           true_effect(e) + rnorm(n(), 0, 0.06))
c3 <- compare_did(sim, "real cohorts, simulated outcome, population weights", "y", "id", "year", "G", ~lpop,
                  weightsname = "pop2010")

out <- bind_rows(c1$summary, c2$summary, c3$summary)
write_csv(out, file.path(paths$out, "validation_pairwise_vs_did.csv"))
print(out, n = 30, width = Inf)

# ---- 3. Same simulated data, comparison rule of the design ----
# Cohorts 2011-2016, base period g - 1, comparison units that do not adopt until t + 1
# (true adoption year, including adoptions after 2019), event years 1 to 3.
sim_design <- sim |> mutate(G_true = if_else(is.na(g), 0L, g))
cells_design <- expand_grid(g = 2011:2016, e = 1:3) |> mutate(t = g + e, base = g - 1)
pw_design <- pw_att_gt(sim_design, "y", "id", "year", "G_true", cells = cells_design,
                       control_rule = \(g, t, base, units) units$G > t + 1,
                       xformla = ~lpop, weightsname = "pop2010")
ag_design <- pw_aggte_dynamic(pw_design, min_e = 1, max_e = 3)
truth <- mean(true_effect(1:3))
design_tab <- tibble(
  specification = c("did, standard (cohorts 2011-2019, comparison G > t)",
                    "pairwise, design rule (cohorts 2011-2016, comparison G > t + 1)", "simulated truth"),
  mean_effect_e1_to_e3 = c(c3$did[["att"]], ag_design$overall$att, truth),
  se = c(c3$did[["se"]], ag_design$overall$se, NA))
write_csv(design_tab, file.path(paths$out, "validation_pairwise_design_rule_simulated.csv"))
print(design_tab, width = Inf)
pw_design$cells |> group_by(e) |>
  summarise(cells = n(), n_treated = sum(n_treated), min_control = min(n_control),
            min_neff_control = min(neff_control), .groups = "drop") |> print()
