# Item 6: municipalities with an active EMAD (code 22 or 46) by population
# band, in 12/2011, 12/2012, 12/2013 and 12/2016. Two classifications:
# Censo 2010 (SIDRA 1378) and the IBGE estimate of the same year (SIDRA 6579).
# Bands: < 20,000; 20,000-39,999; 40,000-99,999; >= 100,000 (the normative
# thresholds are ">= 20 mil", ">= 40 mil", ">= 100 mil"). Descriptive only: no
# estimate of a jump at any threshold.

source("R/00_setup.R")
suppressPackageStartupMessages(library(arrow))

band <- function(p) cut(p, c(-Inf, 20000, 40000, 100000, Inf), right = FALSE,
                        labels = c("até 20 mil", "20 a 40 mil", "40 a 100 mil", "100 mil ou mais"))

panel <- read_parquet(file.path(paths$out, "panel_mun_month_type.parquet"))
pop <- read_csv(file.path(paths$out, "ibge_population.csv"), col_types = cols(mun6 = "c", .default = "?"))

cuts <- c("1112", "1212", "1312", "1612")
treated <- panel |>
  filter(comp %in% cuts, type %in% c("22", "46")) |>
  group_by(mun6, comp) |>
  summarise(has_emad = sum(n_active) > 0, .groups = "drop") |>
  mutate(year = 2000L + as.integer(str_sub(comp, 1, 2)))

tab <- map(c("censo2010", "estimativa"), \(cls) {
  p <- if (cls == "censo2010") {
    pop |> filter(year == 2010) |> select(mun6, pop) |> expand_grid(year_cut = unique(treated$year))
  } else {
    pop |> filter(source == "estimativa", year %in% treated$year) |> select(mun6, pop, year_cut = year)
  }
  treated |>
    left_join(p, by = c("mun6", "year" = "year_cut")) |>
    mutate(band = fct_na_value_to_level(band(pop), "sem população"), classification = cls)
}) |> list_rbind() |>
  group_by(classification, year, band) |>
  summarise(n_mun = n(), with_emad = sum(has_emad), .groups = "drop") |>
  mutate(pct = 100 * with_emad / n_mun)

write_csv(tab, file.path(paths$out, "size_band_by_cut.csv"))
print(tab, n = Inf)

# Municipalities that change band between the Censo 2010 and the year estimate.
moves <- pop |>
  filter(year %in% c(2010, 2011, 2012, 2013, 2016)) |>
  select(mun6, year, pop) |>
  pivot_wider(names_from = year, values_from = pop, names_prefix = "p") |>
  summarise(across(c(p2011, p2012, p2013, p2016), \(x) sum(band(x) != band(p2010), na.rm = TRUE)))
cat("Municipalities whose band differs from the Censo 2010 band:\n"); print(moves)
