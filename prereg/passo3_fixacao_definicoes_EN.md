# Melhor em Casa — Step 3: fixed definitions (final version, 12 December 2026)

> **English translation of `passo3_fixacao_definicoes.md`.**  
> The Portuguese original is the authoritative text (SHA-256 `0e35ad3c2ce4c02835ce4ba1197df24d3dcc79599447615648aa6d66e0ac8a21`). In case of divergence, the original prevails.  
> In the original, "I" is the artificial intelligence system that drafted the document and "you" is the human author, who took every decision recorded as "your decision".  
> Numbers follow English notation (decimal point, comma as thousands separator). Numbers of Brazilian norms keep their official form (for example, Portaria 2.395/2011). File names, paths and field names are unchanged.

**Status: final version, approved by you on 12 December 2026 with amendments. The definitions below are fixed.** It is version 3 with the amendments; section 1 says where each one went.

- **Outcome data:** no hospital admission, spending or mortality data has been opened.
- **Downloaded in this round, with your authorization:** `TAB_SIH.zip` (6 MB), the conversion tables of the Hospital Information System (Sistema de Informações Hospitalares, SIH), in `data-raw/sih/doc/tab_sih/`.
- **Read in this round, for decision 3:** official text of Portaria 2.395/2011 and of Portaria de Consolidação 6/2017, on Saúde Legis, kept in `data-raw/validation/normas/`.
- **Installed, for decision 8:** R package `did` 2.5.1, with `DRDID` 1.4.1.
- **New numbers:** `R/19_design_inputs_v3.R`, with exposure data only (adoption, Census 2010 population, health regions).

## 1. Where each of your decisions is

| Your decision | Section |
|---|---|
| 1. Main comparison with all not-yet-treated municipalities; spillover measured and discounted from the bound | 4 and 5 |
| 2. One-sided main claim | 8 |
| 3. Bound for days of stay by the opportunity cost of the backup bed | 7 |
| 4. Funding with factor 1.0 in the main analysis | 5 and 7 |
| 5. Plausible effects of 1.1% and 2.1% | 12 |
| 6. Outpatient production not opened | 5 |
| 7. Weighting justified by the question; effective number of controls and precision by size band | 4, 6 and 12 |
| 8. Reproduction of the `did` package | 10 |

**Points I added in version 3, with your answer:**

| Point | Your answer | Section |
|---|---|---|
| 1. Uncertainty of the spillover discount inside the interval | Accepted, with the two conditions | 4.4 and 8 |
| 2. Treated municipalities already exposed inside the discount | Rejected: they stay out of the main discount and become a sensitivity analysis, reported separately | 4.4 and 5 |
| 3. Spillover inside the blind check | Accepted, with the exposure definition, the bands of k, the estimator and the pre-exposure trend test frozen | 4.3 and 12 |
| 4. Daily rate in the nominal value of the year | Accepted | 7.2 |

**Your amendments:**

| Amendment | Section |
|---|---|
| a) Rule (a) of the blind check reported in both forms; new admitted revision: "spillover as sensitivity" | 12 |
| b) Backup-bed daily rate of R$ 300 in the main analysis, as a ceiling; R$ 200 as sensitivity | 7.2 |
| c) Coverage simulation of the interval, with the 93% criterion fixed before running | 10 and 14 |

**What I completed in order to freeze, and that you had not yet seen:**
- the criterion and the consequence of the pre-exposure trend test, which becomes condition (c) of the blind check (sections 4.3 and 12);
- the aggregation of ŝ(k) and the construction of the "5 or more" band (section 4.3);
- the reading that form (a2) still decides and (a1) is reported (section 12);
- the scenarios of the simulation and the reading that the 93% criterion applies to the standard error clustered by municipality, in any scenario (section 10).

## 2. Main estimand and claim

> Effect of having a home care team (code 22 or 46) **active and registered** in the National Registry of Health Establishments (Cadastro Nacional de Estabelecimentos de Saúde, CNES) on the outcome of residents, **in years 1 to 3 after the adoption year**, in the cohorts that adopted from 2011 to 2016.

| Element | Definition |
|---|---|
| Primary outcomes | Days of stay and total value of the hospital admission authorizations, per inhabitant |
| Scale | Logarithm |
| Weighting | Census 2010 population |
| Event time | Mean of years 1, 2 and 3; year 0 is left out |
| Cohorts | 2011 to 2016: 337 municipalities (17, 57, 89, 123, 38 and 13) |
| Universe | 1,599 municipalities of 20,000 to 679,000 inhabitants in the 2010 Census |
| Comparison | **All municipalities of the universe that do not adopt until the following year (t+1)** |
| Bound | Value the estimand would have if each team paid for itself exactly, with the attenuation discounts (sections 5 and 7) |
| Claim | **One-sided: "the program does not pay for itself" if the lower limit of the 95% interval lies above the negative bound** (section 8) |
| Window | 2008 to 2019 |

## 3. Universe and common support

No change from version 2.

| Step | Municipalities | Treated from 2011 to 2019 | Treated after 2019 | Never treated |
|---|---|---|---|---|
| 20,000 inhabitants or more in the 2010 Census | 1,651 | 474 | 506 | 671 |
| Without the 19 that have a code 47 or 77 team and never had 22 or 46 | 1,632 | 474 | 506 | 652 |
| Without the 9 that had 47 or 77 before their own adoption of 22 or 46 | 1,623 | 471 | 500 | 652 |
| Without the 24 above the common support limit | **1,599** | **448** | **499** | **652** |

- **The 9:** while they do not adopt 22 or 46, they would be comparison municipalities with a home care team of another type. A municipality that had 47 only after losing its 22 or 46 team stays in the universe, as treated.
- **Of the 448 treated until 2019:** 337 belong to the cohorts of the estimand and 111 to the cohorts of 2017 to 2019, which serve only as comparison.

**Common support rule.**
- **Rule:** logit of adoption until 2016 against non-adoption until 2020, with the logarithm of the Census 2010 population as the only variable. Every municipality with a fitted probability of 0.9 or more leaves the universe (cut-off of Crump and co-authors, 2009).
- **Result:** the cut falls at 679,000 inhabitants (658,000 with a quadratic term). 24 municipalities leave: 23 treated until 2019 (5, 9, 5, 3 and 1, in the cohorts of 2011 to 2015) and 1 treated in 2020.
- **Upper side only:** a low probability does not inflate weights when the target is the effect on the treated.
- **No second rule:** the scores with all covariates will be reported, but generate no new exclusion.

| Band (Census 2010), before the cut | Adopted until 2016 | Did not adopt until 2020 | Share that adopted until 2016 |
|---|---|---|---|
| 20,000 to 40,000 | 91 | 675 | 11.9% |
| 40,000 to 100,000 | 118 | 279 | 29.7% |
| 100,000 to 150,000 | 39 | 39 | 50.0% |
| 150,000 to 200,000 | 26 | 12 | 68.4% |
| 200,000 to 300,000 | 29 | 13 | 69.0% |
| 300,000 to 500,000 | 23 | 10 | 69.7% |
| 500,000 to 1 million | 20 | 1 | 95.2% |
| 1 million or more | 14 | 0 | 100% |

## 4. Comparison and spillover

### 4.1 Main comparison

For cohort g in year t, the comparison is **all municipalities of the universe that do not adopt until t+1**. The restriction to health regions without a treated municipality becomes a sensitivity analysis.

| Year | Comparison municipalities | In a health region with a treated municipality | Share | Population-weighted share |
|---|---|---|---|---|
| 2012 | 1,436 | 296 | 20.6% | 22.9% |
| 2014 | 1,275 | 528 | 41.4% | 42.8% |
| 2016 | 1,219 | 550 | 45.1% | 46.5% |
| 2019 | 1,029 | 534 | 51.9% | 51.9% |

### 4.2 Effective number of controls, already measured

The estimator gives each comparison municipality the weight ω = analysis weight × p ÷ (1 − p), where p is the propensity score. The effective number is (Σω)² ÷ Σω². I computed it in the 18 cells of the estimand (6 cohorts × 3 years), with the logarithm of the population as the only variable of the score. With more covariates, the effective number tends to fall.

| Subset | Weight | Comparison | Treated (effective) | Controls per cell: minimum / median | Effective controls: minimum / median | Share of the 5 largest weights |
|---|---|---|---|---|---|---|
| All | Population | **All not yet treated** | 337 (156) | 1,029 / 1,240 | **26 / 100** | 15.7% |
| All | Population | Clean regions only | 337 (156) | 495 / 683 | 13 / 50 | 24.5% |
| All | Unweighted | All not yet treated | 337 (337) | 1,029 / 1,240 | 47 / 465 | 4.8% |
| 20,000 to 40,000 | Population | All not yet treated | 91 (87) | 675 / 763 | 202 / 592 | 1.6% |
| 40,000 to 100,000 | Population | All not yet treated | 118 (110) | 279 / 337 | 204 / 303 | 3.0% |
| 100,000 or more | Population | All not yet treated | 128 (95) | 98 / 125 | 34 / 50 | 22.2% |

- **Your decision 1 doubles the effective number of controls:** the median goes from 50 to 100 and the minimum from 13 to 26.
- **The bottleneck remains in the municipalities of 100,000 or more:** they add up to 76.2% of the treated population, and there are about 50 effective controls there for 128 treated.
- **In the bands**, cohorts with fewer than 5 municipalities are left out: 2011 and 2012 in 20,000 to 40,000; 2011 in 40,000 to 100,000; 2016 in 100,000 or more.
- File: `data/design_effective_controls.csv`.

### 4.3 Spillover: frozen definitions

Nothing in this section changes after seeing the result.

**Estimated effect.** s(k), the effect of being without a team of one's own in a health region that has had another treated municipality for k years.

**Exposure.**
- **Health region:** that of the division of December 2026 (`BR_regsaudmun.cnv`, 439 regions), the same in every year.
- **Exposure year (h):** year of the first month in which another municipality of the same region has an active 22 or 46 team. Any municipality of the region counts, including those outside the universe.
- **Exposed in year t:** municipality of the universe without a team of its own until t+1 and with h ≤ t. The exposure time is k = t − h.
- **Clean control in year t:** municipality of the universe without a team of its own until t+1, in a region with no other treated municipality until t+1.

**Bands of k.** 0, 1, 2, 3, 4 and 5 or more.
- The effect is estimated for each k from 0 to 8, the maximum the window allows.
- The "5 or more" band is the mean of ŝ(5) to ŝ(8) with the weights of the discount itself. In this way the discount by bands equals the discount year by year.

**Estimator.**
- **The same as for the main estimand:** doubly robust, pairwise, with the same covariates, the 2010 population weight and the logarithm of the outcome.
- **Exposure cohorts:** h from 2011 to 2018. Each cell is a cohort h in a year t, from h to 2019, with base year h−1.
- **Exposed group of the cell:** the municipalities of cohort h without a team of their own until t+1. Those that adopt a team of their own leave the cohort from the year before adoption.
- **Comparison of the cell:** the clean controls in year t.
- **Aggregation:** ŝ(k) is the mean of the cells with t − h = k, with weight proportional to the 2010 population of the exposed of each cell.
- **Standard error:** by the influence function, clustered by municipality and by health region; the larger of the two applies. The covariance with the main estimate comes from the same influence functions.

**Pre-exposure trend test**, by primary outcome.
- **Statistic:** mean of the effects in years −4, −3 and −2 of exposure against year −1 (mirror of the exposure).
- **Cohorts:** exposure from 2012 to 2016, those that have the three earlier years and year 3 of exposure inside the window.
- **Groups:** those of the cell k = 3 of each cohort, that is, exposed without a team of their own until h+4 and clean controls until h+4. There are 465 exposed (155, 141, 121, 42 and 6) and from 689 to 425 clean controls.
- **Criterion:** passes if the 95% interval of the statistic lies within ± f × L of the outcome, with the larger of the two standard errors. It is the same criterion as for the mirror of the estimand (section 12).
- **Reach of the criterion:** a trend at the limit shifts the discount by up to 0.29 × f × L, because the sum of the absolute values of the coefficients of the discount is 0.29.
- **Consequence:** it is condition (c) of the decision rule of the blind check (section 12). The result is reported in any case.

**Sample** (`data/design_spillover_cells.csv`):
- exposure cohorts from 2011 to 2018, with 735 municipalities (133, 182, 154, 138, 46, 7, 61 and 14);
- exposed by exposure time: 735, 684, 612, 550 and 524 from k = 0 to 4; 451, 331, 195 and 64 from k = 5 to 8;
- clean controls: from 1,198 in 2011 to 425 in 2019;
- clean controls with 100,000 inhabitants or more: from 137 in 2011 to 28 in 2019.

**Limits of the measure:**
- grouping with a municipality of another health region is not captured;
- the regional division is that of December 2026, not that of each year;
- teams of code 47 or 77 in a neighbouring municipality do not count as exposure;
- the discount applies to the controls of the main estimand the mean effect estimated in the exposed, as if it were the same for all.

### 4.4 How the spillover enters the bound

The estimator is linear in the outcome. If the spillover is s(k), the main estimate shifts by B = Σ bₖ × s(k). The coefficients bₖ come from the exposure data alone (`data/design_spillover_discount_coefficients.csv`):

| Years of exposure (k) | Through the controls (main discount) | Through the treated already exposed in the base year (sensitivity) | Sum of the two parts |
|---|---|---|---|
| 0 | +0.012 | −0.131 | −0.119 |
| 1 | −0.028 | −0.134 | −0.162 |
| 2 | −0.057 | −0.074 | −0.130 |
| 3 | −0.073 | −0.009 | −0.082 |
| 4 | −0.059 | −0.008 | −0.067 |
| 5 or more | −0.057 | 0 | −0.057 |
| **Sum** | **−0.262** | **−0.355** | **−0.617** |

- **Main discount: only the part of the controls.** B̂ = Σ bₖ × ŝ(k), with the bₖ of the first column.
- **Reading:** a spillover of −1% in every year of exposure brings the estimate closer to zero by 0.26 percentage point.
- **Application:** the bound goes from f × L to f × L − B̂ when B̂ is positive (f is the factor of the other sources, section 5). If B̂ is zero or negative, there is neither discount nor addition.

**Uncertainty of the discount inside the interval.**
- B̂ is estimated with error. Comparing the main estimate θ̂ with a bound discounted by an uncertain number, using only the standard error of θ̂, understates the uncertainty.
- **The claim requires two conditions, both with a 95% interval:**
  - without discount: the lower limit of θ̂ lies above −f × L;
  - with discount: the lower limit of θ̂ − B̂ lies above −f × L, with the joint standard error of θ̂ and B̂. It applies only when B̂ is positive; in the other cases the first one applies.
- The second condition is your discount (θ̂ − B̂ > −f × L is equivalent to θ̂ > −(f × L − B̂)), with the uncertainty of B̂ inside the interval. Requiring both keeps the level of the test.
- **Reported as secondary, without counting for the claim:** the version that discounts the point estimate of B̂ and uses only the standard error of θ̂.

**Treated already exposed: outside the main discount.**
- **Reason:** the incremental effect of the municipality's own team is what must pay for its cost; adding the spillover of the neighbouring team would be double counting.
- **Who they are:** 141 of the 337 treated, with 35.5% of the treated population, were already in a region with a team in the base year.
- **Sensitivity, reported separately:** the discount with both parts (sum of −0.617). It holds under the hypothesis that the municipality's own team replaces the spillover the municipality already received.

**What the discount does not solve.** If ŝ(k) is negative and distinguishable from zero, the program also saves in the neighbouring municipalities without a team. In that case, "does not pay for itself" holds for the municipality with a team, not for the whole program. The aggregate account, with the saving in the neighbours, enters as a declared secondary analysis.

## 5. Attenuation

Each source of bias towards zero either leaves the estimand or is measured and discounted from the bound. The measures refer to the 337 municipalities of the estimand.

| Source | Treatment | Measure with the exposure data |
|---|---|---|
| Partial year 0 | **Leaves.** The estimand is the mean of years 1 to 3 | In the adoption year there is a team in 50.6% of the months; only 6.2% of the municipalities have the whole year |
| Exits with absorbing treatment | **Measured and rescaled.** The bound uses the funding of the months with an active team only | In years 1 to 3 there is a team in 96.2% of the months (97.6% with population weight); 66 municipalities have a gap |
| Controls served by grouping and spillover | **Measured and discounted** (section 4) | From 20.6% to 51.9% of the controls are in a region with a treated municipality |
| Treated already exposed to a neighbouring team | **Outside the main discount:** the incremental effect of the municipality's own team is what must pay for its cost. **Sensitivity**, reported separately (section 4.4) | 141 of 337; 35.5% of the treated population |
| Code 47 and code 77 | **Leaves.** 28 municipalities excluded | — |
| Date error: team active before registration | **Measured and rescaled.** Bound multiplied by 0.964. Sensitivity with base year −2 | The declared date falls before the adoption year in 23 municipalities and covers 3.6% of the months of year −1 |
| Date error in the controls | **Leaves.** Only those that do not adopt until t+1 enter the comparison of year t | — |
| Late billing | **Measured and rescaled**, if above 1% | Can only be measured in the SIH data; enters the blind check |
| Registration above accreditation | **Sensitivity**, with funding × 0.90. In the main analysis, factor 1.0 (your decision 4) | The CNES exceeds accreditation by up to 6.5% in 2015 and by about 10% in 2017–2019 (weak evidence) |
| Registered team that does not provide care | **Not measured.** Outpatient production will not be opened now (your decision 6) | Part of the definition of the estimand (section 9) |
| Home care before 2011 | **Not measured** | Requires the CNES service files from before 2011; I have checked neither layout nor code |

**Bound used:** f × L − B̂, with f = 0.964 today and B̂ only when positive and only with the part of the controls. The factors measured in the blind check enter f in the same way.

## 6. Outcomes, scale, weighting and denominator

**Outcomes and long stay.**
- **TabNet technical note:**
  - the long-stay admission generates "several AIH for the same admission in consecutive months" (AIH is the hospital admission authorization, Autorização de Internação Hospitalar);
  - "Admissions" does not count the extension authorizations;
  - "Days of stay" and "Total value" refer to the "approved AIH", which the note defines as those of new admissions and those of extension.
- **Conversion tables, checked now in `TAB_SIH.zip`:**
  - `IDENT.CNV`: 1 is "Normal", 5 is "Long stay"; the other values fall under "Other/unknown";
  - `RD2008.DEF`: the measure "Permanência" (stay) sums DIAS_PERM, "Diárias" (bed-days) sums QT_DIARIAS and "Valor Total" (total value) sums VAL_TOT; "Tipo de AIH" (AIH type) is the field IDENT; "Seqüencial" (sequence) is the field SEQ_AIH5.
- **Definition:**
  - days of stay and total value sum **all** authorizations, including the extension ones (IDENT = 5);
  - only the count of admissions excludes the extension ones.
- **Still to be checked, in the data before treatment:**
  - what DIAS_PERM and the dates record in an extension authorization;
  - the difference between DIAS_PERM and QT_DIARIAS.
- **Year of the observation:** processing year (ANO_CMPT), which allows the totals to be checked against TabNet.

| Role | Outcome |
|---|---|
| Primary | Days of stay per inhabitant |
| Primary | Total value per inhabitant |
| Secondary | Admissions per 1,000 inhabitants |
| Secondary | Mean stay (days ÷ admissions) |
| Secondary | Mean value per admission (value ÷ admissions) |
| Secondary | The two primary outcomes among people aged 60 or more |

**Scale: logarithm.**
- **Why not the level:** the treated start from higher levels, and common shocks are proportional. Parallel trends in reais per inhabitant do not hold with different starting levels.
- **Why not the count as the main analysis:** the Poisson model estimates the ratio of means, but it is not the doubly robust estimator of section 10. It stays as a robustness check.
- **How the relative minimum effect enters:** a relative reduction c becomes −ln(1 − c). The bound is computed on that scale, municipality by municipality, and also reported as a percentage.

**Weighting: Census 2010 population.**
- **The question is about the program in the aggregate:** does the federal funding of the teams come back as lower hospital use? Total funding and total use are sums over inhabitants. The effect that answers this question is the mean per covered inhabitant, that is, the population-weighted one.
- **The simple mean answers another question:** does the team pay for itself in the typical adopting municipality? It stays as secondary, with its own bound computed by the same rule.
- **Cost of the choice:** the effective number of treated falls from 337 to 156 and that of controls, at the median, from 465 to 100 (section 4.2).
- **Funding per inhabitant, for reference** (current R$ per inhabitant-year, years 1 to 3, full values of the norms):

| Band | Municipalities | Federal funding per inhabitant-year |
|---|---|---|
| 20,000 to 40,000, simple mean | 91 | 17.10 |
| 40,000 to 100,000, simple mean | 118 | 10.80 |
| 100,000 or more, simple mean | 128 | 4.61 |
| All, simple mean | 337 | 10.20 |
| All, with population weight | 337 | 6.05 |

**Population denominator.**
- **Problem:** the annual estimates of the Brazilian Institute of Geography and Statistics (Instituto Brasileiro de Geografia e Estatística, IBGE) break in 2013 (193.9 to 201.0 million) and again at the 2022 Census.
- **Definition:** geometric interpolation between Censuses, without the annual estimates.
  - From 2010 to 2019: between the 2010 Census (table 1378 of the IBGE Automatic Retrieval System, Sistema IBGE de Recuperação Automática, SIDRA) and the 2022 Census (table 9514).
  - In 2008 and 2009: between the 2000 Census and that of 2010 (table 200, from the sample).
  - 60 years or more: the same calculation by age group.
  - I confirmed the three tables in the SIDRA metadata: they have the municipal level and the resident population variable.
- **Sensitivities:** fixed Census 2010 population; estimates of the Ministry of Health, if they cover the window (I have not checked).
- **Municipalities split off after 2010:** added to the municipality of origin. The list still needs to be confirmed at IBGE.

## 7. Bounds: spending and days of stay

The two bounds are the value the estimand would have if each team paid for itself exactly, with the municipalities, years and weights of the estimand. The funding uses the active teams (22, 46 and 23) and the values of the norms, **with factor 1.0**.

### 7.1 Spending

For municipality i of cohort g, in event year e (1, 2 or 3):

- **Funding:** sum, over the months of the year, of the active teams times the monthly value of the norm in force, in 2010 reais.
- **Reference spending:** total value per inhabitant of the municipality itself in the mean of 2008 to 2010, in 2010 reais, times the population of the year.
- **Ratio:** c = funding ÷ reference spending.
- **Bound:** L = weighted mean of −ln(1 − c) over the three years.

Features of the rule:
- **Only data from before treatment.** The spending of 2008 to 2010 precedes every adoption.
- **Built-in hypothesis:** without the program, real spending per inhabitant would stay at the 2008–2010 level. After the opening, I recompute the bound with the growth observed in the controls and show the difference, without changing the bound.
- **Left out:** the municipal and state counterpart, which makes the bound smaller.
- **The number** depends on the spending of 2008–2010 and is the first calculation of the blind check.

### 7.2 Days of stay: opportunity cost of the backup bed

**Norm and value, checked in the official text:**
- **Portaria GM/MS 2.395, of 11 October 2011, art. 12:** institutions that make backup beds available in clinical wards receive "differentiated funding, in the amount of R$ 300.00 (three hundred reais) per daily rate of the new or qualified bed".
- **Annex of the same portaria (calculation memorandum):** the R$ 300 are R$ 200 of incentive plus R$ 100, "the mean value of the daily rate of adult clinical beds in the country in 2010", billed through the SIH.
- **Validity:** the text is in art. 862 of Portaria de Consolidação 6/2017, originating in art. 12 of Portaria 2.395. The compiled version on Saúde Legis records changes to other articles until November 2023 and none to this one. By the compiled text, the nominal value is the same from 2011 to 2019.
- **Comparison with what I had from memory:** the value and the norm match. The reading added that the R$ 300 include the billing of the admission; they are not paid on top of it.

**Rule:**
- **Value of the avoided day: R$ 300, as a ceiling.** It is everything the Ministry pays for a daily rate of a clinical backup bed, with the billing of the admission included. The higher the value of the day, the smaller the bound and the harder it is to claim that the program does not pay for itself.
- **Ratio:** c_D = funding ÷ (R$ 300 × reference days), where the reference days are the days of stay per inhabitant of the municipality in the mean of 2008 to 2010, times the population of the year.
- **Bound:** L_D = weighted mean of −ln(1 − c_D) over the three years.
- **Reading:** the program pays for itself in beds if the avoided days, valued at what the Ministry pays for a backup daily rate, cover the funding.

**Sensitivity with R$ 200 (the incentive, without the billing).**
- **Justification:** by the calculation memorandum of the portaria, R$ 200 is the incentive the Ministry pays on top of the billing. The other R$ 100 are the mean value of the daily rate billed through the SIH, which already enters the spending outcome. With R$ 200, the avoided day is worth only what does not appear in spending.
- **Effect:** the bound becomes larger and the claim "does not pay for itself" becomes easier. That is why it is a sensitivity analysis, and not the main one.

**Nominal value of the year.**
- **Definition:** funding and daily rate in the nominal values in force in each year. The daily rate stayed at R$ 300 throughout the period; the funding of the main team rose from R$ 34,560 to R$ 50,000 in June 2013.
- **Sensitivity:** daily rate corrected by the Extended National Consumer Price Index (Índice Nacional de Preços ao Consumidor Amplo, IPCA) since October 2011. It gives a smaller bound.

**Limitations:**
- every avoided day is valued at the daily rate of the clinical ward; that of intensive care is worth R$ 800 in the same portaria (art. 21);
- the two claims (spending and days) are alternative valuations and do not add up: the R$ 300 already contain the billing of the admission.

**Secondary reading (necessary condition).** The days of stay compared with the bound for spending: if days fall by less than c, spending cannot have fallen by c, provided that the avoided days are not worth more per day than the mean. This assumption is verifiable in 2008–2010 and will be reported.

## 8. Claim, level and multiplicity

**Main claim, by primary outcome:**

| Result | Claim |
|---|---|
| Lower limit of the 95% interval above the negative bound, under the two conditions of section 4.4 | **"The program does not pay for itself"** in that outcome |
| Upper limit of the 95% interval below the negative bound | "The effect is at least what is needed for the program to pay for itself" |
| Other cases | Inconclusive |

- **Level:** each claim is a one-sided test at 2.5%. With two primary outcomes, the probability of at least one false claim stays at no more than 5%.
- **Joint claim:** "it pays for itself neither through spending nor through beds" requires both outcomes.
- **Reported, without being the main claim:**
  - two-sided equivalence: the whole 95% interval within ± the bound, which also excludes a relevant increase;
  - the test of an effect different from zero, two-sided, with Holm correction between the two primary outcomes.
- **Secondary outcomes:** 95% intervals without correction, with this warning.

## 9. Treatment

No change from version 2.

- **Name of the estimand:** effect of having an **active team registered in the CNES**. It is not the effect of accreditation nor of the federal transfer. The series matches accreditation until 2016; after that the relation is unknown.
- **Definition:** at least one 22 or 46 team without a deactivation date in the file of the month. Adoption year = year of the first month with a team. Absorbing treatment.
- **Adoption year: file of the month against declared date:**

| Set | Municipalities | Same year | Declared 1 year earlier | Declared 2 years or more earlier | Declared 1 year later | Year changes in |
|---|---|---|---|---|---|---|
| All that adopted | 1,108 | 1,020 | 50 | 10 | 28 | 88 (7.9%) |
| Cohorts of the estimand | 337 | 297 | 19 | 4 | 17 | 40 (11.9%) |

- **Sensitivities:** adoption by the declared date; exclusion of the 66 municipalities with a gap in years 1 to 3; all records instead of active ones only.

## 10. Estimator and reproduction of the `did` package

**Estimator.** Callaway and Sant'Anna (2021), doubly robust, computed pairwise: each cell (cohort g, year t) is one call to `DRDID::drdid_panel`, the same function `did` uses internally.

**Why not `did` directly.** The rule "does not adopt until t+1, with base year g−1" does not exist in the package: there, an anticipation of 1 year also moves the base year back to g−2. The sensitivity by region and the spillover analysis also require comparison sets that change over time.

**Reproduction, done without outcome data** (`R/17_pairwise_did.R`, `R/18_validate_pairwise_vs_did.R`, `data/validation_pairwise_vs_did.csv`). Default specification of `did`: not yet treated, without region restriction, doubly robust, varying base year, analytical standard error.

| Data | Cells | Largest difference in the effect per cell | In the standard error per cell | In the mean effect of years 1 to 3 | In the standard error of that effect |
|---|---|---|---|---|---|
| `mpdta` (example of the package), unweighted | 12 | 1.1 × 10⁻¹⁶ | 3.1 × 10⁻¹⁷ | 1.4 × 10⁻¹⁷ | 0 |
| `mpdta`, with population weight | 12 | 3.6 × 10⁻¹⁷ | 5.6 × 10⁻¹⁷ | 0 | 3.5 × 10⁻¹⁸ |
| Real cohorts of the universe (2011 to 2019), population weight, **simulated outcome** | 99 | 8.5 × 10⁻¹⁵ | 6.6 × 10⁻¹⁵ | 1.5 × 10⁻¹⁶ | 5.2 × 10⁻¹⁸ |

- **Result:** the differences are at the level of machine rounding. The effects by event time also coincide (largest difference of 5.9 × 10⁻¹⁵).
- **Design rule on the same simulated data:** the default of `did` gives −0.0676 and the design rule (cohorts of 2011 to 2016, comparison that does not adopt until t+1) gives −0.0686, with a standard error of 0.0058 in both. The simulated effect is −0.060. It is a single draw; the distance to the simulated value is 1.3 and 1.5 standard errors.
- **What is missing:** repeating the reproduction with the real outcomes, first in the cells before treatment (blind check) and then in all of them. The result of the default `did` will be reported next to the main one.

**Coverage simulation of the analytical interval (criterion fixed before running).**
- **Reason:** the weights are concentrated (26 to 100 effective controls), and the analytical interval may cover less than the nominal level.
- **What is simulated:** the main estimator (design rule, population weight, logarithm of the population as covariate) on the real adoption structure of the 1,599 municipalities. The outcome is simulated: municipality fixed effect, common trend, trend that depends on the logarithm of the population, known effect (−0.060 in the mean of years 1 to 3) and noise.
- **Noise scenarios (5):**
  1. independent, homoskedastic and normal;
  2. variance inversely proportional to the population;
  3. autocorrelation of 0.5 within the municipality;
  4. heavy tails (Student's t with 3 degrees of freedom);
  5. the three deviations together.
- **Why it needs no real data:** with a homogeneous effect, the error of the estimate and the standard error are proportional to the noise. Coverage depends on the shape of the noise, not on its scale.
- **Draws:** 2,000 per scenario, with seed 20261212. The Monte Carlo error of a 95% coverage is 0.5 percentage point.
- **Criterion:** coverage below 93%, for a nominal 95% interval, leads to the bootstrap. It applies to the interval with the standard error clustered by municipality; one scenario below 93% is enough.
- **Reported:** number of draws; mean bias; ratio between the mean standard error and the standard deviation of the estimates; coverage with the standard error by municipality, by health region and with the larger of the two; frequency of error on each side of the interval.
- **Outside the simulation:**
  - the interval of θ̂ − B̂, of the condition with discount;
  - noise correlated between municipalities of the same region;
  - bias from a misspecified trend, which the mirror measures with real data.
- **Script and result:** `R/20_coverage_simulation.R`; the result is recorded in section 14.

## 11. Other items

| Item | Definition | Sensitivity |
|---|---|---|
| Unit and frequency | Municipality-year | Municipality-quarter |
| Place | Municipality of residence (MUNIC_RES) | — |
| Comparison | All that do not adopt until t+1 | Only health regions without a treated municipality; only never treated; default `did` |
| Covariates | Only from 2010 or earlier: logarithm of the population, region, beds of the Unified Health System (Sistema Único de Saúde, SUS) per 1,000 inhabitants in December 2010, coverage of the Family Health Strategy (Estratégia Saúde da Família), gross domestic product per capita, presence of the Mobile Emergency Care Service (Serviço de Atendimento Móvel de Urgência, SAMU) and of an emergency care unit | With the mean of the outcome in 2008–2010; without covariates |
| Standard error | Analytical, by the influence function, clustered by municipality. Moves to the bootstrap if the simulation of section 10 falls below the criterion | By health region. **The decision rule uses the larger of the two** |
| Window | 2008 to 2019 | 2008 to 2025, with 2020–2021 separately |
| SAMU and emergency care unit (Unidade de Pronto Atendimento, UPA) | Presence in 2010 as covariate | Without the cohorts that gain SAMU or an emergency care unit within 12 months of adoption |
| Deflator | IPCA, annual mean, for the bound for spending and for presentation | — |
| Effects reported | By event time (−4 to +5), by cohort, by year and by size band | — |

**Reproduction of the 2019 study.**
- **Count of treated:** descriptive comparison, without tolerance.
- **Coefficient:** criterion fixed before any estimate: same sign and estimate reproduced within the published 95% interval, with the specification of the study.
- **Afterwards:** the same specification with the error clustered by municipality and with the first stage, which step 2 shows to be null in 2011 and 2012.

## 12. Blind check

**What is read.** Only observations without a team of their own: all municipality-years before adoption and the never-treated municipalities. The rows after adoption stay in a separate file, which no script reads until you agree.

**What is computed.**
1. **Bounds** L (spending) and L_D (days), with and without weight and by size band, and the attenuation factors measured in the data. L_D also with the daily rate of R$ 200 (sensitivity).
2. **Spillover**, by the frozen definitions of section 4.3: ŝ(k), the discount B̂ and its standard error, and the pre-exposure trend test. The discount with both parts is reported separately (sensitivity). It is the only effect estimate of the check; it will be reported whatever the result.
3. **Mirror of the estimand before treatment:** mean of years −4, −3 and −2 against year −1, in the cohorts of 2012 to 2016 (320 municipalities), with the same weights and covariates. For each cohort, the comparison is that of year 3 of the real estimand (those that do not adopt until g+4), the smallest of the three.
4. **Precision:** standard error of the mirror, clustered by municipality and by health region, as an approximation of the standard error of the estimand.
5. **By size band** (20,000 to 40,000; 40,000 to 100,000; 100,000 or more): effective number of controls, standard error of the mirror and bound of the band.
6. **Reproduction of `did`** with the real outcomes, in the cells before treatment.
7. **Data checks:** DIAS_PERM and dates in the extension authorizations, late billing and value per day of long clinical admissions.

**What is reported.**
- **Smallest demonstrable bound:** θp + 2.80 × standard error, that is, the smallest bound for which "does not pay for itself" would be claimed with 80% power if the true effect were θp.
- **Smallest detectable effect:** 3.08 × standard error (two-sided test at 2.5%, 80% power).
- **θp:** 1.1% in spending and 2.1% in days, accepted by you for this rule.

**Decision rule**, by primary outcome. In each outcome, L is its bound (L in spending, L_D in days), se is the larger of the two standard errors of the mirror and se_B is the standard error of the discount (in the original, ep and ep_B).

| Condition | Content |
|---|---|
| (a) Precision, reported in both forms | **(a1) with the standard error of the mirror only:** se ≤ (f × L − θp) ÷ 2.80. **(a2) with the error of the discount added:** √(se² + se_B²) ≤ (f × L − θp − m) ÷ 2.80 |
| (b) Mirror of the estimand | 95% interval of the mirror within ± f × L |
| (c) Pre-exposure trend | The test of section 4.3 passes |

- **Form (a2) decides.** Form (a1) shows how much of a failure comes from the spillover.
- **m** is the margin for a spillover of opposite sign: m = −B̂ if B̂ is negative, and zero in the other cases.
- In (a2), the covariance between the main estimate and the discount is treated as zero; it is an approximation.

| Result | Consequence |
|---|---|
| At least one primary outcome meets (a2), (b) and (c) | **Proceeds**, without revision. The other primary outcome proceeds with the caveat of insufficient power, if that is the case |
| No primary outcome meets the three | **Changes**: one single revision, chosen by you from the list below and recorded with date and reason before any estimate of the effect of the program. The check runs once more |
| After the revision, no primary outcome meets the conditions in force | **Falls** as an equivalence study. What remains is the documentary result; publishing it as a note is your decision |

**Admitted revisions (one at most):**
- **Weighting:** simple mean, with the bound recomputed by the same rule. The claim changes from "the program, in the aggregate" to "the typical adopting municipality".
- **Covariates**, if the failure is in the mirror: include the mean of the outcome in 2008–2010 or remove all of them.
- **Spillover as sensitivity:** the main claim comes to require only the condition without discount and is declared **conditional on the absence of interference between neighbours**. The condition with discount becomes a sensitivity analysis. In the new round form (a1) decides, and condition (c) no longer applies.

The change of comparison group left the list (your decision 1).

**Limits of the check.**
- The standard error of the mirror is an approximation. If, after the opening, that of the estimand is larger and the interval does not exclude the bound, the result is "inconclusive", without a new revision.
- The mirror measures an earlier trend; it does not prove parallel trends afterwards. The final analysis includes the sensitivity analysis of Rambachan and Roth (2023).

## 13. What remains to be checked or downloaded

| Item | For | Volume |
|---|---|---|
| SIH, RD files, 2008–2019 | Outcomes | 3,888 files, 9.86 GB, by the listing of the FTP of 12 December 2026. Depends on your agreement |
| SIDRA 200 and 9514 | Denominator | A few MB |
| CNES, bed files of December 2010; coverage of the Family Health Strategy and gross domestic product of 2010 | Covariates | Small; sources to be confirmed |
| CNES, establishment files | SAMU and emergency care unit | To be estimated |
| IPCA | Bound for spending | Public series |

**Files of this version.**

| File | Content |
|---|---|
| `R/16_design_inputs.R` | Universe, common support, dates, exposure, funding, health regions |
| `R/17_pairwise_did.R` | Pairwise estimator (functions) |
| `R/18_validate_pairwise_vs_did.R` | Reproduction of `did`, without outcome data |
| `R/19_design_inputs_v3.R` | Effective number of controls, coefficients of the discount and sample of the spillover |
| `R/20_coverage_simulation.R` | Coverage simulation of the analytical interval, without outcome data |
| `data/design_universe_exposure.csv` | Universe with health region and exposure year |
| `data/design_effective_controls.csv` | Effective number of controls by subset |
| `data/design_spillover_discount_coefficients.csv` | Coefficients bₖ |
| `data/design_spillover_cells.csv` | Sample of the spillover analysis |
| `data/validation_pairwise_vs_did.csv` | Differences between the pairwise estimator and `did` |
| `data/validation_pairwise_design_rule_simulated.csv` | Design rule on the simulated data |
| `data/coverage_simulation_summary.csv`, `_draws.csv` and `_meta.csv` | Result, draws and record of the coverage simulation |
| `data-raw/sih/doc/tab_sih/` | Conversion tables of the SIH |
| `data-raw/validation/normas/` | Portaria 2.395/2011 and Portaria de Consolidação 6/2017 |

## 14. Record after fixing: coverage simulation

Run on 12 December 2026, from 17:07 to 17:19, after the criterion of section 10 had been saved (`logs/coverage_simulation_prerun.txt`). There were 2,000 draws in each scenario, 10,000 fits in all. The simulated effect is −0.060.

| Noise scenario | Draws | Mean bias | Bias ÷ standard deviation of the estimates | Mean standard error ÷ standard deviation of the estimates | Coverage, standard error by municipality | Coverage, by health region | Coverage, larger of the two | Lower limit above the true value | Upper limit below the true value |
|---|---|---|---|---|---|---|---|---|---|
| 1. Independent, homoskedastic, normal | 2,000 | −0.00015 | −0.02 | 0.95 | 93.75% | 93.30% | 94.10% | 2.60% | 3.65% |
| 2. Variance inverse to the population | 2,000 | −0.00005 | −0.02 | 1.01 | 95.05% | 95.10% | 95.35% | 2.75% | 2.20% |
| 3. Autocorrelation of 0.5 | 2,000 | +0.00014 | +0.02 | 1.00 | 94.70% | 94.70% | 95.35% | 2.90% | 2.40% |
| 4. Heavy tails | 2,000 | −0.00006 | −0.01 | 0.94 | 93.90% | 93.60% | 94.50% | 3.00% | 3.10% |
| 5. The three deviations together | 2,000 | +0.00001 | 0.00 | 0.98 | 95.25% | 95.05% | 95.60% | 2.15% | 2.60% |

- **Criterion:** the lowest coverage with the standard error by municipality is 93.75%, in scenario 1. No scenario falls below 93%. **Inference remains analytical.**
- **Margin:** 0.75 percentage point above the criterion, with a Monte Carlo error of 0.54 point.
- **Where the interval is short:** in the two homoskedastic scenarios (1 and 4), the mean standard error is 5% to 6% smaller than the standard deviation of the estimates. In the scenarios with variance inverse to the population, coverage is the nominal one.
- **Side that matters for "does not pay for itself":** the lower limit lies above the true value in 2.15% to 3.00% of the draws; the nominal value is 2.5%, with a Monte Carlo error of 0.35 point.
- **Bias:** in no scenario does it exceed 0.02 standard deviation of the estimates nor the Monte Carlo error.
- **Not covered:** the three items "outside the simulation" of section 10.
- **Files:** `data/coverage_simulation_summary.csv`, `data/coverage_simulation_draws.csv` and `data/coverage_simulation_meta.csv`.
