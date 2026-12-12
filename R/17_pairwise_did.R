# Pairwise doubly robust difference-in-differences (Callaway and Sant'Anna 2021) on a
# balanced panel. Each ATT(g, t) is one call to DRDID::drdid_panel, the same 2x2
# building block did::att_gt uses (read in the source of did 2.5.1: run_DRDID,
# get_did_cohort_index, compute.aggte, wif, getSE). The comparison group and the base
# period of each cell are supplied by the caller, which did::att_gt does not allow:
# comparison units that do not adopt until t + 1 with base period g - 1, and comparison
# sets that depend on time-varying exposure (health region).
# Functions only. R/18_validate_pairwise_vs_did.R checks them against did::att_gt.

suppressPackageStartupMessages(library(tidyverse))

# Cells of the standard did specification (base_period = "varying", anticipation = 0):
# every cohort g against every period t after the first; base period g - 1 from the
# adoption period on, t - 1 before it.
pw_cells_did <- function(cohorts, periods) {
  expand_grid(g = cohorts, t = periods[-1]) |>
    mutate(base = map2_dbl(g, t, \(g, t) if (t >= g) max(periods[periods < g]) else max(periods[periods < t])))
}

# Comparison rule of did with control_group = "notyettreated": units not treated by the
# later of the two periods of the cell. Never-treated units have G = Inf.
pw_rule_notyet <- function(g, t, base, units) units$G > max(t, base)

# Standard error from an influence function scaled as in did (one value per unit of the
# whole panel); with `cluster`, sums the influence function within clusters first.
pw_se <- function(inf, cluster = NULL) {
  if (is.null(cluster)) sqrt(mean(inf^2) / length(inf)) else sqrt(sum(rowsum(inf, cluster)^2)) / length(inf)
}

# ATT(g, t) for the cells in `cells` (columns g, t, base).
# `control_rule(g, t, base, units)` returns a logical vector over `units` (one row per
# unit, first-period values of every column of `data`, plus G and w) marking the
# comparison units; the cohort g itself is always removed from the comparison.
# `treated_rule`, with the same signature, restricts the cohort in a cell (default: the
# whole cohort, as in did); it is needed when units leave a cohort over time, as in the
# spillover analysis, where an exposed municipality leaves once it adopts its own team.
# Covariates and weights are taken from the earlier period of each cell, as did does.
pw_att_gt <- function(data, yname, idname, tname, gname, cells, control_rule,
                      xformla = ~1, weightsname = NULL, treated_rule = NULL) {
  d <- as_tibble(data) |> arrange(.data[[tname]], .data[[idname]])
  periods <- sort(unique(d[[tname]]))
  n <- n_distinct(d[[idname]])
  stopifnot("the panel must be balanced" = nrow(d) == n * length(periods))
  w <- if (is.null(weightsname)) rep(1, nrow(d)) else d[[weightsname]]
  w <- w / mean(w)
  mm <- model.matrix(xformla, data = d)
  stopifnot("covariates must be complete" = nrow(mm) == nrow(d))
  rows <- split(seq_len(nrow(d)), d[[tname]])
  first <- rows[[1]]
  units <- d[first, ]
  units$G <- as.numeric(units[[gname]])
  units$G[is.na(units$G) | units$G == 0] <- Inf
  units$w <- w[first]

  fit_cell <- function(g, t, base) {
    cohort <- units$G == g
    treated <- if (is.null(treated_rule)) cohort else cohort & treated_rule(g, t, base, units)
    keep <- which(treated | (control_rule(g, t, base, units) & !cohort))
    D <- as.integer(treated[keep])
    r1 <- rows[[as.character(t)]][keep]
    r0 <- rows[[as.character(base)]][keep]
    re <- rows[[as.character(min(t, base))]][keep]
    X <- mm[re, , drop = FALSE]
    fit <- DRDID::drdid_panel(y1 = d[[yname]][r1], y0 = d[[yname]][r0], D = D, covariates = X,
                              i.weights = w[re], boot = FALSE, inffunc = TRUE)
    inf <- numeric(n)
    inf[keep] <- (n / length(keep)) * fit$att.inf.func
    # Kish effective number of units under the weights the estimator gives them:
    # w for the cohort, w * p / (1 - p) for the comparison units (p = propensity score).
    ps <- suppressWarnings(glm.fit(X, D, weights = w[re], family = binomial()))$fitted.values
    kish <- function(x) sum(x)^2 / sum(x^2)
    list(att = fit$ATT, inf = inf, n_treated = sum(D), n_control = sum(D == 0),
         neff_treated = kish(w[re][D == 1]), neff_control = kish((w[re] * ps / (1 - ps))[D == 0]))
  }
  out <- pmap(cells |> select(g, t, base), fit_cell)
  inf <- do.call(cbind, map(out, "inf"))
  list(cells = cells |> mutate(att = map_dbl(out, "att"), se = apply(inf, 2, pw_se),
                               n_treated = map_dbl(out, "n_treated"), n_control = map_dbl(out, "n_control"),
                               neff_treated = map_dbl(out, "neff_treated"),
                               neff_control = map_dbl(out, "neff_control")),
       inf = inf, units = units)
}

# Event-study aggregation as in did::aggte(type = "dynamic"): within each event time
# e = t - g, cohorts are weighted by their (weighted) size, and the influence function
# includes the estimation of those weights; `overall` is the simple mean over the event
# times e >= 0 kept by min_e and max_e.
pw_aggte_dynamic <- function(res, min_e = -Inf, max_e = Inf, cluster = NULL) {
  g <- res$cells$g
  e <- res$cells$t - g
  att <- res$cells$att
  G <- res$units$G
  w <- res$units$w
  cohorts <- sort(unique(g))
  pg <- map_dbl(cohorts, \(k) mean(w * (G == k)))[match(g, cohorts)]
  eseq <- sort(unique(e))
  eseq <- eseq[eseq >= min_e & eseq <= max_e]
  by_e <- map(eseq, \(ee) {
    k <- which(e == ee)
    share <- pg[k] / sum(pg[k])
    centered <- sapply(k, \(j) w * (G == g[j]) - pg[j])
    wif <- centered / sum(pg[k]) - rowSums(centered) %*% t(pg[k] / sum(pg[k])^2)
    list(att = sum(att[k] * share), inf = as.numeric(res$inf[, k, drop = FALSE] %*% share + wif %*% att[k]))
  })
  inf_e <- do.call(cbind, map(by_e, "inf"))
  att_e <- map_dbl(by_e, "att")
  post <- eseq >= 0
  inf_overall <- rowMeans(inf_e[, post, drop = FALSE])
  list(by_e = tibble(e = eseq, att = att_e, se = apply(inf_e, 2, pw_se, cluster = cluster)),
       overall = tibble(att = mean(att_e[post]), se = pw_se(inf_overall, cluster)),
       inf_e = inf_e, inf_overall = inf_overall)
}
