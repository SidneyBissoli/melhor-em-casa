# Item 7 (identification only, no series is built): first competence in which
# the establishment types used for SAMU and UPA appear in the CNES, from the
# TabNet "CNES - Estabelecimentos" tabulator (cnes/cnv/estabbr.def), which
# covers 08/2005 onwards. Types (TAB_CNES CNV/TP_ESTAB.CNV codes):
#   42 Unidade movel de nivel pre-hospitalar na area de urgencia (SAMU vehicles)
#   76 Central de regulacao medica das urgencias (SAMU regulation centre)
#   73 Pronto atendimento (includes UPA; UPA itself is a habilitation, not a type)
#   77 Servico de atencao domiciliar isolado (home care), kept because it is
#      home care outside the team codes.
# Form VALUEs are read from the live form by label, never hard-coded.

source("R/00_setup.R")
source("R/02_tabnet_client.R")
tabnet_def <- "cnes/cnv/estabbr.def"

labels <- c("UNIDADE MOVEL DE NIVEL PRE-HOSPITALAR NA AREA DE URGENCIA",
            "CENTRAL DE REGULACAO MEDICA DAS URGENCIAS", "PRONTO ATENDIMENTO",
            "SERVICO DE ATENCAO DOMICILIAR ISOLADO(HOME CARE)")
opts <- tabnet_form_options("STipo_de_Estabelecimento")
vals <- opts$value[match(labels, opts$label)]
stopifnot(!anyNA(vals))

years <- 2005:2013
res <- map(years, \(y) {
  months <- if (y == 2005) 8:12 else 1:12
  files <- sprintf("stbr%02d%02d.dbf", y - 2000, months)
  Sys.sleep(2)  # spaced requests: TabNet fails on bursts
  tabnet_query("Ano/mês_compet.", "Tipo_de_Estabelecimento", files,
               list("STipo_de_Estabelecimento" = vals)) |>
    rename(month = 1) |>
    filter(month != "Total") |>
    select(-any_of("Total")) |>
    pivot_longer(-month, names_to = "type_label", values_to = "n") |>
    mutate(n = as.integer(n))
}) |> list_rbind()
write_csv(res, file.path(paths$raw_tabnet, "samu_upa_establishment_types_2005_2013.csv"))

res |>
  filter(n > 0) |>
  group_by(type_label) |>
  summarise(first_month = first(month), n_first = first(n), n_last_month_2013 = last(n)) |>
  print(width = Inf)
