# Melhor em Casa: does the home care program pay for itself in reduced hospital use?

Re-estimation of the effect of Brazil's home care program (Programa Melhor em Casa) on hospital use, with public administrative data, 2008–2019. The study it re-examines is Nishimura F, Carrara AF, Freitas CE. Effect of the Melhor em Casa program on hospital costs. Revista de Saúde Pública. 2019;53. DOI 10.11606/s1518-8787.2019053000859.

**Status on 12 December 2026: design fixed, exposure data analysed, no hospital outcome data downloaded or read.** The design will be registered at the Open Science Framework before any hospital outcome file is downloaded; the address of the registration will be recorded here: `[[OSF_URL]]`.

## What is here

| Path | Content | Language |
|---|---|---|
| `docs/passo0_verificacoes.md` | Step 0: documentary checks (the 2019 study, the norms, who has evaluated the program, dose and break-even) | Portuguese |
| `docs/passo1_buscas.md` | Step 1: searches meant to refute the project (prior re-estimations, official evaluations) | Portuguese |
| `docs/passo2_adocao_cnes.md` | Step 2: adoption series built from the National Registry of Health Establishments (CNES) team files, with validation | Portuguese |
| `docs/passo3_fixacao_definicoes.md` | Step 3: the fixed definitions of the design. **Authoritative text of the pre-registration** | Portuguese |
| `prereg/passo3_fixacao_definicoes_EN.md` | English translation of step 3 | English |
| `prereg/osf_secondary_data_preregistration.md` | Answers to the OSF "Secondary Data Preregistration" form | English |
| `prereg/pendencias_antes_do_envio.md` | Checklist before submitting the registration | Portuguese |
| `prompts/` | Prompts given to the artificial intelligence systems at each step | Portuguese |
| `R/` | Scripts, numbered in order of execution | English comments |
| `data/` | Derived tables. Exposure, population and design inputs only; no hospital outcome | — |
| `logs/` | Download and run logs | — |

Changes made on 12 December 2026, before the first commit, when the files were organized:

- The documentary stage was originally called "etapa 1" (stage 1) while the later documents were called "passo" (step). It was renamed "passo 0" (step 0), so that the working documents follow one sequence. The file `etapa1_verificacoes.md` became `docs/passo0_verificacoes.md`, and the expression was replaced in that file, in `docs/passo1_buscas.md`, in `docs/passo2_adocao_cnes.md` and in two comments of `R/16_design_inputs.R`; the single mention of a planned "etapa 2" in the renamed file now reads "passo 2". Nothing else in those documents was changed (14 lines in all). `docs/passo3_fixacao_definicoes.md` was not touched.
- The prompts of steps 1 and 2 (`prompts/01_chat_passo1_buscas.md` and `prompts/02_code_passo2_adocao_cnes.md`) are kept exactly as they were sent. They call step 0 "etapa 1", cite `etapa1_verificacoes.md`, and cite files by the names they had when every document sat in the project root.
- In `R/00_setup.R`, the check of the project root now looks for `R/00_setup.R` instead of a prompt file. Apart from this line and the two comments above, no line of any script was changed.

Change made after the first commit, on 12 December 2026: the prompts were renamed to one numbering by order of use, without any change to their contents; `prompts/README.md` lists the former names, which are the ones cited inside the prompts and in `docs/`.

Not in the repository: `data-raw/` (1.2 GB of files downloaded from public sources by the scripts, and copies of third-party documents) and `references/` (Ministry of Health documents). `R/11_validation.R` reads a Ministry spreadsheet kept in `references/`.

## Design in one paragraph

Staggered difference-in-differences (Callaway and Sant'Anna, 2021, doubly robust) on 1,599 municipalities of 20,000 to 679,000 inhabitants. Treatment: first month with an active home care team (CNES team code 22 or 46). Estimand: effect on the logarithm of hospital days of stay per inhabitant and of hospital spending per inhabitant among residents, mean of years 1 to 3 after adoption, cohorts 2011 to 2016, weighted by population. The estimate is compared with a break-even bound computed by rule from pre-program data. The main claim is one-sided: "the program does not pay for itself" if the lower limit of the 95% interval lies above the negative bound.

## Order of access to outcome data

1. Design freeze (first commit of this repository); two simulations without outcome data, with criterion and scenarios published before they run; registration at the Open Science Framework.
2. Download of the hospital admission files (SIH, reduced files, 2008–2019).
3. Blind check: reads only observations without a team (years before adoption and never-treated municipalities); computes the bounds, the spillover, a pre-treatment mirror of the estimand and its precision; applies a pre-specified rule (proceed, one revision from a closed list, or stop).
4. Main analysis, run once.

Each step is recorded by a dated commit.

## Reproducing the exposure series

R with `tidyverse`, `arrow`, `curl`, `xml2`, `jsonlite`, `readxl`, `stringi`, `microdatasus`, `did` 2.5.1, `DRDID` 1.4.1, `future` and `furrr`. Run the scripts from the project root in numerical order; `R/01_download_cnes.R` and `R/05_download_ibge.R` download the raw files to `data-raw/`. Package versions of the last run are in `logs/session_info.txt`.

## How this project is made

The author defined the research question, chose among the design options at each step, reviewed and approved every document, and is responsible for the content. Artificial intelligence systems (Claude models, by Anthropic, in the Claude app and in Claude Code) carried out the searches, wrote the code, drafted the documents and proposed design options, under his direction. In the working documents, "you" is the author and "I" is the system that wrote the document. There is no other human collaborator. The working documents are published as they were written, with the single renaming described above; the prompts are kept as they were sent.

This is a personal project. It does not represent the author's employer.

## Author

Sidney da Silva Pereira Bissoli. ORCID: [0009-0001-0442-3700](https://orcid.org/0009-0001-0442-3700)

## License

Code: MIT. Documents and derived tables: CC BY 4.0. See `LICENSE.md`.
