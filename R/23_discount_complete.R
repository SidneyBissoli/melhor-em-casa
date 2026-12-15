# Step 4b: complete spillover discount (decision D1 of logs/passo4b_prerun.txt).
# Without a team of its own, a treated municipality would also receive spillover from its
# exposure year h on. The complete discount adds that part to the discount of step 3:
#   a_k = population-weighted share of the treated cohorts 2011-2016 with t - h = k, t = g + e,
#         aggregated as the main estimator aggregates its cells (cohorts weighted by population
#         within each event year e, then the mean of e = 1, 2, 3);
#   c_k = a_k + b_cohort_k  (b_cohort_k is minus the share exposed for k years in the base year);
#   d_k = b_comparison_k + c_k;
#   D_hat = sum_k d_k * s_hat(k), k = 0 to 8.
# Exposure data only; no hospital outcome data is read here. R/17, R/21 and R/22 are used
# unchanged, and data/design_spillover_discount_coefficients.csv is read, never written.
#
# Run as a script (Rscript R/23_discount_complete.R) it computes the coefficients, checks
# them against the reference values of the step 4b prompt and writes
# data/passo4b_discount_coefficients.csv. Sourced, it only defines the functions.

source("R/21_spillover.R")

# ---- Coefficients ----
# `u`: one row per municipality of the design universe, with pop2010, g (own adoption year,
# NA if never) and other_first (exposure year h, Inf if never). `b`: output of
# sp_read_coefficients(). Returns a tibble with k = 0 to 8.
dc_coefficients <- function(u, b) {
  tr <- u |> filter(!is.na(g), g >= 2011, g <= 2016)
  # Share of the treated population with t - h = k in event year e (t = g + e). Units never
  # exposed have other_first = Inf, so t - h is -Inf and never equals k.
  share_k <- function(kk, e) weighted.mean(tr$g + e - tr$other_first == kk, tr$pop2010)
  a <- map_dbl(0:8, \(kk) mean(map_dbl(1:3, \(e) share_k(kk, e))))
  tibble(k = 0:8, b_comparison = b$comparison, b_cohort = b$cohort, a = a) |>
    mutate(c = a + b_cohort, d = b_comparison + c)
}

# Reads data/passo4b_discount_coefficients.csv back (the "sum" row is dropped).
dc_read_coefficients <- function(path) {
  cf <- read_csv(path, col_types = cols(k = "c", .default = "d")) |> filter(k != "sum") |>
    mutate(k = as.integer(k)) |> arrange(k)
  stopifnot("coefficients must cover k = 0 to 8" = identical(cf$k, 0:8))
  cf
}

# ---- Estimator ----
# Complete discount D_hat and theta_hat - D_hat, with standard errors clustered by
# municipality and by health region and the larger of the two, all from the joint influence
# function (that of theta_hat minus sum_k d_k times that of s_hat(k)), as sp_discounted()
# does for B_hat. `theta`: output of me_estimate(); `sp`: output of sp_estimate(); `d`: the
# nine coefficients d_k. The d_k are fixed numbers computed from exposure data, so they add
# no term to the influence function.
dc_discounted <- function(theta, sp, d) {
  stopifnot("theta and spillover fits must share the unit order" = identical(theta$units$id, sp$units$id),
            "d must have nine coefficients, k = 0 to 8" = length(d) == 9,
            "s_inf must have one column per k" = ncol(sp$s_inf) == 9)
  region <- sp$units$region
  n <- length(theta$inf)
  D <- sum(d * sp$s$att[1:9])
  D_inf <- as.numeric(sp$s_inf %*% d)
  cov_mun <- sum(theta$inf * D_inf) / n^2
  cov_reg <- sum(rowsum(theta$inf, region) * rowsum(D_inf, region)) / n^2
  est <- tibble(quantity = c("theta", "D", "theta_minus_D"),
                est = c(theta$att, D, theta$att - D),
                inf = list(theta$inf, D_inf, theta$inf - D_inf)) |>
    mutate(se = map(inf, sp_se, region = region)) |> unnest_wider(se) |> select(-inf)
  list(est = est, D_inf = D_inf, cov_mun = cov_mun, cov_reg = cov_reg,
       cor_mun = cov_mun / (est$se_mun[1] * est$se_mun[2]),
       cor_reg = cov_reg / (est$se_reg[1] * est$se_reg[2]))
}

# ---- Script: compute, check against the reference values, write ----
if (sys.nframe() == 0L) {
  source("R/00_setup.R")
  u <- read_csv(file.path(paths$out, "design_universe_exposure.csv"),
                col_types = cols(mun6 = "c", region = "c", g = "i"))
  b <- sp_read_coefficients(file.path(paths$out, "design_spillover_discount_coefficients.csv"))
  cf <- dc_coefficients(u, b)
  out <- bind_rows(cf |> mutate(k = as.character(k)),
                   cf |> summarise(k = "sum", across(-k, sum)))

  # Reference values of the prompt, computed separately; a difference in the fourth
  # decimal stops the session.
  ref <- tribble(
    ~quantity, ~reference, ~value,
    "sum of a", 0.642285, sum(cf$a),
    "sum of c", 0.287363, sum(cf$c),
    "sum of d", 0.025197, sum(cf$d),
    "d(0)", -0.0533, cf$d[1],
    "d(1)", -0.0643, cf$d[2],
    "d(2)", -0.0127, cf$d[3],
    "d(3)", 0.0566, cf$d[4],
    "d(4)", 0.0452, cf$d[5],
    "sum of d, k = 5 to 8", 0.0537, sum(cf$d[6:9])) |>
    mutate(diff = value - reference, same_fourth_decimal = round(value, 4) == round(reference, 4))
  print(out, width = Inf)
  print(ref |> mutate(value = sprintf("%.10f", value)), width = Inf)
  if (!all(ref$same_fourth_decimal)) stop("a coefficient differs from its reference value in the fourth decimal")
  write_csv(out, file.path(paths$out, "passo4b_discount_coefficients.csv"))
  cat("Every coefficient matches its reference value to the fourth decimal; file written.\n")
}
