# Minimal client for the DATASUS TabNet "CNES - Equipes de Saude" tabulator.
# Sourced by other scripts. TabNet expects form fields percent-encoded as
# latin1 bytes; UTF-8 encoding returns "Tabela de conversao nao encontrada".
# Selection VALUEs (e.g. SUnidade_da_Federação) are list indexes, not codes:
# they are read from the live form, never hard-coded.

suppressPackageStartupMessages(library(curl))

tabnet_def <- "cnes/cnv/equipebr.def"
tabnet_base <- "http://tabnet.datasus.gov.br/cgi"

enc_latin1 <- function(x) {
  vapply(x, \(s) {
    b <- iconv(s, "UTF-8", "latin1", toRaw = TRUE)[[1]]
    safe <- (b >= as.raw(0x30) & b <= as.raw(0x39)) | (b >= as.raw(0x41) & b <= as.raw(0x5a)) |
      (b >= as.raw(0x61) & b <= as.raw(0x7a)) | b %in% charToRaw("._~-")
    paste0(ifelse(safe, vapply(b, \(r) rawToChar(r), ""), sprintf("%%%02X", as.integer(b))),
           collapse = "")
  }, "", USE.NAMES = FALSE)
}

# Options of one <SELECT> in the live form: VALUE and label.
tabnet_form_options <- function(select_name) {
  html <- iconv(rawToChar(curl_fetch_memory(
    str_c(tabnet_base, "/deftohtm.exe?", tabnet_def))$content), "latin1", "UTF-8")
  block <- str_match(html, str_c("(?s)NAME=\"", select_name, "\".*?</SELECT>"))[1, 1]
  m <- str_match_all(block, "VALUE=\"([^\"]*)\"[^>]*>([^<\\n]*)")[[1]]
  tibble(value = m[, 2], label = str_squish(html_unescape(m[, 3])))
}

html_unescape <- function(x) {
  vapply(x, \(s) xml2::xml_text(xml2::read_html(str_c("<p>", s, "</p>"))), "", USE.NAMES = FALSE)
}

# Run one tabulation; returns a tibble with the raw semicolon table.
tabnet_query <- function(linha, coluna, arquivos, filters = list()) {
  fields <- c(
    Linha = linha, Coluna = coluna, Incremento = "Quantidade",
    setNames(arquivos, rep("Arquivos", length(arquivos))),
    unlist(unname(imap(filters, \(v, n) setNames(v, rep(n, length(v)))))),
    formato = "prn", mostre = "Mostra"
  )
  body <- paste(enc_latin1(names(fields)), enc_latin1(fields), sep = "=", collapse = "&")
  h <- new_handle()
  handle_setopt(h, postfields = body, timeout = 300)
  handle_setheaders(h, "Content-Type" = "application/x-www-form-urlencoded")
  r <- curl_fetch_memory(str_c(tabnet_base, "/tabcgi.exe?", tabnet_def), h)
  txt <- iconv(rawToChar(r$content), "latin1", "UTF-8")
  pre <- str_match(txt, "(?s)<PRE>(.*)</PRE>")[1, 2]
  if (is.na(pre) && str_detect(txt, "Nenhum registro selecionado")) return(tibble(row = character()))
  if (is.na(pre)) stop("TabNet returned no table: ", str_sub(str_squish(gsub("<[^>]*>", " ", txt)), -300))
  pre <- gsub("<[^>]*>", "", pre) |> xml2::xml_text(x = xml2::read_html(str_c("<p>", pre, "</p>")))
  lines <- str_split_1(pre, "\r?\n") |> str_subset("^\\s*\"")
  read_delim(I(lines), delim = ";", col_types = cols(.default = "c"), locale = locale(decimal_mark = ","),
             na = c("-", ""))
}
