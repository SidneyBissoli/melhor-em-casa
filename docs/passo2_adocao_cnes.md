# Melhor em Casa — Passo 2: série de adoção no CNES (12/12/2026)

Esta etapa trata só da medida de exposição. Não há dados de internação, gasto ou mortalidade, nem estimativa de efeito, nem escolha de desenho, comparação ou definição de tratamento. `passo0_verificacoes.md` e `passo1_buscas.md` não foram alterados.

**Documentos de validação (B4).** Baixados em 12/12/2026, depois da sua liberação, para `data-raw/validation/`:
- o anexo da Portaria 825/2016 (página do Saúde Legis);
- o texto da Revista de Saúde Pública 2019 (PMC6863111);
- a dissertação de Cavalcante 2021 (repositório da Universidade Católica de Brasília);
- a tese de Albuquerque 2025 (repositório da Universidade Federal do Ceará).

Souza et al. 2026 continua sem endereço conhecido; os números usados são os do passo 0. Scripts `R/14_validation_portaria825.R` e `R/15_validation_theses.R`.

## 0. Respostas pedidas antes da fase B

**Como obtive TO 12/2011.** Por POST no tabulador do TabNet (`http://tabnet.datasus.gov.br/cgi/tabcgi.exe?cnes/cnv/equipebr.def`, script `R/03_pilot_tabnet.R`), com estes parâmetros:
- Linha = Município;
- Coluna = Tipo_da_Equipe;
- Incremento = Quantidade;
- Arquivos = `epbr1112.dbf`;
- `SUnidade_da_Federação = 27`, que é o índice de "Tocantins" lido no formulário ao vivo, não o código da UF;
- formato `prn`.

Resultado: 227 células, total de 463.

Refiz a consulta em 12/12/2026 com formato de tabela e guardei a página inteira em `data-raw/tabnet/TO_1112_municipio_tipo_raw.html`. Os parâmetros estão no rodapé da página (`Periodo=1112`, `SUnidade_da_Federação=27`). O total é o mesmo do arquivo `EPTO1112.dbc` (463 registros).

**"Status ATIVO" no rodapé do TabNet.** A nota está no formulário do tabulador (cópia em `data-raw/tabnet/form_equipebr.html`): "Os dados relativos ao CNES exibidos no TABNET referem-se aos registros constantes no Banco de Dados Nacional do CNES com status ATIVO".

- **O que a documentação diz:** nada sobre a que entidade o status se refere. Nem a nota, nem a nota técnica (`NT_EquipesSaúde.htm`, cópia em `data-raw/tabnet/NT_EquipesSaude.html`), nem o leiaute definem esse status.
- **O que os dados mostram:** o status não é o da equipe.
  - Em RJ 12/2011, o TabNet conta exatamente os 2.412 registros do arquivo, incluindo 20 equipes desativadas.
  - O mesmo vale para TO 12/2011 e 12/2013.
  - Vale também para a série nacional dos tipos 22, 23, 46 e 47 nas 180 competências que o TabNet oferece.
- **Leitura mais provável (inferência, não confirmada):** é o status do registro no banco nacional, isto é, estabelecimento ou registro não excluído. Equipes com data de desativação continuam "ativas" nesse sentido.

No painel, a maioria das saídas de município aparece como desaparecimento do registro, não como data de desativação (seção 5).

**RJ 12/2011 pela regra DT_DESAT = 900001.** São 2.392 ativas e 20 não ativas: 19 com desativação definitiva (TP_DESAT 2) e 1 temporária (TP_DESAT 1). Os códigos 22 e 23 (15 + 10 registros) estão todos ativos.

| Tipo | Ativas | Desativadas | Tipo de desativação e motivo (MOTDESAT.CNV) | Mês de desativação |
|---|---|---|---|---|
| 01 ESF | 883 | 14 | Definitiva: 3 com motivo 01 (reorganização da Estratégia Saúde da Família), 11 com motivo 02 (reorganização da atenção básica) | 1 em 02/2011, 1 em 10/2011, 12 em 01/2012 |
| 02 ESFSB M1 | 824 | 1 | Definitiva, motivo 01 | 09/2010 |
| 04 EACS | 239 | 5 | 4 definitivas (2 com motivo 01, 2 com motivo 02), 1 temporária (motivo 02) | 09/2007, 08/2009, 09/2011, 10/2011, 12/2011 |
| Demais 12 tipos | 446 | 0 | — | — |

As 2.392 ativas têm todas TP_DESAT 0 e MOTDESAT 00; as 20 não ativas têm tipo e motivo preenchidos. Em 12 delas a desativação é de 01/2012, um mês depois da competência do arquivo.

**Municípios atendidos, pelo leiaute.** Nenhum campo do leiaute (`IT_CNES_1706.pdf`, seção 2.7, campos 1 a 101) informa outro município atendido. Os campos de lugar são:
- CODUFMUN, o município do estabelecimento;
- o prefixo de 6 dígitos de IDEQUIPE;
- ID_AREA e NOMEAREA (área) e ID_SEGM, DESCSEGM e TIPOSEGM (segmento urbano ou rural), que são subdivisões internas do município.

Os indicadores QUILOMBO, ASSENTAD, POPGERAL, ESCOLA, INDIGENA e PRONASCI descrevem a população assistida, não o lugar. Nos 13.762.187 registros do painel (08/2011–10/2026, todos os tipos), o prefixo de IDEQUIPE é igual a CODUFMUN em 100% dos casos. Mais na seção 9.

**Código 77 e códigos 78, 80 e 81.**
- **77:** não tem rótulo em nenhuma tabela de conversão do TabNet. `CNV/tipoeqpC.cnv` e `DBF/EQUIPE.dbf` (de `TAB_CNES.zip`, gerado em 09/12/2026) vão até o código 76. O único rótulo disponível é o da planilha do Ministério: "77 - EMAP-R - EQUIPE MULTIPROFISSIONAL DE APOIO PARA REABILITAÇÃO". Nos arquivos, os nomes de equipe mais frequentes do 77 em 10/2026 são "EMAP-R" (23), "EQUIPE EMAP-R" (7) e "MELHOR EM CASA" (7).
- **78, 80 e 81:** também não têm rótulo nessas tabelas. Os nomes de equipe sugerem (indício, não rótulo):
  - 78: cuidados paliativos ("EACP", "EAACP", "CUIDADOS PALIATIVOS");
  - 79 (aparece junto): equipe matricial de cuidados paliativos ("EMCP");
  - 80: avaliação e acompanhamento psicossocial ou desinstitucionalização ("EAP - DESINST", "PAILI");
  - 81: atenção especializada ("AGORA TEM ESPECIALISTAS", "PATE", centros de especialidades odontológicas).
- **Onde estaria o rótulo oficial:** no despejo completo do banco do CNES no FTP (`ftp://ftp.datasus.gov.br/cnes/BASE_DE_DADOS_CNES_202610.ZIP`, 748 MB). Ele contém `tbTipoEquipe202610.csv` (4.454 bytes), o que confirmei lendo o diretório central do ZIP com download parcial de 256 KB. A extração desse arquivo (outro download parcial, de cerca de 50 KB) foi recusada pelo controle de permissões e não foi feita.

## 1. Fonte e leiaute

**Fonte.** Arquivos de disseminação do Cadastro Nacional de Estabelecimentos de Saúde (CNES), família EP (equipes), no FTP do Departamento de Informática do SUS (DATASUS): `ftp://ftp.datasus.gov.br/dissemin/publicos/CNES/200508_/Dados/EP/EP{UF}{AAMM}.dbc`.
- Leitura com `microdatasus::read_dbc()` (microdatasus 3.0.0), sem espelho intermediário.
- Listagem do FTP guardada em `data-raw/cnes/ep/_listing_2026-12-12.csv`.
- Fase B: 4.937 arquivos mais os 4 do piloto, total de 4.941 (27 UFs × 183 competências, de 08/2011 a 10/2026).
- Volume: 534,5 MB, baixados em 9 min 16 s com 8 conexões, todos na primeira tentativa e com o tamanho do FTP. Nenhum arquivo ausente na listagem.

**Regravações.** A data disponível é a de modificação no FTP; a data de publicação original não existe na listagem.

| Data no FTP | Competências | Arquivos |
|---|---|---|
| 04/06/2014 | 04/2007 a 05/2012 (62) | 1.674 (27 por competência) |
| 09/08/2016 | 06/2012 a 03/2015 (34) | 918 (27 por competência) |
| 11 a 17/08/2016 | 04/2015 a 05/2016 (14), em dias diferentes | 378 |
| Datas próprias | 06/2016 em diante, 1 a 2 meses após a competência; exceções: 12/2019 e 06–07/2020 regravadas em 24/08/2020; 08 e 09/2025 juntas em 21/10/2025 | — |

Todo o período de 08/2011 a 05/2016 está em versão regravada. A regravação não mede defasagem entre habilitação e cadastro; isso se mede contra as datas das portarias.

**Leiaute oficial.** Informe técnico `IT_CNES_1706.pdf` (pasta `Doc` do FTP), seção 2.7, pp. 22–27, com 101 campos. Conferido contra os arquivos:

| Campo no leiaute | Campo no arquivo | Conteúdo | Observação |
|---|---|---|---|
| 1 CNES | CNES | Número do estabelecimento | Igual |
| 2 CODUFMUN | CODUFMUN | Município do estabelecimento, 6 dígitos, sem dígito verificador | **Distrito Federal**: o arquivo usa 12 códigos de região administrativa (530020 a 530180), não 530010. No painel, todos são agregados em Brasília (530010); o código original é mantido |
| 82 ID_EQUIPE | **IDEQUIPE** | 18 dígitos: município (6) + área (4) + sequencial (8) | Nome diverge do leiaute. **Não é estável**: a mesma equipe de Araguaína tem o sequencial 00000126 em 2011 e 2013 e 00036420 em 2026, em outro estabelecimento. Não se repete dentro de um arquivo (0 repetições em 4.941 arquivos) e nunca está vazio |
| 83 TIPO_EQP | TIPO_EQP | Tipo de equipe | Igual |
| 85 AREA_EQP | **ID_AREA** | Área | Nome diverge do leiaute |
| 90 DT_ATIVA | DT_ATIVA | Mês de ativação (AAAAMM) | Igual |
| 91 DT_DESAT | DT_DESAT | Mês de desativação; **900001 = ativa** (valor observado nos arquivos, não documentado no leiaute) | Igual |
| 98 MOTDESAT | MOTDESAT | Motivo; 00 = "equipe ainda ativa" (MOTDESAT.CNV) | Igual |
| 99 TP_DESAT | TP_DESAT | 1 temporária, 2 definitiva, 0 "equipe ainda ativa" (TP_DESAT.CNV) | Igual |
| 100 COMPETEN | COMPETEN | AAAAMM | Igual |

**Mudanças de leiaute** (`logs/ep_layouts.csv`):

| Competências | Colunas | Mudança |
|---|---|---|
| 08/2011 a 05/2012 | 100 | — |
| 06/2012 a 11/2019, 01 e 02/2020 | 101 | Entra NAT_JUR. Coincide com o início do lote regravado em 09/08/2016 |
| 12/2019 e de 03/2020 em diante | 108 | Entram AP01CV07 a AP07CV07. A competência 12/2019 tem 108 colunas porque foi regravada em 24/08/2020 |

Nenhum campo usado nesta etapa muda de nome ou some. O arquivo não traz o Identificador Nacional de Equipe (INE).

**Códigos.** Rótulos nas tabelas de conversão (`TAB_CNES.zip` de 09/12/2026, `DBF/EQUIPE.dbf` e `CNV/tipoeqpC.cnv`): 22 "EMAD T1", 23 "EMAP", 46 "EMAD T2", 47 "ECD - Equipe de cuidados domiciliares" (o TabNet escreve "EAD"). Os códigos 77 a 81 não têm rótulo (seção 0).

Presença no painel, Brasil, todos os registros:

| Código | Primeira competência | Última | Competências ausentes depois da primeira |
|---|---|---|---|
| 22 | 10/2011 | 10/2026 | 0 |
| 23 | 10/2011 | 10/2026 | 0 |
| 46 | 07/2013 | 10/2026 | 0 |
| 47 | 10/2013 | 10/2026 | 0 |
| 77 | 09/2024 | 10/2026 | 0 |
| 78, 79, 80 | 10/2024 | 10/2026 | 0 |
| 81 | 09/2025 | 10/2026 | 1 |

**Código 46 antes de 07/2013:** zero em todas as competências. O teste completo de ativação posterior à competência está na seção 3.

## 2. Piloto

Já conferido por você. Arquivos: `data/pilot_comparison_program.csv` e `data/pilot_comparison_all_types.csv`.
- Códigos 22, 23 e 46: as 24 células batem.
- Todos os tipos: igualdade exata com "todos os registros" em RJ 12/2011 (2.412), TO 12/2011 (463) e TO 12/2013 (530).
- TO 10/2026: 1.415 registros no arquivo contra 1.410 no TabNet. A diferença inteira está nos códigos 78, 80 e 81, que não têm rótulo.

## 3. Painel e qualidade do cadastro

**Arquivos do painel.**
- `data/panel_mun_month_type.parquet`: município × competência × tipo (22, 23, 46, 47, 77). São 5.571 municípios × 183 competências × 5 tipos, com zeros preenchidos. Colunas: n_records, n_active, n_deact_temp, n_deact_def e n_other (sempre 0).
- `data/mun_type_summary.csv`: por município e tipo, a primeira competência com registro, a primeira com equipe ativa, a menor data de ativação declarada e o número de identificadores.
- `data/ep_program_records.parquet`: os registros dos códigos 22, 23, 46, 47 e 77 a 81.

**Teste da regra de "ativa" nos códigos do programa**, em todo o painel (`logs/active_rule_check.csv`). As contagens são de registros-competência.

| Tipo | Ativas (900001, TP 0, motivo 00) | Desativadas temporárias | Desativadas definitivas | DT_DESAT fora do padrão |
|---|---|---|---|---|
| 22 | 123.370 | 3.414 | 833 | 0 |
| 23 | 91.925 | 2.077 | 957 | 0 |
| 46 | 34.010 | 651 | 2 | 0 |
| 47 | 4.338 | 305 | 204 | 0 |
| 77 | 4.356 | 57 | 0 | 0 |

- **Motivo de desativação mais frequente:** 09 "falta de equipe mínima". Depois vêm 07 "problema com estrutura física", 02 "reorganização da atenção básica" e 08 "supervisão/auditoria".
- **"Ativa" com motivo preenchido:** 2 registros, ambos do código 47 em Rondônia (09 e 10/2026), com DT_DESAT 900001, TP_DESAT 1 e motivo 09. **Nos códigos 22, 23, 46 e 77, nenhum.**
- **Outras inconsistências:** nenhuma desativada sem tipo de desativação e nenhuma desativação anterior à ativação.

**Ativação ou desativação posterior à competência.** São 659 registros com ativação posterior (22: 341; 23: 227; 46: 74; 47: 17) e 140 com desativação posterior. **Todos estão exatamente um mês à frente.** Aparecem em 113 competências de todo o período, não só nos lotes regravados, o que é compatível com uma janela de processamento.

**Equipes desativadas permanecem no arquivo:** 26 meses na mediana, 99 no percentil 90 e 178 no máximo. O TabNet as conta.

**Série nacional contra o TabNet.** Para os tipos 22, 23, 46 e 47, nas 180 competências que o TabNet oferece (falta 09/2025), a soma do painel com todos os registros é **igual ao TabNet em todas as células** (`logs/series_vs_tabnet.csv`).

**Ausências e duplicidades.**
- Nenhum arquivo ausente.
- Nenhuma competência sem os códigos 22 e 23 depois de 10/2011, nem sem o 46 depois de 07/2013.
- Nenhum identificador repetido dentro de um arquivo.
- Nenhum CODUFMUN fora da lista do IBGE, depois da agregação do Distrito Federal.

## 4. Série nacional por tipo (dezembros e 10/2026)

Ativas, com todos os registros entre parênteses. A série mensal completa está em `data/series_national_by_type.csv`.

| Competência | 22 | 23 | 46 | 47 | 77 | Municípios com 22 ativa | Municípios com 46 ativa |
|---|---|---|---|---|---|---|---|
| 12/2011 | 64 (65) | 27 (28) | 0 | 0 | 0 | 22 | 0 |
| 12/2012 | 195 (198) | 95 (98) | 0 | 0 | 0 | 89 | 0 |
| 12/2013 | 341 (352) | 189 (195) | 15 (15) | 1 (1) | 0 | 168 | 14 |
| 12/2014 | 473 (482) | 302 (308) | 63 (63) | 1 (1) | 0 | 249 | 63 |
| 12/2015 | 532 (546) | 346 (360) | 79 (81) | 2 (2) | 0 | 276 | 79 |
| 12/2016 | 549 (569) | 352 (369) | 80 (82) | 2 (3) | 0 | 277 | 80 |
| 12/2017 | 587 (611) | 385 (400) | 94 (95) | 1 (3) | 0 | 310 | 94 |
| 12/2018 | 635 (660) | 423 (442) | 112 (114) | 5 (7) | 0 | 323 | 112 |
| 12/2019 | 667 (687) | 452 (472) | 132 (134) | 4 (6) | 0 | 341 | 132 |
| 12/2020 | 812 (835) | 590 (608) | 202 (204) | 4 (6) | 0 | 422 | 202 |
| 12/2021 | 881 (912) | 683 (705) | 263 (267) | 4 (7) | 0 | 473 | 263 |
| 12/2022 | 956 (994) | 771 (794) | 321 (331) | 80 (83) | 0 | 526 | 319 |
| 12/2023 | 995 (1.041) | 834 (862) | 370 (381) | 82 (91) | 0 | 542 | 365 |
| 12/2024 | 1.059 (1.099) | 887 (911) | 422 (430) | 79 (83) | 69 (69) | 559 | 419 |
| 12/2025 | 1.103 (1.138) | 932 (957) | 466 (476) | 74 (84) | 220 (223) | 582 | 463 |
| 10/2026 | 1.128 (1.166) | 955 (981) | 483 (495) | 91 (101) | 234 (238) | 592 | 479 |

## 5. Datas de adoção por município, saídas e reentradas (item 4)

**Definições.**
- **Presença em um mês:** pelo menos uma equipe 22 ou 46 *ativa* no município.
- **Datas por município** (`data/mun_adoption_dates.csv`): primeira competência com 22 ou 46 ativa; primeira com qualquer equipe ativa do programa (22, 23, 46, 77); e as mesmas datas contando todos os registros. A primeira data de 22 ou 46 muda em 9 municípios entre as duas contagens. Há 2 municípios com registro que nunca tiveram equipe ativa.
- **Saída com lacuna mínima g** (g = 1, 3, 6 ou 12 meses): g meses seguidos ou mais sem presença, depois da primeira presença.
  - Se a lacuna chega a 10/2026, é saída sem reentrada.
  - Se a lacuna chega a 10/2026 com menos de g meses, é censurada e não conta.
- **Tipo de saída:** "registro desativado" se o município ainda tem registro 22 ou 46 no primeiro mês da lacuna; "registro ausente do arquivo" se não tem.
- **Eventos:** `data/mun_exit_events_2246.csv`.
- **Universo:** 5.571 municípios do IBGE, dos quais 1.651 tinham 20 mil habitantes ou mais no Censo 2010.

**Coortes por ano (22 ou 46 ativa).** A linha de 2026 vai até 10/2026.

| Ano | Entradas | Acumulado | Ainda não tratados | Entradas, ≥20 mil | Acumulado, ≥20 mil | Ainda não tratados, ≥20 mil | Entradas, qualquer equipe do programa |
|---|---|---|---|---|---|---|---|
| 2011 | 22 | 22 | 5.549 | 22 | 22 | 1.629 | 22 |
| 2012 | 67 | 89 | 5.482 | 66 | 88 | 1.563 | 67 |
| 2013 | 95 | 184 | 5.387 | 94 | 182 | 1.469 | 97 |
| 2014 | 135 | 319 | 5.252 | 127 | 309 | 1.342 | 133 |
| 2015 | 42 | 361 | 5.210 | 39 | 348 | 1.303 | 43 |
| 2016 | 14 | 375 | 5.196 | 13 | 361 | 1.290 | 14 |
| 2017 | 46 | 421 | 5.150 | 43 | 404 | 1.247 | 46 |
| 2018 | 31 | 452 | 5.119 | 28 | 432 | 1.219 | 31 |
| 2019 | 49 | 501 | 5.070 | 42 | 474 | 1.177 | 49 |
| 2020 | 145 | 646 | 4.925 | 124 | 598 | 1.053 | 151 |
| 2021 | 109 | 755 | 4.816 | 96 | 694 | 957 | 112 |
| 2022 | 116 | 871 | 4.700 | 96 | 790 | 861 | 118 |
| 2023 | 66 | 937 | 4.634 | 53 | 843 | 808 | 68 |
| 2024 | 67 | 1.004 | 4.567 | 53 | 896 | 755 | 143 |
| 2025 | 68 | 1.072 | 4.499 | 55 | 951 | 700 | 229 |
| 2026 | 36 | 1.108 | 4.463 | 29 | 980 | 671 | 76 |

- **Nunca tratados até 10/2026:** 4.463 municípios no total e 671 entre os de 20 mil habitantes ou mais.
- **Entradas com qualquer equipe do programa:** o salto de 2024–2025 vem do código 77 (seção 8).

**Saídas e reentradas por ano, por lacuna mínima** (saídas / reentradas):

| Ano | g = 1 | g = 3 | g = 6 | g = 12 |
|---|---|---|---|---|
| 2011 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| 2012 | 6 / 6 | 0 / 0 | 0 / 0 | 0 / 0 |
| 2013 | 11 / 8 | 4 / 1 | 3 / 1 | 2 / 0 |
| 2014 | 20 / 16 | 8 / 5 | 5 / 1 | 3 / 1 |
| 2015 | 19 / 20 | 4 / 5 | 2 / 3 | 2 / 1 |
| 2016 | 32 / 20 | 15 / 4 | 10 / 1 | 6 / 1 |
| 2017 | 32 / 32 | 15 / 15 | 6 / 6 | 5 / 1 |
| 2018 | 25 / 26 | 8 / 9 | 4 / 3 | 2 / 3 |
| 2019 | 41 / 30 | 10 / 5 | 6 / 2 | 4 / 0 |
| 2020 | 23 / 28 | 9 / 6 | 5 / 4 | 2 / 2 |
| 2021 | 29 / 32 | 12 / 16 | 6 / 7 | 2 / 2 |
| 2022 | 33 / 24 | 15 / 6 | 12 / 4 | 8 / 1 |
| 2023 | 35 / 28 | 18 / 12 | 14 / 8 | 9 / 5 |
| 2024 | 36 / 38 | 11 / 11 | 5 / 8 | 3 / 2 |
| 2025 | 22 / 22 | 13 / 13 | 9 / 6 | 7 / 4 |
| 2026 | 28 / 18 | 11 / 6 | 7 / 4 | 0 / 2 |
| **Municípios com pelo menos 1 saída** | 289 | 135 | 86 | 53 |

Dos 1.108 municípios que já tiveram equipe, 1.064 estão tratados em 10/2026.

**Como as saídas acontecem.**
- **Lacuna mínima de 1 mês:**
  - registro ausente do arquivo: 312 com reentrada e 30 sem;
  - registro desativado: 36 com reentrada e 14 sem.
- **Lacuna mínima de 12 meses:**
  - registro ausente: 17 com reentrada e 20 sem;
  - registro desativado: 8 com reentrada e 10 sem.

A maioria das saídas é desaparecimento do registro, não desativação declarada. Uma definição de desligamento só por DT_DESAT perderia a maior parte delas.

Das 392 saídas com lacuna mínima de 1 mês, 183 duram exatamente 1 mês. Não há mais de 6 numa mesma competência, o que não indica falha de arquivo.

## 6. Porte (item 6)

Municípios com equipe 22 ou 46 ativa, por faixa de população. Duas classificações:
- Censo 2010: tabela 1378 do Sistema IBGE de Recuperação Automática (SIDRA), variável 93;
- estimativa do IBGE do ano do corte: tabela 6579, variável 9324.

Faixas: menos de 20.000; 20.000 a 39.999; 40.000 a 99.999; 100.000 ou mais. Em cada célula: municípios com equipe / municípios na faixa (%). Arquivo: `data/size_band_by_cut.csv`. Não há estimativa de salto no limiar.

| Faixa | 12/2011 Censo | 12/2011 estim. | 12/2012 Censo | 12/2012 estim. | 12/2013 Censo | 12/2013 estim. | 12/2016 Censo | 12/2016 estim. |
|---|---|---|---|---|---|---|---|---|
| Até 20 mil | 0 / 3.914 | 0 / 3.902 | 1 / 3.914 (0,03%) | 1 / 3.904 (0,03%) | 1 / 3.914 (0,03%) | 0 / 3.851 | 9 / 3.914 (0,2%) | 7 / 3.811 (0,2%) |
| 20 a 40 mil | 0 / 892 | 0 / 896 | 0 / 892 | 0 / 895 | 15 / 892 (1,7%) | 14 / 912 (1,5%) | 85 / 892 (9,5%) | 77 / 930 (8,3%) |
| 40 a 100 mil | 1 / 476 (0,2%) | 1 / 481 (0,2%) | 19 / 476 (4,0%) | 19 / 483 (3,9%) | 56 / 476 (11,8%) | 53 / 509 (10,4%) | 113 / 476 (23,7%) | 114 / 520 (21,9%) |
| 100 mil ou mais | 21 / 283 (7,4%) | 21 / 286 (7,3%) | 69 / 283 (24,4%) | 69 / 288 (24,0%) | 109 / 283 (38,5%) | 114 / 298 (38,3%) | 150 / 283 (53,0%) | 159 / 309 (51,5%) |

**Municípios sem população:**
- pelo Censo 2010: 6, criados depois do Censo;
- pela estimativa: 6 em 2011 e 1 em 2012, 2013 e 2016.

Nenhum deles tinha equipe.

**Mudança de faixa em relação ao Censo 2010:** 27 municípios em 2011, 40 em 2012, 133 em 2013 e 218 em 2016. O salto de 2013 coincide com uma quebra na série de estimativas: o total nacional passa de 193,9 milhões em 2012 para 201,0 milhões em 2013.

O padrão por faixa segue a sequência das normas: 2.527/2011 (100 mil ou mais), 1.533/2012 (40 mil ou mais) e 963/2013 (20 mil ou mais).

**Ausência de primeiro estágio em 2011 e 2012.** O estudo de 2019 usa o limiar de 20 mil habitantes como fonte de variação do tratamento em 2011, 2012 e 2013. A tabela acima mostra que, em 12/2011 e em 12/2012, **nenhum município de 20 a 40 mil habitantes tinha equipe**: 0 de 892 pelo Censo 2010; 0 de 896 e 0 de 895 pela estimativa do ano. A probabilidade de tratamento não muda no limiar nesses dois anos: é zero dos dois lados. Em faixas estreitas em torno do limiar, pelo Censo 2010 (`data/size_narrow_bands_2011_2013.csv`, script `R/16_design_inputs.R`):

| Faixa (Censo 2010) | Municípios | Com equipe 22 ou 46 em 12/2011 | Em 12/2012 | Em 12/2013 |
|---|---|---|---|---|
| 10 a 15 mil | 883 | 0 | 0 | 0 |
| 15 a 20 mil | 518 | 0 | 0 | 1 (0,2%) |
| 20 a 25 mil | 365 | 0 | 0 | 5 (1,4%) |
| 25 a 30 mil | 216 | 0 | 0 | 2 (0,9%) |
| 30 a 40 mil | 311 | 0 | 0 | 8 (2,6%) |

- A contagem é a mesma com equipes ativas e com todos os registros.
- Em 2013 há diferença no limiar, mas pequena: 0,2% logo abaixo e 1,4% logo acima.
- É descrição, sem regressão; não estima o salto.

## 7. Inserção tardia (condição 8)

**Método.** Para cada competência M e cada município × tipo (22, 23, 46), comparo:
- as equipes ativas no arquivo de M (observado);
- as equipes reconstruídas para M a partir de um arquivo posterior L: registros de L com DT_ATIVA ≤ M e DT_DESAT > M ou igual a 900001.

L assume dois valores: M + 12 meses e 10/2026. O lote de regravação é o do arquivo de M (data mais frequente no FTP entre as 27 UFs). As contagens são de equipe-meses.
- **Inserção retroativa:** a reconstrução supera o observado numa célula. É uma equipe que entrou depois de M com ativação até M.
- **Perda ou redatação:** o observado supera a reconstrução.

| Lote do arquivo de M | Competências | Observado | Inserção retroativa (L = M + 12) | Perda ou redatação (L = M + 12) | Inserção retroativa (L = 10/2026) | Perda ou redatação (L = 10/2026) |
|---|---|---|---|---|---|---|
| Regravado em 04/06/2014 (10/2011 a 05/2012) | 8 | 819 | 134 (16,4%) | 152 (18,6%) | 196 (23,9%) | 336 (41,0%) |
| Regravado em 09/08/2016 | 34 | 17.566 | 925 (5,3%) | 1.087 (6,2%) | 946 (5,4%) | 4.965 (28,3%) |
| Regravado de 11 a 17/08/2016 | 14 | 13.135 | 261 (2,0%) | 637 (4,8%) | 367 (2,8%) | 2.538 (19,3%) |
| Data própria | 113 com L = M + 12; 124 com L = 10/2026 | 187.382 (L = M + 12); 215.219 (L = 10/2026) | 3.056 (1,6%) | 5.847 (3,1%) | 4.137 (1,9%) | 16.009 (7,4%) |

**No nível do município** (equipe 22 ou 46, L = M + 12):

| Lote | Municípios-mês com presença no arquivo | Só a reconstrução indica presença | Só o arquivo indica presença |
|---|---|---|---|
| Regravado em 04/06/2014 | 220 | 33 | 39 |
| Regravado em 09/08/2016 | 6.052 | 265 | 285 |
| Regravado de 11 a 17/08/2016 | 4.870 | 80 | 179 |
| Data própria | 74.531 | 863 | 1.632 |

Arquivos: `data/late_insertion_*.csv` e `data/late_insertion_cells.parquet`.

**Leitura.**
- Arquivo do mês e datas declaradas divergem nos dois sentidos, em 1% a 6% dos equipe-meses nos lotes de 2016 e nos de data própria.
- O lote de 2014 (início do programa) diverge mais, 16% a 19%, mas sobre números pequenos.
- A divergência contra 10/2026 cresce com a distância. Isso é compatível com a renumeração de IDEQUIPE e com reativações que recebem nova data de ativação.
- A regravação não eliminou a inserção retroativa.
- Datar a adoção pelo arquivo do mês ou pelas datas declaradas dá resultados diferentes numa minoria de municípios.

**Defasagem entre a ativação declarada e a primeira aparição de cada IDEQUIPE** (`data/activation_lag_distribution.csv`). Excluí as equipes já presentes no primeiro arquivo lido.

| Lote da primeira aparição | Equipes | Mediana (meses) | Percentil 90 | Aparece 1 mês antes da ativação | 0 | 1 a 3 | 4 a 12 | 13 ou mais |
|---|---|---|---|---|---|---|---|---|
| Regravado em 04/06/2014 | 185 | 0 | 1 | 40,0% | 40,0% | 18,9% | 0,0% | 1,1% |
| Regravado em 09/08/2016 | 840 | 0 | 5 | 27,7% | 41,0% | 19,4% | 8,3% | 3,6% |
| Regravado de 11 a 17/08/2016 | 154 | 0 | 19,7 | 11,7% | 42,2% | 13,6% | 14,9% | 17,5% |
| Data própria | 3.859 | 4 | 85 | 6,9% | 31,7% | 10,6% | 12,0% | 38,8% |

Os 38,8% com defasagem de 13 meses ou mais nos lotes de data própria são, provavelmente em grande parte, renumeração: um identificador novo herda a data de ativação antiga, como em Araguaína. O teste por contagens acima é o confiável. O IDEQUIPE não serve para medir defasagem por equipe ao longo de anos.

## 8. Código 47 e código 77

**Código 47 em 10/2026:** 101 registros (91 ativos) em 80 municípios de 9 UFs. Lista em `data/type47_by_mun_last.csv`; dezembros por UF em `data/type47_by_uf_december.csv`.

| UF | Municípios | Registros | Ativas | Municípios com menos de 20 mil habitantes | Municípios com 22 ou 46 ativa |
|---|---|---|---|---|---|
| SC | 67 | 87 | 81 | 51 | 5 |
| MG | 3 | 3 | 2 | 0 | 2 |
| RJ | 2 | 3 | 3 | 0 | 2 |
| RO | 2 | 2 | 1 | 1 | 0 |
| SP | 2 | 2 | 2 | 1 | 0 |
| AL | 1 | 1 | 0 | 1 | 0 |
| MS | 1 | 1 | 1 | 0 | 1 |
| PI | 1 | 1 | 0 | 1 | 0 |
| PR | 1 | 1 | 1 | 0 | 0 |

- **Trajetória:** em Santa Catarina, o 47 passa de 1 registro em 06/2022 para 16 em 08/2022, 45 em 09/2022 e 74 em 01/2023. Nas demais UFs, fica entre 1 e 3 por UF desde 2013.
- **Onde está, em 10/2026:**
  - 92 registros em centro de saúde ou unidade básica;
  - 2 em hospital geral, 2 em policlínica, 2 em clínica ou centro de especialidade e 2 em central de gestão;
  - 1 em pronto atendimento.
- **Gestão:** todos de esfera municipal, em geral com natureza jurídica 1244 (município).
- **Sobreposição com o programa:** em 70 dos 80 municípios não há equipe 22 ou 46 ativa.

**Leitura, sem busca normativa.** Em 10/2026, o 47 é essencialmente um tipo catarinense de cuidado domiciliar, em unidades básicas de municípios pequenos e fora do Melhor em Casa. Ele atinge municípios que, pelo critério 22 ou 46, seriam "nunca tratados". Se isso contamina o grupo de comparação depende do que o 47 financia; a decisão sobre a busca normativa fica com você.

**Código 77:** 238 registros (234 ativos) em 10/2026, presente desde 09/2024.
- **Porte:** dos 234 municípios com 77 ativo, 233 têm menos de 20 mil habitantes no Censo 2010 e 1 está entre 20 e 40 mil.
- **Sobreposição:** só 2 desses municípios têm 22 ou 46 ativa.
- **Norma:** o padrão é compatível com a Portaria 3.005/2024 (equipe de apoio para reabilitação, até 20 mil habitantes).
- **Consequência:** desde 09/2024, o 77 cria tratamento em municípios abaixo de 20 mil que o critério 22 ou 46 classifica como nunca tratados.

**Códigos 78 a 81 em 10/2026:**

| Código | Registros | Ativas | Municípios | O que o nome das equipes sugere |
|---|---|---|---|---|
| 78 | 58 | 57 | 36 | Cuidados paliativos |
| 79 | 23 | 23 | 17 | Cuidados paliativos, equipe matricial |
| 80 | 29 | 29 | 18 | Acompanhamento psicossocial |
| 81 | 33 | 32 | 29 | Atenção especializada |

## 9. Agrupamento de municípios (item 5)

**Resposta:** os arquivos EP do CNES não mostram os municípios atendidos.
- O único município do registro é o do estabelecimento (CODUFMUN).
- O prefixo de IDEQUIPE coincide com CODUFMUN em 100% dos 13.762.187 registros.
- Nenhum dos 101 campos do leiaute identifica outro município atendido.

Um município agrupado, atendido por equipe sediada no vizinho, aparece como não tratado.

**Fontes que poderiam mostrar o agrupamento** (não resolvidas, como pedido):

| Fonte | O que mostraria | Custo | Situação |
|---|---|---|---|
| Despejo completo do CNES (`BASE_DE_DADOS_CNES_AAAAMM.ZIP`, cerca de 750 MB por competência) | Tabela `rlEstabEquipeMun`; pelo nome, a relação estabelecimento–equipe–município | Ler exige extração parcial de cerca de 1 KB | Em 10/2026 tem 157 bytes descomprimidos, provavelmente só o cabeçalho, ou seja, vazia. Extração recusada pelo controle de permissões. Mesmo que tivesse dados, só cobriria as competências com despejo disponível |
| Portarias de habilitação e anexo da 825/2016 | Município habilitado; nas habilitações por agrupamento, o texto pode listar os municípios | Centenas de portarias para a série | O anexo da 825/2016 foi lido: lista só o município proponente (coluna "Proponente": municipal ou estadual), sem os municípios agrupados |
| Produção ambulatorial de atenção domiciliar no Sistema de Informações Ambulatoriais (SIA), com o município de residência do paciente | Municípios efetivamente atendidos por estabelecimento | Download médio. Antes, **é preciso confirmar no leiaute do SIA** que o arquivo existe e traz a residência; ainda não confirmei | São dados de produção, próximos do desfecho; a decisão é sua |

**Medidas indiretas.**
- Equipe 22 ou 46 ativa em município abaixo de 20 mil era rara: 9 municípios em 12/2016.
- Na planilha de 2026, as 389 equipes 46 estão em 389 municípios diferentes.

Não há sinal de que o agrupamento torne imensurável a exposição dos municípios de 20 a 40 mil: eles são elegíveis sozinhos desde a Portaria 963/2013, e a equipe é registrada no próprio município. O problema provável é outro: municípios abaixo de 20 mil, atendidos por um vizinho, aparecem como não tratados. O tamanho desse problema é desconhecido.

## 10. SAMU e UPA (item 7)

**Identificação.** Pelo tipo de estabelecimento: campo TP_UNID nos arquivos ST e EP, tabela `CNV/TP_ESTAB.CNV`.

| Serviço | TP_UNID | Rótulo | Primeira competência no TabNet "Estabelecimentos" | Quantidade nessa competência |
|---|---|---|---|---|
| Serviço de Atendimento Móvel de Urgência (SAMU), veículos | 42 | Unidade móvel de nível pré-hospitalar na área de urgência | 08/2005 (início da série; censurado à esquerda) | 196 |
| SAMU, regulação | 76 | Central de regulação médica das urgências | 01/2012 | 123 |
| Unidade de Pronto Atendimento (UPA) e outros prontos atendimentos | 73 | Pronto atendimento | 08/2010 | 136 |

**UPA.** Não é um tipo próprio de estabelecimento: identifica-se dentro do tipo 73 pela habilitação. O despejo completo traz a tabela `tbSubGruposHabilitacao`, mas os códigos de habilitação de UPA não foram verificados. Antes de 08/2010, UPAs podem estar nos tipos 20 ("pronto socorro geral") ou 21 ("pronto socorro especializado"); também não verificado.

Fonte: `data-raw/tabnet/samu_upa_establishment_types_2005_2013.csv`, script `R/13_samu_upa_tabnet.R`. Não construí série.

**Outros registros relacionados.**
- Atenção domiciliar fora das equipes: o tipo 77 "Serviço de atenção domiciliar isolado (home care)" existe desde 07/2012, com 18 estabelecimentos nessa competência e 163 em 12/2013.
- O `TAB_CNES` traz tabelas de regiões de SAMU por município para BA, PE e SP (`SSAMUBA.CNV`, `SSAMUPE.CNV`, `SSAMUSP.CNV`).

## 11. Validação

Diferença = CNES menos a fonte externa. O sinal esperado foi declarado antes do cálculo: positivo para habilitação × cadastro. Ressalva: eu já tinha visto os totais do TabNet de 10/2026 e de 12/2025.

| Comparação | Fonte externa | CNES, ativas (diferença; %) | CNES, todos os registros (informativo) | Tolerância | Resultado |
|---|---|---|---|---|---|
| Piloto × TabNet | — | 24/24 células iguais | Todos os tipos iguais, exceto códigos sem rótulo | Zero | Atende |
| Série nacional × TabNet (adicional) | 180 competências × 4 tipos | — | 0 diferenças | Zero | Atende |
| Planilha 2026 × CNES 10/2026, tipo 22 | 960 | 1.128 (+168; +17,5%) | 1.166 (+206) | ±5% | **Não atende**; sinal esperado |
| Idem, 23 | 790 | 955 (+165; +20,9%) | 981 (+191) | ±5% | **Não atende**; sinal esperado |
| Idem, 46 | 389 | 483 (+94; +24,2%) | 495 (+106) | ±5% | **Não atende**; sinal esperado |
| Idem, 77 | 27 | 234 (+207; +766,7%) | 238 (+211) | ±5% | **Não atende**; o sinal é o esperado, a magnitude não |
| Municípios da planilha com equipe ativa do mesmo tipo no CNES | 22: 520; 23: 712; 46: 389; 77: 27 | 22: 99,2%; 23: 99,7%; 46: 99,5%; 77: 81,5% | — | ≥95% | Atende em 22, 23 e 46; **não atende em 77** |
| Inverso: municípios com equipe ativa no CNES fora da planilha | — | 22: 76 de 592; 23: 119 de 829; 46: 92 de 479; 77: 212 de 234 | — | Informado | — |
| Souza et al. 2026 (habilitação) × CNES 12/2025: equipes de atenção domiciliar (22 + 46) | 1.346 | 1.569 (+223; +16,6%) | 1.614 | ±5% | **Não atende**; sinal esperado |
| Idem: equipes de apoio (23) | 794 | 932 (+138; +17,4%) | 957 | ±5% | **Não atende**; sinal esperado |
| Idem: municípios | 985 | 1.050 (+65; +6,6%) | 1.062 | ±5% | **Não atende**; sinal esperado |
| Estudo de 2019 | Texto conferido: "23 dos 5.570 municípios" em 2011, 90 em 2012, 184 em 2013; fonte CNES; tipos e mês não informados | 2011 / 2012 / 2013. Estoque de dezembro com 22 ou 46: 22 / 89 / 181. Qualquer mês do ano: 22 / 89 / 184. Incluindo 23: 22 / 89 / 183 (dezembro) e 22 / 89 / 186 (qualquer mês) | 22 ou 46, dezembro: **23 / 90 / 183**; qualquer mês: 23 / 90 / 185 | Nenhuma: comparação descritiva | Sem julgamento. A variante mais próxima, entre as oito calculadas, é o estoque de dezembro com **todos os registros** de 22 ou 46: igual em 2011 e 2012, −1 em 2013. Ela foi identificada depois de ver os resultados, então não vale como teste. Explicação possível para o −1, não verificável: o arquivo de 12/2013 foi regravado em 09/08/2016, provavelmente depois da coleta dos autores (a versão da ANPEC é de 2017) |
| Anexo da Portaria 825/2016 × CNES 12/2015 (competência que o art. 42 da portaria nomeia como base) | 515 EMAD tipo 1, 82 tipo 2, 325 EMAP, em 345 linhas de município × proponente; soma conferida com a linha de total da página | 22: 532 (+17; **+3,3%**). 23: 346 (+21; **+6,5%**). 46: 79 (−3; **−3,7%**) | 22: 546; 23: 360; 46: 81 | ±10% | **Atende** nos três tipos |
| Idem × CNES 04/2016 (comparação aprovada antes de ler o anexo) | Idem | 22: 544 (**+5,6%**). 23: 351 (**+8,0%**). 46: 82 (**0,0%**) | 22: 557; 23: 364; 46: 83 | ±10% | **Atende** nos três tipos |
| Idem, por município (12/2015) | Municípios do anexo: 22: 258; 23: 282; 46: 82 | Com equipe ativa do mesmo tipo no CNES: 257 (99,6%); 280 (99,3%); 76 (92,7%). Municípios com ativa fora do anexo: 19; 9; 3 | — | Informado | O cadastro coincide com a habilitação de 2015 quase município a município |
| Cavalcante 2021 | Universo de 1.586 municípios de 20 a 150 mil habitantes "a partir do Censo de 2010"; fonte: histórico de habilitação enviado pelo Ministério (12/2011 a 06/2020), contagem anual com ao menos uma equipe: 1 / 24 / 74 / 184 / 217 / 222 / 251 / 273 / 298 (2011–2019); 19 municípios com interrupção | **Universo não reproduzido**: o Censo 2010 dá 1.474 municípios nessa faixa (estimativas de 2011 a 2016: 1.486 a 1.567). No universo de 1.474, estoque de dezembro com 22, 23 ou 46 ativa: 4 / 32 / 94 / 199 / 236 / 237 / 272 / 300 / 330. De 2014 a 2019: +8,2%, +8,8%, +6,8%, +8,4%, +9,9%, +10,7%. Interrupções (série anual de dezembro): 28 em 346 municípios já tratados | Dezembro: 5 / 33 / 96 / 201 / 237 / 239 / 277 / 303 / 335 | ±10% | Dentro de ±10% de 2014 a 2018; fora em 2019 (+10,7%) e nos anos iniciais, de contagens pequenas. Sinal positivo, o esperado contra habilitação. Comparação fraca: o universo publicado não é reproduzível. EMAD tipo 2 bate quase exatamente (2019: 110 contra 109); o excesso vem do tipo 1 e da EMAP |
| Albuquerque 2025 | 6.389 observações município-ano no grupo tratado (nota da Tabela 2); tratamento absorvente a partir do "ano que iniciou o programa", CNES, 2011–2024 | Com 22 ou 46 ativa, dezembro: 6.894 (**+7,9%**); qualquer mês: 6.937 (**+8,6%**). Com 22, 23 ou 46: 6.959 a 7.005 | 6.944 a 7.024 (+8,7% a +9,9%) | ±10% | **Atende** em todas as variantes, com sinal positivo. A tese não informa tipos de equipe nem perda de observações; o total de observações (87.573) é menor que 5.571 × 16 anos, o que sugere observações descartadas |

**Decomposição exigida pela condição 6** (planilha × CNES 10/2026, ativas). Arquivos: `data/validation_sheet2026_by_uf.csv`, `data/validation_sheet2026_by_mun.csv` e a lista `data/validation_cnes_active_not_in_sheet.csv`.

| Tipo | Excesso em municípios fora da planilha | Excesso em municípios da planilha | Municípios da planilha sem ativa no CNES |
|---|---|---|---|
| 22 | +85 (81 municípios) | +88 (41 com mais equipes no CNES, 2 com menos, 473 iguais) | −4 (4 municípios) |
| 23 | +122 (131) | +46 (22 com mais) | −2 |
| 46 | +95 (98) | +1 | −2 |
| 77 | +212 (216) | 0 | −5 |

**Porte dos municípios com equipe ativa fora da planilha** (Censo 2010):
- tipo 22: os 76 têm 20 mil habitantes ou mais;
- tipo 46: 59 dos 92 estão entre 20 e 40 mil;
- tipo 77: 211 dos 212 têm menos de 20 mil.

**Por UF**, somando 22, 23 e 46, as maiores diferenças estão em SP (+67), BA (+64), PE (+40) e MG (+33). As 27 UFs têm diferença positiva.

**Casamento de nomes:** "Açu" (RN), na planilha, não casou com a lista do IBGE. Essa 1 equipe fica fora da decomposição por município, mas entra nos totais por tipo.

**Leitura.**
- As ativas passam de +5% em todos os tipos, contra a planilha e contra Souza 2026. O sinal é o esperado.
- A diferença está localizada:
  - nos tipos 23, 46 e 77, quase toda em municípios ausentes da planilha;
  - no 22, metade em municípios ausentes e metade em equipes a mais em municípios presentes.
- Isso é compatível com equipes cadastradas sem habilitação federal ou à espera dela. Não está verificado: verificar exige uma fonte de habilitação com data, fora desta etapa.
- Há também uma diferença de calendário. A referência provável da planilha é 11/2026, e o CNES mais recente é de 10/2026. A data de 11/2026 é inferência: o total da planilha é igual ao divulgado pelo Ministério em 27/11/2026. O conteúdo da planilha não tem data, e os metadados do arquivo indicam criação em 24/11/2026.
- **A divergência cresce com o tempo.** Contra o anexo da 825/2016 (habilitação de 12/2015), as ativas ficam de −3,7% a +6,5%, e 99% dos municípios do anexo têm a equipe no CNES. Contra a habilitação de 2025–2026, ficam de +16,6% a +24,2%. O cadastro é fiel à habilitação no início do período e se afasta dela depois, o que é compatível com equipes cadastradas à espera de habilitação ou custeadas sem recurso federal, acumuladas nos últimos anos.
- **Pela regra do prompt: a divergência acima da tolerância em 2025–2026 tem explicação localizada, mas não comprovada.**
- **Situação da série do CNES como medida de habilitação:**
  - **validada até 2016**, dentro de ±10%, contra o anexo da Portaria 825/2016;
  - **desconhecida em 2017–2019**, com indício de divergência de cerca de 10%: o CNES fica 8,4%, 9,9% e 10,7% acima da série de Cavalcante nesses anos, em universo que não consegui reproduzir;
  - **divergente em 2025–2026**, de +16,6% a +24,2%.

## 12. Problemas de qualidade

1. **"Ativo" no TabNet não é equipe ativa.** O TabNet conta as desativadas, que permanecem no arquivo por 26 meses na mediana.
2. **IDEQUIPE é renumerado.** Não serve como chave de equipe ao longo de anos, e o arquivo não traz o INE.
3. **Distrito Federal.** O DF aparece por região administrativa (12 códigos) e foi agregado em Brasília.
4. **Códigos sem rótulo.** Os códigos 77 a 81 não têm rótulo nas tabelas do TabNet, que os descarta sem aviso.
5. **"Ativa" com motivo no 47.** São 2 registros, ambos em Rondônia.
6. **Saídas sem data de desativação.** As saídas são, na maioria, desaparecimento do registro.
7. **Datas um mês à frente.** Ativação ou desativação um mês após a competência: 659 e 140 registros, sempre +1 mês.
8. **Arquivo do mês × datas declaradas.** Divergem em 1% a 6% dos equipe-meses; no lote de 2014, que é pequeno, a divergência é de 16% a 19%.
9. **Falta 09/2025 no TabNet.** A competência existe no FTP.
10. **Leiaute.** Há três leiautes, sem mudança em campo usado.

## 13. O que ficou incerto

- **Validação externa:** documento de Souza et al. 2026 sem endereço; universo de Cavalcante não reproduzível; 1 município de diferença no estudo de 2019 em 2013.
- **Extração do despejo do CNES bloqueada:** rótulos oficiais dos códigos 77 a 81 e conteúdo de `rlEstabEquipeMun`.
- **Excesso do CNES sobre a habilitação:** se é cadastro sem habilitação ou planilha incompleta.
- **Código 47:** o que é o 47 catarinense.
- **Agrupamento:** tamanho do subregistro de municípios abaixo de 20 mil atendidos por vizinhos.
- **"Status ATIVO":** se é o status do estabelecimento ou do registro.
- **UPA:** identificação pela habilitação e situação antes de 08/2010.

## 14. O que esta etapa permite fixar da seção 10 do passo 0 (opções, sem fixar)

| Item | Opção | Prós | Contras |
|---|---|---|---|
| Fonte e data do tratamento | (a) CNES, arquivo do mês | Disponível em todo o período; igual ao TabNet; reproduzível | Inclui equipes sem habilitação (de +17% a +24% sobre a habilitação em 2025–2026) |
| | (b) CNES, datas declaradas reconstruídas de arquivo posterior | Corrige a inserção retroativa | A data depende do arquivo escolhido; a renumeração gera datas antigas |
| | (c) Portaria de habilitação | Corresponde ao financiamento federal | Não há série pronta; o anexo da 825/2016 dá só um ponto |
| Códigos | (a) 22 ou 46 | Equipe de atenção; o 46 só existe desde 07/2013 (porte da 963/2013) | Ignora o 77 (municípios abaixo de 20 mil desde 09/2024) e o 47 |
| | (b) 22, 23, 46 e 77 | Captura apoio e reabilitação | O 23 depende de 22 ou 46 na regra; o 77 cria tratados novos e pequenos depois de 2024 |
| | (c) Como (a), com 47 e 77 tratados como contaminação do controle | Explícito | Exige decisão sobre o 47 |
| Contagem | Só ativas (DT_DESAT = 900001) | Mede a equipe em funcionamento | — |
| | Todos os registros | Reproduz o TabNet e, possivelmente, o estudo de 2019 ("90") | Inclui equipes desativadas que continuam no arquivo |
| Desligamentos | Lacuna mínima de 1, 3, 6 ou 12 meses; tratamento absorvente ou com saídas | Com lacunas longas, as saídas são poucas (53 municípios com lacuna de 12 meses) | Com lacuna de 1 mês, 289 municípios saem, a maioria por ausência de registro durante 1 mês |
| Universo | (a) Todos os 5.571 | Máximo | Abaixo de 20 mil quase não há tratados antes de 2024; agrupados podem ser falsos controles |
| | (b) 20 mil ou mais no Censo 2010 (1.651) | 980 tratados e 671 nunca tratados; coincide com a elegibilidade | Exclui o 77 |
| | (c) Faixas de elegibilidade por ano normativo | Segue as portarias | Mais complexo; até 218 municípios mudam de faixa entre o Censo e a estimativa |
| Comparação disponível | Nunca tratados (671 com 20 mil ou mais) e ainda não tratados | Adoção escalonada, com entradas em todos os anos de 2011 a 2026; não se aplica o critério de parada | Poucas entradas em 2015–2016 (42 e 14) |
| Frequência | Município-mês | A exposição é mensal e não há lacunas de arquivo | Divergência de 1 mês na data é comum |
| | Município-ano | Absorve a divergência de 1 mês | — |
| Janela e 2020–2021 | A adoção acelera em 2020–2022 (145, 109 e 116 entradas) | — | Confunde-se com a pandemia; é preciso decidir janela e tratamento desse período |
| SAMU e UPA | Identificáveis por TP_UNID (42, 76, 73) e por habilitação | Permitem usar como covariável ou excluir municípios | UPA depende da habilitação, não verificada |
| Tolerância da reprodução | — | — | As ativas falham em +5% contra a habilitação; reavaliar a tolerância ou a fonte do tratamento antes de fixar |

## 15. Arquivos e reprodução

Scripts em `R/`, executados a partir da raiz do projeto:

| Script | O que faz |
|---|---|
| `00_setup.R` | Configuração |
| `01_download_cnes.R phase_a` / `phase_b` | Download paralelo, 8 conexões, idempotente |
| `02_tabnet_client.R` | Cliente do TabNet |
| `03_pilot_tabnet.R` | Piloto |
| `04_tabnet_national_series.R` | Série nacional do TabNet |
| `05_download_ibge.R` | SIDRA e lista de municípios, requisições paralelas |
| `06_read_ep.R` | Leitura paralela, 18 processos, 113 s |
| `07_build_panel.R` | Painel |
| `08_adoption_dates.R` | Datas de adoção |
| `09_size_descriptive.R` | Porte |
| `10_late_insertion.R` | Inserção tardia |
| `11_validation.R` | Validação |
| `12_type47_and_codes.R` | Código 47 e códigos 77 a 81 |
| `13_samu_upa_tabnet.R` | SAMU e UPA |
| `14_validation_portaria825.R` | Anexo da Portaria 825/2016 × CNES 12/2015 e 04/2016 |
| `15_validation_theses.R` | Estudo de 2019, Cavalcante 2021 e Albuquerque 2025 |
| `16_design_inputs.R` | Insumos do passo 3, só com dados de exposição; gera as faixas estreitas da seção 6 |

- **Dados brutos e intermediários:** em `data-raw/`, fora do controle de versão (`.gitignore`).
- **Painéis e tabelas:** em `data/`.
- **Registros de execução:** em `logs/`.
