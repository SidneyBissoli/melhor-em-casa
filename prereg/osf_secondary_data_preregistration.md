# OSF registration — answers for the "Secondary Data Preregistration" template

Draft of 12 December 2026. Each heading below is one field of the OSF form, in the order of the form. Fields marked `[[...]]` must be filled or confirmed by the author before submission; search for `[[` and make sure none is left.

Files to attach to the registration (files cannot be added or replaced after submission):

- **Attachment A** — `docs/passo3_fixacao_definicoes.md`, the fixed definitions, in Portuguese. Authoritative text. SHA-256 `0e35ad3c2ce4c02835ce4ba1197df24d3dcc79599447615648aa6d66e0ac8a21`.
- **Attachment B** — `prereg/passo3_fixacao_definicoes_EN.md`, English translation of Attachment A.

Where this form and Attachment A differ, Attachment A prevails.

---

## METADATA

### Title

Does Brazil's home care program (Melhor em Casa) pay for itself in reduced hospital use? Staggered difference-in-differences with a break-even bound, 2008–2019

### Description

Observational study with public administrative data from the Brazilian Unified Health System (Sistema Único de Saúde, SUS). It estimates the effect of having an active home care team of the Melhor em Casa program, registered in the National Registry of Health Establishments (Cadastro Nacional de Estabelecimentos de Saúde, CNES), on hospital days of stay and on hospital spending of the residents of the municipality, in years 1 to 3 after adoption, for the municipalities that adopted from 2011 to 2016. The estimator is the doubly robust staggered difference-in-differences of Callaway and Sant'Anna (2021). The estimate is compared with a break-even bound: the effect the program would need for the federal funding of the teams to be offset by lower hospital use. The main claim is one-sided ("the program does not pay for itself") and a null result is as informative as an effect, provided the design excludes effects of relevant size.

The study re-examines the only published causal estimate of the program (Nishimura, Carrara and Freitas, Revista de Saúde Pública 2019;53, DOI 10.11606/s1518-8787.2019053000859), whose regression discontinuity at 20,000 inhabitants has no normative basis in 2011 and 2012.

The registration is made after the exposure data (CNES) were analysed and before any hospital outcome file (Hospital Information System, Sistema de Informações Hospitalares, SIH) was downloaded or read. Outcome data are opened in two stages: a blind check that reads only observations without a team, with a pre-specified decision rule, and then the remaining rows.

Roles: the author defined the research question, chose among the design options at each step, reviewed and approved every document, and is responsible for the content. Artificial intelligence systems (Claude models, by Anthropic, in the Claude app and in Claude Code) carried out the searches, wrote the code, drafted the documents and proposed design options, under his direction. There is no other human collaborator. This is a personal project and does not represent the author's employer.

The authoritative text of the design is Attachment A (in Portuguese; SHA-256 `0e35ad3c2ce4c02835ce4ba1197df24d3dcc79599447615648aa6d66e0ac8a21`); Attachment B is its English translation. Where the answers of this form differ from Attachment A, Attachment A prevails, unless a later dated update of this registration states otherwise. Definitions that appear only in this form (functional form of the covariates, zero outcomes, non-convergence of the propensity score, criterion of the pending simulations) were fixed by the author after Attachment A and are part of the registration.

Repository: `[[REPO_URL]]`, commit `[[COMMIT_HASH]]`.

### Contributors

Sidney da Silva Pereira Bissoli (sole author; ORCID 0009-0001-0442-3700).

### License

CC-By Attribution 4.0 International.

### Subject

Medicine and Health Sciences > Public Health > Health Services Research; Social and Behavioral Sciences > Economics > Health Economics. `[[Confirm against the list OSF offers.]]`

### Tags

Melhor em Casa; home care; Brazil; SUS; hospital admissions; hospital spending; difference-in-differences; staggered adoption; equivalence; break-even; SIH; CNES; secondary data; replication

---

## STUDY INFORMATION

### Research questions

RQ1. In Brazilian municipalities of 20,000 to 679,000 inhabitants that first had an active CNES-registered home care team (team code 22 or 46) from 2011 to 2016, what is the effect of having such a team on (a) hospital days of stay per inhabitant and (b) total value of hospital admission authorizations per inhabitant, among residents, on average over years 1 to 3 after the adoption year?

RQ2. Is that effect at least as large as the break-even bound, that is, the reduction needed for the federal funding of the teams to be offset by lower hospital use, or can effects of that size be excluded?

RQ3. Do untreated municipalities in a health region where another municipality has a team show a change in the same outcomes (spillover), by years of exposure?

RQ4 (replication). Is the published coefficient of Nishimura et al. (2019) reproduced with the specification of that study, and does it survive standard errors clustered by municipality and a first-stage check?

Secondary outcomes for RQ1: admissions per 1,000 inhabitants, mean stay, mean value per admission, and the two primary outcomes among residents aged 60 or more.

### Hypotheses

The study pre-registers a decision rule against a bound, not a point prediction. Let θ be the estimand on the log scale (negative means reduction), L > 0 the break-even bound of the outcome, f the attenuation factor and B̂ the spillover discount (definitions under "Statistical models" and "Effect size").

H1 (directional, spending): the effect on total value per inhabitant is smaller in magnitude than the break-even bound, θ > −f × L. Claim "the program does not pay for itself through hospital spending" if the lower limit of the 95% interval lies above the negative bound, under the two conditions described under "Inference criteria".

H2 (directional, days of stay): the same for days of stay per inhabitant, with the bound L_D, in which an avoided day is valued at the daily rate the Ministry of Health pays for a clinical backup bed.

Opposite claim, also pre-specified: "the effect is at least what is needed for the program to pay for itself" if the upper limit of the 95% interval lies below the negative bound. Every other result is inconclusive.

Expectation, stated before any outcome data: from the published national aggregates and the dose of the program, the plausible effect is about 1.1% of spending and 2.1% of days of stay, well below a break-even of roughly 8.7% of the hospital spending of covered residents (documentary estimate; the bound used in the analysis is computed by rule from 2008–2010 data). The author therefore expects H1 to be supported if the design is precise enough, and is less sure about H2.

No directional hypothesis is registered for RQ3. For RQ4 the criterion is: same sign and estimate inside the published 95% interval.

---

## DATA DESCRIPTION

### Datasets used

1. **SIH/SUS, reduced files of hospital admission authorizations (RD files)**, Ministry of Health (DATASUS). One file per state and month of processing, January 2008 to December 2019: 3,888 files (27 states × 144 months), 9.86 GB by the listing of the DATASUS FTP server on 12 December 2026. Source of all outcomes. Each record is one authorization (Autorização de Internação Hospitalar, AIH) paid by SUS. Fields used: municipality of residence (MUNIC_RES), year and month of processing (ANO_CMPT, MES_CMPT), type of authorization (IDENT), days of stay (DIAS_PERM), bed-days (QT_DIARIAS), total value (VAL_TOT), age, admission and discharge dates.
2. **CNES, team files (EP files)**, DATASUS, monthly, August 2011 to October 2026, all states. Source of the treatment. Already downloaded and analysed (see "Prior knowledge").
3. **Population**: IBGE Censuses of 2000, 2010 and 2022 (SIDRA tables 200, 1378 and 9514), by municipality and age group.
4. **Health regions**: DATASUS conversion table `BR_regsaudmun.cnv`, division of December 2026 (439 regions).
5. **Covariates measured in 2010 or earlier**: SUS beds (CNES bed files, December 2010), coverage of the Family Health Strategy, municipal gross domestic product per capita (IBGE), presence of the mobile emergency service (SAMU) and of an emergency care unit (CNES establishment files). The exact source files will be recorded in the repository before the blind check.
6. **Norms**: monthly federal funding per team (Portarias GM/MS 2.029/2011, 2.527/2011, 1.505/2013) and the daily rate of the clinical backup bed (Portaria GM/MS 2.395/2011, art. 12; Portaria de Consolidação 6/2017, art. 862). Price index: IPCA (IBGE), annual mean.
7. **Validation of the treatment series** (already done): annex of Portaria GM/MS 825/2016, a 2026 Ministry of Health list of accredited teams (spreadsheet, not redistributed in the repository), the DATASUS TabNet tabulator, and the counts published by Nishimura et al. (2019), Cavalcante (2021) and Albuquerque (2025).

### Data availability

Publicly available.

### Data access

No restriction. SIH and CNES files are anonymous microdata published by DATASUS on its public FTP server and TabNet pages; population tables are published by IBGE on SIDRA.

### Data identifiers

- CNES team files: `ftp://ftp.datasus.gov.br/dissemin/publicos/CNES/200508_/Dados/EP/`
- SIH RD files: DATASUS public FTP server, SIH/SUS directory; the exact path and the listing with file sizes will be saved by the download script in the repository.
- IBGE SIDRA: `https://sidra.ibge.gov.br/tabela/200`, `https://sidra.ibge.gov.br/tabela/1378`, `https://sidra.ibge.gov.br/tabela/9514`
- Project repository: `[[REPO_URL]]`

### Access date

CNES team files, population tables, health regions and SIH documentation (layout and conversion tables, `TAB_SIH.zip`): 12 December 2026. SIH RD files: not accessed as of this registration; download planned after it. The date of every later download will be recorded in the repository logs.

### Data collection procedures

SIH records are administrative billing records: hospitals (public and private under contract with SUS) submit one authorization per admission, and long stays generate extension authorizations in consecutive months. The system covers admissions paid by SUS only; admissions paid privately or by health plans are absent. Values are the amounts paid according to the SUS fee schedule, not costs, and exclude incentives paid outside the authorization. Records are subject to late billing and rejection.

CNES is a registry updated monthly by municipal and state managers. In the team files, files before June 2016 were regenerated in batches; the team identifier is not stable over time; a team is taken as active when its deactivation date is empty in the file of the month (`DT_DESAT = 900001`). The registration in CNES is not the same as accreditation by the Ministry or as actual provision of care. The series matches accreditation until 2016 (differences of +3.3%, +6.5% and −3.7% by team type against the annex of Portaria 825/2016, December 2015); the relation after 2016 is unknown.

### Data collection procedures documentation

DATASUS technical documents kept in the repository's ignored raw-data folder and cited by name: `IT_SIHSUS_1603.pdf` (SIH layout), `IT_CNES_1706.pdf` (CNES layout), TabNet technical notes. Step 2 of the project (`docs/passo2_adocao_cnes.md`, in Portuguese) documents the construction and validation of the treatment series.

### Codebook

SIH: `IT_SIHSUS_1603.pdf` and the conversion tables in `TAB_SIH.zip` (`RD2008.DEF`, `IDENT.CNV`). CNES: `IT_CNES_1706.pdf` and `TAB_CNES.zip`. All are public DATASUS documents.

### Codebook documentation

`IDENT.CNV`: 1 is a normal authorization, 5 is long stay (extension). `RD2008.DEF`: the tabulator's "stay" sums DIAS_PERM, "bed-days" sums QT_DIARIAS and "total value" sums VAL_TOT. Section 6 of Attachment A records what was checked and what is still to be checked in pre-treatment data (content of DIAS_PERM and dates in extension authorizations; difference between DIAS_PERM and QT_DIARIAS).

---

## VARIABLES

### Manipulated variables

None. The study is observational.

### Manipulated variables documentation

Not applicable.

### Measured variables

**Treatment.** A municipality is treated from the year of the first month in which it has at least one team of code 22 or 46 (home care teams type 1 and type 2) without a deactivation date in the CNES file of that month. Treatment is absorbing. Cohort g is the adoption year. The estimand is named "effect of having an active team registered in CNES"; it is not the effect of accreditation or of the federal transfer.

**Primary outcomes** (municipality of residence, year of processing, log scale):
1. Days of stay per inhabitant: sum of DIAS_PERM over all authorizations, including extension ones (IDENT = 5), divided by the population of the year.
2. Total value per inhabitant: sum of VAL_TOT over all authorizations, including extension ones, divided by the population of the year.

**Secondary outcomes:** admissions per 1,000 inhabitants (extension authorizations excluded from the count); mean stay (days ÷ admissions); mean value per admission (value ÷ admissions; the outcome of the 2019 study); outcomes 1 and 2 among residents aged 60 or more.

**Denominator.** Resident population by geometric interpolation between Censuses: 2000–2010 for 2008 and 2009; 2010–2022 for 2010 to 2019; same calculation by age group for 60 or more. Annual IBGE estimates are not used, because they break in 2013. Municipalities split off after 2010 are added to the municipality of origin.

**Covariates**, all measured in 2010 or earlier: logarithm of the Census 2010 population; macro-region; SUS beds per 1,000 inhabitants in December 2010; coverage of the Family Health Strategy; gross domestic product per capita; presence of SAMU; presence of an emergency care unit. Functional form: macro-region as indicators of the five regions; beds and coverage in levels; gross domestic product per capita in logarithm; SAMU and emergency care unit as binary indicators of presence in December 2010.

**Spillover exposure.** Exposure year h of an untreated municipality: year of the first month in which another municipality of the same health region has an active team 22 or 46. Exposure time k = t − h. Clean control in year t: municipality without a team until t+1 in a region with no treated municipality until t+1.

**Bounds.** See "Effect size".

### Missing data

Absence of records for a municipality-month in the RD files means no authorization was paid and counts as zero. No outcome value is imputed. The panel is balanced by construction (1,599 municipalities × 12 years). Covariates are expected to be complete for every municipality of the universe; if any value is missing, the rule will be recorded by a dated commit before the blind check and the number of cases reported. Logarithm of zero: no municipality of 20,000 inhabitants or more is expected to have a zero annual total; if any municipality-year has a zero in an outcome, the municipality is excluded from the analysis of that outcome and the count is reported.

### Unit of analysis

Municipality-year, 2008 to 2019, by municipality of residence.

**Universe: 1,599 municipalities**, fixed with exposure and population data only:
- 1,651 municipalities with 20,000 inhabitants or more in the 2010 Census;
- minus 19 that have a team of code 47 or 77 and never had 22 or 46;
- minus 9 that had 47 or 77 before their own adoption of 22 or 46;
- minus 24 above the common support limit (fitted probability of adoption until 2016 of 0.9 or more in a logit on the logarithm of population; the cut falls at 679,000 inhabitants).

Of the 1,599: 337 adopted from 2011 to 2016 (cohorts of the estimand: 17, 57, 89, 123, 38 and 13 municipalities), 111 adopted from 2017 to 2019 (comparison only), 499 adopted after 2019 and 652 never adopted until October 2026.

### Statistical outliers

No observation is removed for its outcome value. The only trimming is the common support rule above, applied before any outcome data. Concentration of weights is reported (effective number of controls; share of the five largest weights).

### Sampling weights

The data are a census of SUS-paid admissions; there are no sampling weights. The analysis is weighted by the Census 2010 population of the municipality, because the question is about the program in the aggregate (total funding against total hospital use). The unweighted analysis ("the typical adopting municipality") is secondary, with its own bound computed by the same rule.

---

## KNOWLEDGE OF DATA

### Prior Publication/Dissemination

The author has no publication, working paper or presentation on this program or with these variables for this question.

Work by others with the same data sources, known to the author before registration: Nishimura, Carrara and Freitas (2019), regression discontinuity at 20,000 inhabitants, logarithm of the value of the admission, 2010–2013, and its conference versions of 2017 and 2018; Albuquerque (2025), doctoral thesis, Universidade Federal do Ceará, Callaway and Sant'Anna estimator on mean hospital stay, 2009–2024 (aggregate effect of −4.45%); Silva (2018), synthetic control in Pernambuco; Cavalcante (2021), dissertation on interruptions of the program; Gabardo et al. (2022), national interrupted time series. A systematic search for other evaluations is documented in `docs/passo0_verificacoes.md` and `docs/passo1_buscas.md` (in Portuguese) in the repository; it found no re-estimation of the 2019 result and no public official impact evaluation.

### Prior knowledge

What is known at registration:

1. **Exposure data: fully analysed.** The CNES team files were downloaded, the adoption series was built and validated, and every count quoted in this registration (cohorts, universe, comparison sets, effective number of controls, spillover exposure, coefficients of the spillover discount) comes from exposure and population data. The design went through three versions with this knowledge.
2. **Outcome data: not opened.** No SIH admission file (RD) has been downloaded to the project. Only the SIH layout and conversion tables were read. No tabulation of hospital outcomes by municipality, by adoption status or by cohort was produced in the project.
3. **Aggregates known.** National SIH totals published for 2022, 2024 and 2025 (admissions, bed-days, total value, admission rate) were used in the documentary stage to compute the dose and the documentary break-even of about 8.7%.
4. **Published estimates known.** The estimates of the studies listed above, including the direction and size of the effects they report.
5. **Simulations.** The estimator was validated against the R package `did` and its interval coverage was simulated, in both cases with simulated outcomes on the real adoption structure. The 93% coverage criterion was written before the simulation ran; the result (lowest coverage 93.75%) is in section 14 of Attachment A.
6. **The author.** The author works professionally with DATASUS data, including SIH, in other projects, and maintains public tools that serve aggregated SIH tables. He has general knowledge of levels and trends of hospital admissions in Brazil. He has never tabulated or inspected hospital outcomes by presence, timing or type of Melhor em Casa teams, nor for the municipalities of this study as a group.
7. **The artificial intelligence systems** used in the project had no access to SIH outcome files. Their general training knowledge of the literature cannot be excluded and is covered by item 4.

Staging of outcome access after registration, each step recorded by a dated commit in the public repository:

- (i) download of the RD files; a script splits the municipality-year panel in two files, one with observations without a team of their own (all years before adoption and never-treated municipalities) and one with observations after adoption;
- (ii) blind check, which reads only the first file (see "Statistical power");
- (iii) decision recorded (proceed, one revision, or stop);
- (iv) the second file is read and the main analysis is run once.

---

## ANALYSES

### Statistical models

**Estimand.** Average effect on the treated of having an active team (22 or 46), on the logarithm of the outcome, averaged over event years 1, 2 and 3 after the adoption year, cohorts 2011 to 2016, population-weighted. Event year 0 is excluded because the team is present in only 50.6% of its months.

**Estimator.** Callaway and Sant'Anna (2021), doubly robust (Sant'Anna and Zhao, 2020), computed cell by cell with `DRDID::drdid_panel` (package `DRDID` 1.4.1), through the project's functions in `R/17_pairwise_did.R`. For cohort g and year t = g + e, e ∈ {1, 2, 3}:
- base year: g − 1;
- treated group: municipalities of cohort g;
- comparison group: all municipalities of the universe that do not adopt until t + 1 (not yet treated and never treated);
- covariates and weights as described under "Variables".

Aggregation: within each event year, cohorts are weighted by their population-weighted size, as in `did::aggte(type = "dynamic")`; the estimand is the simple mean of the three event-year effects. Standard errors come from the influence function, including the estimation of the cohort weights.

The package `did` is not used directly because its anticipation option also moves the base year; the project's functions reproduce `did` 2.5.1 to machine precision under the package's default specification (section 10 of Attachment A). The default `did` result will be reported next to the main one.

**Spillover (RQ3).** Same estimator. Exposure cohorts h from 2011 to 2018; each cell compares municipalities of exposure cohort h still without a team of their own until t + 1 with the clean controls of year t, base year h − 1. ŝ(k) is the population-weighted mean of the cells with t − h = k, for k = 0 to 8; the band "5 or more" pools k = 5 to 8 with the weights of the discount. All definitions are frozen in section 4.3 of Attachment A.

**Spillover discount.** Because the estimator is linear in the outcome, spillover on comparison municipalities shifts the main estimate by B = Σ bₖ s(k), with coefficients bₖ computed from exposure data only (0: +0.012; 1: −0.028; 2: −0.057; 3: −0.073; 4: −0.059; 5 or more: −0.057; sum −0.262). B̂ = Σ bₖ ŝ(k).

**Replication (RQ4).** The specification of Nishimura et al. (2019) as published, then the same specification with standard errors clustered by municipality and with the first stage (share of municipalities with a team just above 20,000 inhabitants; by the exposure data, 0 of 892 municipalities of 20,000 to 40,000 inhabitants had a team in December 2011 and December 2012).

**Items to be fixed after registration, each by a dated commit before the data it concerns are read.** None uses post-adoption outcomes.
- Source files of the covariates and the list of municipalities split off after 2010.
- Definition of the late-billing measure and the checks of DIAS_PERM in extension authorizations (pre-treatment data, blind check).
- Two further simulations without outcome data: interval coverage under noise correlated within health regions, and coverage of the joint interval of θ̂ − B̂. Criterion, fixed at registration, for the interval of the decision rule (larger of the two standard errors) in every scenario: two-sided coverage of at least 93%, and lower limit above the true value in at most 3.5% of the draws (the side that would produce a false "does not pay for itself"). Scenarios, with 2,000 draws each and the seed recorded before the run. (i) Regional noise, interval of θ̂: a component common to the health region in each year, scaled to 10%, 30% and 50% of the noise variance of the municipality of median population, added to municipal noise shapes 1 (independent, homoskedastic, normal) and 5 (the three deviations together) of the simulation already run; 6 scenarios. The regional component is normal; it is independent across years when added to shape 1 and has autocorrelation of 0.5 across years when added to shape 5. (ii) Joint interval of θ̂ − B̂: simulated spillover of zero and of −2% in every year of exposure, on the same two municipal shapes; 4 scenarios. Coverage does not depend on the size of the simulated spillover, because the estimator is linear in the outcome; the second value checks the code. Simulation (ii) is also run with the regional component of (i), at the three levels, with spillover of −2%; 6 more scenarios. The levels of 10%, 30% and 50% were chosen without data, as candidates; the level that counts is selected by a measurement in the blind check (see "Assumption Violation/Model Non-Convergence").
- Parameters of the Rambachan and Roth (2023) sensitivity analysis.

### Effect size

The effect size of interest is the break-even bound, computed by rule and not chosen.

**Spending bound L.** For each municipality of the estimand and each event year 1 to 3: c = federal funding of the active teams (codes 22, 46 and 23, monthly values of the norm in force, months with an active team only, in 2010 reais) ÷ reference spending (the municipality's own total value per inhabitant, mean of 2008 to 2010, in 2010 reais, times the population of the year). L is the weighted mean of −ln(1 − c). Funding enters with factor 1.0.

**Days-of-stay bound L_D.** c_D = funding ÷ (R$ 300 × reference days), where reference days are the municipality's days of stay per inhabitant, mean of 2008 to 2010, times the population of the year, and R$ 300 is the daily rate the Ministry pays for a clinical backup bed (Portaria GM/MS 2.395/2011, art. 12), taken as a ceiling for the value of an avoided day. Funding and daily rate in the nominal values of each year. L_D is the weighted mean of −ln(1 − c_D).

**Attenuation.** The bound is multiplied by f. Today f = 0.964 (the declared activation date precedes the adoption year in 23 municipalities and covers 3.6% of the months of year −1). Late billing enters f if it exceeds 1%. The bound is reduced by B̂ when B̂ is positive.

Both bounds use only data from before every adoption. Their numerical values are the first output of the blind check and will be recorded before any effect estimate. For orientation only, the documentary figure is about 8.7% of the hospital spending of covered residents.

**Plausible effect θp**, used only for the precision rule: 1.1% for spending and 2.1% for days of stay (upper ends of the documentary ranges), converted to the log scale by −ln(1 − c).

### Statistical power

Precision cannot be known before outcome data are read; it is assessed by a blind check with a pre-specified decision rule (section 12 of Attachment A).

**What the blind check reads:** only observations without a team of their own. **What it computes:** the bounds; the spillover estimates ŝ(k), B̂ and its standard error; a pre-exposure trend test; a "mirror" of the estimand before treatment (mean of event years −4, −3 and −2 against year −1, cohorts 2012 to 2016, 320 municipalities, same weights and covariates; for each cohort the comparison group is that of event year 3, the municipalities that do not adopt until g + 4), whose standard error approximates that of the estimand; data checks.

**Decision rule, by primary outcome** (se: larger of the municipality-clustered and region-clustered standard errors of the mirror; se_B: standard error of the discount; m = −B̂ if B̂ is negative, zero otherwise):
- (a) precision: √(se² + se_B²) ≤ (f × L − θp − m) ÷ 2.80, which gives 80% power to claim "does not pay for itself" if the true effect is θp; the version with se alone is also reported;
- (b) mirror: 95% interval of the mirror within ± f × L;
- (c) pre-exposure trend: 95% interval of the mean spillover "effect" in exposure years −4 to −2 against −1 within ± f × L.

Consequences:
- at least one primary outcome meets (a), (b) and (c): the study proceeds without revision;
- none does: one single revision, chosen from a closed list and recorded with date and reason before any estimate of the effect of the program, and the check runs once more. Closed list: (1) unweighted analysis, with the claim restated for "the typical adopting municipality"; (2) covariates, if the failure is in the mirror (add the 2008–2010 mean of the outcome, or remove all); (3) spillover as sensitivity, with the main claim declared conditional on no interference between neighbours;
- after the revision no primary outcome meets the conditions: the study stops as an equivalence study; what remains is the documentary result, and the outcome of the check is recorded in the public repository.

For orientation only: if L were the documentary 8.7%, condition (a) without discount would require a mirror standard error of at most 0.027 log points for spending.

Known from exposure data: with population weights, the 337 treated municipalities have an effective number of 156, and the comparison groups have an effective number of 26 (minimum) to 100 (median) across the 18 cells. Municipalities of 100,000 inhabitants or more hold 76.2% of the treated population and have about 50 effective controls.

### Inference criteria

Intervals are analytical 95% intervals from the influence function. The decision uses the larger of the standard errors clustered by municipality and by health region. The coverage simulation run before registration kept inference analytical (criterion: coverage of at least 93% in every scenario; lowest observed 93.75%). The multiplier 1.96 is replaced by a calibrated one only if a pending simulation fails its criterion, by the rule under "Assumption Violation/Model Non-Convergence".

**Main claim, by primary outcome.** "The program does not pay for itself" in that outcome if both hold:
- without discount: lower limit of the 95% interval of θ̂ above −f × L;
- with discount, only when B̂ is positive: lower limit of the 95% interval of θ̂ − B̂ above −f × L, with the joint standard error of θ̂ and B̂.

"The effect is at least what is needed for the program to pay for itself" if the upper limit of the 95% interval lies below the negative bound. Otherwise the result is inconclusive.

Each claim is a one-sided test at 2.5%; with two primary outcomes, the probability of at least one false claim is at most 5%. The joint claim ("neither through spending nor through beds") requires both outcomes.

Also reported, without being the main claim: two-sided equivalence (whole 95% interval within ± the bound); two-sided test of an effect different from zero with Holm correction across the two primary outcomes. Secondary outcomes: 95% intervals without correction, labelled as such.

If, after the full data are opened, the standard error of the estimand is larger than that of the mirror and the interval does not exclude the bound, the result is "inconclusive", with no further revision.

### Assumption Violation/Model Non-Convergence

- **Interval coverage.** The coverage simulation already run kept inference analytical (criterion and result in sections 10 and 14 of Attachment A; below 93%, inference would have moved to the bootstrap). For the two pending simulations, criterion and scenarios are under "Statistical models". Consequence of a failure:
  - **Measurement.** For each primary outcome, the blind check measures, in observations without a team, the share of the variance of the residuals of the logarithm of the outcome that is common to the health region in each year, after removing municipality and year fixed effects (unweighted; one-way analysis of variance estimator of the intraclass correlation within region-by-year cells; a negative estimate counts as zero).
  - **Scenario that applies.** For an interval simulated with the regional component: the scenario with the smallest simulated regional share equal to or above the measured share, in the worse of the two municipal noise shapes. If the measured share exceeds 50%, a scenario at the measured share is run before any estimate of the effect of the program. For an interval simulated without the regional component: the worst of its scenarios.
  - **Correction.** If the scenario that applies fails the criterion, the multiplier 1.96 of the interval concerned is replaced by the smallest multiplier with which that scenario reaches the nominal level on both conditions (two-sided coverage of 95%, and lower limit above the true value in at most 2.5% of the draws), computed from the same draws. The multiplier never falls below 1.96, and the 2.80 of the precision rule of the blind check becomes that multiplier plus 0.84.
  - **Reported only.** The share of the residual variance common to the state in each year is measured in the same way and reported; it enters no rule.
  - **Limitation.** The simulations speak only for the noise shapes simulated. Shocks common to a whole state are captured by neither clustering of the standard error.
- **Parallel trends.** Assessed before treatment by the mirror (condition b) and, for the spillover, by the pre-exposure trend test (condition c). Failure triggers the single admitted revision. The final analysis reports event-study effects from −4 to +5 and the sensitivity analysis of Rambachan and Roth (2023).
- **Interference.** Measured by RQ3 and discounted from the bound; if the spillover is negative and distinguishable from zero, the claim "does not pay for itself" is restricted to the municipality with a team and an aggregate account including neighbours is reported as secondary.
- **Propensity score.** If the logit of a cell does not converge or produces fitted probabilities of 1 in the comparison group, the cell is estimated with the logarithm of population as the only covariate, and this is reported.
- **Bound hypothesis.** The bound assumes real spending per inhabitant would stay at the 2008–2010 level without the program; after the opening, the bound is recomputed with the growth observed in the comparison group and the difference is shown, without replacing the registered bound.

### Reliability and Robustness Testing

All reported whatever the result; none changes the main claim.

- Comparison group: only health regions without a treated municipality; only never-treated municipalities; default `did`.
- Covariates: adding the 2008–2010 mean of the outcome; no covariates.
- Weighting: unweighted, with its own bound.
- Treatment date: adoption by the declared activation date; base year −2; exclusion of the 66 municipalities with a gap in years 1 to 3; all team records instead of active ones only.
- Funding: factor 0.90 (registration above accreditation).
- Days-of-stay bound: daily rate of R$ 200 (the incentive without the billed part); daily rate corrected by the IPCA since October 2011.
- Spillover discount including the treated municipalities already exposed in the base year (coefficients summing −0.617), and the version that discounts the point estimate of B̂ with the standard error of θ̂ only.
- Denominator: fixed Census 2010 population.
- Frequency and window: municipality-quarter; 2008 to 2025 with 2020–2021 shown separately.
- Concurrent policies: excluding cohorts that gain SAMU or an emergency care unit within 12 months of adoption.
- Model: Poisson pseudo-maximum likelihood on counts.
- Effects by event time, cohort, calendar year and size band (20,000 to 40,000; 40,000 to 100,000; 100,000 or more).
- Secondary reading: days of stay compared with the spending bound, as a necessary condition.

### Exploratory analysis

None is planned. Any analysis not listed in this registration or in Attachment A will be labelled exploratory. Deviations from this registration will be listed in the paper with their reason and date, and recorded as updates to the registration.
