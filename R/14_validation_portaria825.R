# Validation against the annex of Portaria GM/MS 825/2016 (Saude Legis page,
# data-raw/validation/prt0825_2016.html, downloaded 12/12/2026).
# Art. 42 says the annex updates habilitations "com base nas equipes cadastradas
# no SCNES na competencia definitiva de dezembro de 2015": the annex is compared
# with CNES 12/2015 (reference named by the norm) and 04/2016 (month of the
# Portaria, the comparison approved before the annex was read).
# Expected sign (declared before computing, low confidence): CNES - annex > 0.
# Tolerance (approved): +-10%, on active teams.

source("R/00_setup.R")
suppressPackageStartupMessages(library(arrow))

h <- xml2::read_html(file.path(root, "data-raw", "validation", "prt0825_2016.html"), encoding = "latin1")
rows <- xml2::xml_find_all(h, "//table//tr")
cells <- map(rows, \(r) str_squish(xml2::xml_text(xml2::xml_find_all(r, "./td|./th"))))
annex <- cells |>
  keep(\(x) length(x) == 10 && str_detect(x[1], "^[A-Z]{2}$") && str_detect(x[2], "^\\d{6}$")) |>
  map(\(x) tibble(uf = x[1], mun6 = x[2], mun_name = x[3], proponent = x[4],
                  emad1 = as.integer(x[5]), emad2 = as.integer(x[6]), emap = as.integer(x[7]))) |>
  list_rbind()

# The page's own total row, to check the parse.
total_row <- cells |> keep(\(x) length(x) >= 7 && x[1] == "Total")
cat("Parsed rows:", nrow(annex), "; sums:", sum(annex$emad1), sum(annex$emad2), sum(annex$emap), "\n")
if (length(total_row)) cat("Page total row:", str_c(total_row[[1]], collapse = " | "), "\n")
annex <- annex |> mutate(mun6 = if_else(str_sub(mun6, 1, 2) == "53", "530010", mun6))
write_csv(annex, file.path(paths$out, "portaria825_annex.csv"))

panel <- read_parquet(file.path(paths$out, "panel_mun_month_type.parquet"))
type_map <- c(emad1 = "22", emad2 = "46", emap = "23")
annex_long <- annex |>
  pivot_longer(c(emad1, emad2, emap), names_to = "kind", values_to = "annex") |>
  mutate(type = type_map[kind]) |>
  group_by(mun6, type) |> summarise(annex = sum(annex), .groups = "drop")

compare_comp <- function(cp) {
  cnes <- panel |> filter(comp == cp, type %in% c("22", "23", "46")) |>
    select(mun6, type, cnes_active = n_active, cnes_records = n_records)
  by_mun <- full_join(annex_long, cnes, by = c("mun6", "type")) |>
    mutate(across(c(annex, cnes_active, cnes_records), \(x) replace_na(x, 0L)), comp = cp)
  totals <- by_mun |> group_by(comp, type) |>
    # Municipality counts first: summarise() evaluates in order and would see the sums.
    summarise(annex_mun = sum(annex > 0), annex_mun_with_cnes = sum(annex > 0 & cnes_active > 0),
              cnes_mun_not_in_annex = sum(cnes_active > 0 & annex == 0),
              excess_outside_annex = sum(cnes_active[annex == 0]),
              cells_more_in_cnes = sum(cnes_active > annex & annex > 0),
              cells_less_in_cnes = sum(cnes_active < annex),
              annex = sum(annex), cnes_active = sum(cnes_active), cnes_records = sum(cnes_records),
              .groups = "drop") |>
    mutate(diff_active = cnes_active - annex, pct_active = 100 * diff_active / annex,
           within_10pct = abs(pct_active) <= 10, diff_records = cnes_records - annex)
  list(by_mun = by_mun, totals = totals)
}
res <- map(c("1512", "1604"), compare_comp)
totals <- map(res, "totals") |> list_rbind()
write_csv(totals, file.path(paths$out, "validation_portaria825_totals.csv"))
write_csv(map(res, "by_mun") |> list_rbind(), file.path(paths$out, "validation_portaria825_by_mun.csv"))
print(totals, width = Inf)
