# Item 4: adoption dates per municipality, exits and re-entries.
# Presence in month m = at least one ACTIVE team (DT_DESAT == "900001") of the
# codes considered. Two presence definitions are kept:
#   p2246 - EMAD type 1 or type 2 (codes 22, 46);
#   pany  - any program team (22, 23, 46, 77).
# A first-date variant counting all records (active or not) is also kept.
# Exit with minimum gap g (1, 3, 6, 12 months): a run of >= g consecutive months
# without presence after the first presence. If the run reaches the last month
# it is an exit without re-entry; a run shorter than g that reaches the last
# month is right-censored and not counted. No gap is chosen here.

source("R/00_setup.R")
suppressPackageStartupMessages(library(arrow))

ym_label <- function(m) if_else(is.na(m), NA_character_, sprintf("%02d/%d", m %% 12L + 1L, m %/% 12L))
gaps <- c(1L, 3L, 6L, 12L)

panel <- read_parquet(file.path(paths$out, "panel_mun_month_type.parquet"))
pop <- read_csv(file.path(paths$out, "ibge_population.csv"), col_types = cols(mun6 = "c", .default = "?"))
censo <- pop |> filter(year == 2010) |> select(mun6, pop2010 = pop)

pres <- panel |>
  group_by(mun6, m) |>
  summarise(a2246 = sum(n_active[type %in% c("22", "46")]),
            r2246 = sum(n_records[type %in% c("22", "46")]),
            aany = sum(n_active[type %in% c("22", "23", "46", "77")]),
            rany = sum(n_records[type %in% c("22", "23", "46", "77")]),
            .groups = "drop") |>
  arrange(mun6, m)
last_m <- max(pres$m)

# Absence runs after the first presence, for one municipality's 0/1 vector.
absence_runs <- function(m, present, rec_count) {
  if (!any(present)) return(tibble())
  start <- min(m[present])
  keep <- m >= start
  m <- m[keep]; present <- present[keep]; rec_count <- rec_count[keep]
  r <- rle(present)
  ends <- cumsum(r$lengths); starts <- ends - r$lengths + 1L
  tibble(exit_m = m[starts], len = r$lengths, value = r$values,
         reaches_end = m[ends] == last_m,
         exit_kind = if_else(rec_count[starts] > 0, "record deactivated", "record absent from file")) |>
    filter(!value) |>
    select(-value)
}

events <- pres |>
  group_by(mun6) |>
  group_modify(\(d, k) absence_runs(d$m, d$a2246 > 0, d$r2246)) |>
  ungroup()

events_g <- map(gaps, \(g) events |>
  filter(len >= g) |>
  mutate(gap = g, reentry_m = if_else(reaches_end, NA_integer_, exit_m + len))) |>
  list_rbind()
write_csv(events_g |> mutate(exit = ym_label(exit_m), reentry = ym_label(reentry_m)),
          file.path(paths$out, "mun_exit_events_2246.csv"))

first_dates <- pres |>
  group_by(mun6) |>
  summarise(first_2246 = suppressWarnings(min(m[a2246 > 0])),
            first_any = suppressWarnings(min(m[aany > 0])),
            first_2246_allrec = suppressWarnings(min(m[r2246 > 0])),
            first_any_allrec = suppressWarnings(min(m[rany > 0])),
            present_last_2246 = a2246[m == last_m] > 0,
            .groups = "drop") |>
  mutate(across(starts_with("first"), \(x) as.integer(replace(x, !is.finite(x), NA))))

exits_wide <- events_g |>
  group_by(mun6, gap) |>
  summarise(n_exits = n(), n_reentries = sum(!is.na(reentry_m)), first_exit = min(exit_m), .groups = "drop") |>
  pivot_wider(names_from = gap, values_from = c(n_exits, n_reentries, first_exit), names_sep = "_g")

adoption <- first_dates |>
  left_join(exits_wide, by = "mun6") |>
  left_join(censo, by = "mun6") |>
  mutate(across(starts_with(c("n_exits", "n_reentries")), \(x) replace_na(x, 0L)))
write_csv(adoption |> mutate(across(c(starts_with("first")), ym_label)),
          file.path(paths$out, "mun_adoption_dates.csv"))

# ---- Cohort table by calendar year ----
years <- 2011:(last_m %/% 12L)
yr <- \(m) m %/% 12L
n_mun <- nrow(first_dates)
n_mun20 <- sum(adoption$pop2010 >= 20000, na.rm = TRUE)

cohort <- tibble(year = years) |>
  mutate(
    entries_2246 = map_int(year, \(y) sum(yr(adoption$first_2246) == y, na.rm = TRUE)),
    cum_2246 = cumsum(entries_2246),
    entries_2246_ge20k = map_int(year, \(y) sum(yr(adoption$first_2246) == y & adoption$pop2010 >= 20000, na.rm = TRUE)),
    cum_2246_ge20k = cumsum(entries_2246_ge20k),
    not_yet_2246 = n_mun - cum_2246,
    not_yet_2246_ge20k = n_mun20 - cum_2246_ge20k,
    entries_any = map_int(year, \(y) sum(yr(adoption$first_any) == y, na.rm = TRUE)),
    cum_any = cumsum(entries_any)
  )
for (g in gaps) {
  e <- filter(events_g, gap == g)
  cohort[[str_c("exits_g", g)]] <- map_int(cohort$year, \(y) sum(yr(e$exit_m) == y))
  cohort[[str_c("reentries_g", g)]] <- map_int(cohort$year, \(y) sum(yr(e$reentry_m) == y, na.rm = TRUE))
}
write_csv(cohort, file.path(paths$out, "cohort_by_year.csv"))
print(cohort, width = Inf)

cat("Municipalities:", n_mun, "; with Censo 2010 >= 20k:", n_mun20, "\n")
cat("Never treated (22/46 active) by", ym_label(last_m), ":", sum(is.na(adoption$first_2246)),
    "; among >= 20k:", sum(is.na(adoption$first_2246) & adoption$pop2010 >= 20000, na.rm = TRUE), "\n")
events_g |> count(gap, exit_kind, reentered = !is.na(reentry_m)) |> print()
