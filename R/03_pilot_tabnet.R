# Pilot: Tocantins in 12/2011, 12/2013 and 10/2026, plus Rio de Janeiro in
# 12/2011 (the UF with most program teams in 12/2011 according to TabNet).
# Counts of teams by municipality x team type from the raw EP files are
# compared with the official TabNet tabulation of the same competence.

source("R/00_setup.R")
source("R/02_tabnet_client.R")

pilot <- tribble(
  ~uf,  ~comp,
  "TO", "1112",
  "TO", "1312",
  "TO", "2610",
  "RJ", "1112"
)

# ---- Raw files ----
read_ep <- function(uf, comp) {
  microdatasus::read_dbc(file.path(paths$raw_ep, str_c("EP", uf, comp, ".dbc"))) |>
    mutate(uf = uf, comp = comp)
}
raw <- pmap(pilot, read_ep) |> list_rbind()

raw_counts <- raw |>
  mutate(active = DT_DESAT == "900001") |>
  group_by(uf, comp, mun = CODUFMUN, type = TIPO_EQP) |>
  summarise(n_file = n(), n_file_active = sum(active), .groups = "drop")

# ---- TabNet ----
uf_opts <- tabnet_form_options("SUnidade_da_Federação")
uf_names <- c(TO = "Tocantins", RJ = "Rio de Janeiro")

tab <- pilot |>
  mutate(res = map2(uf, comp, \(u, cp) {
    v <- uf_opts$value[uf_opts$label == uf_names[[u]]]
    stopifnot(length(v) == 1)
    tabnet_query("Município", "Tipo_da_Equipe", str_c("epbr", cp, ".dbf"),
                 list("SUnidade_da_Federação" = v)) |>
      rename(mun_label = 1) |>
      filter(mun_label != "Total") |>
      select(-any_of("Total")) |>
      pivot_longer(-mun_label, names_to = "type_label", values_to = "n_tabnet") |>
      mutate(n_tabnet = as.integer(n_tabnet))
  })) |>
  unnest(res) |>
  filter(!is.na(n_tabnet)) |>
  mutate(mun = str_extract(mun_label, "^\\d{6}"),
         type = str_extract(type_label, "^\\d{2}"))

write_csv(tab, file.path(paths$raw_tabnet, "pilot_tabnet.csv"))

# ---- Side by side, all team types ----
cmp <- full_join(raw_counts, select(tab, uf, comp, mun, type, n_tabnet),
                 by = c("uf", "comp", "mun", "type")) |>
  mutate(across(starts_with("n_"), \(x) replace_na(x, 0L)),
         diff_all = n_file - n_tabnet, diff_active = n_file_active - n_tabnet)

summary_all <- cmp |>
  group_by(uf, comp) |>
  summarise(cells = n(), teams_file = sum(n_file), teams_file_active = sum(n_file_active),
            teams_tabnet = sum(n_tabnet), cells_diff_all = sum(diff_all != 0),
            cells_diff_active = sum(diff_active != 0), .groups = "drop")

prog <- cmp |>
  filter(type %in% team_codes) |>
  arrange(uf, comp, mun, type)

write_csv(cmp, file.path(paths$out, "pilot_comparison_all_types.csv"))
write_csv(prog, file.path(paths$out, "pilot_comparison_program.csv"))
print(summary_all, width = Inf)
print(prog, n = Inf, width = Inf)
