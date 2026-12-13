# Melhor em Casa — Passo 4: estimador do transbordamento e simulações de cobertura (12/12/2026)

**Situação.**
- **Registro prévio:** critério, 16 cenários, sementes e número de sorteios em `logs/passo4_prerun.txt`, enviado ao GitHub antes de qualquer código desta etapa (commit `c5db605`, push às 21:00:33 de 12/12/2026).
- **Dados:** nenhum arquivo do SIH foi baixado ou lido; nenhum dado de desfecho, nem agregado. Só exposição, população do Censo 2010 e regiões de saúde, como nos passos anteriores.
- **Desenho:** nenhuma definição do passo 3 ou do formulário foi alterada. A consequência de uma falha (valor crítico calibrado) não foi aplicada; aqui só se informa o resultado.

## 1. Resumo

- **Estimador:** escrito pelas definições congeladas da seção 4.3, sobre as funções de `R/17`, sem alterá-las.
- **Conferências sem ruído:** todas as identidades pedidas fecham no arredondamento da máquina (maior diferença de 2,8 × 10⁻¹⁷).
  - A coluna dos controles só é exata sob uma hipótese que a seção 4.4 não escreve.
  - θ̂ − B̂ estima −0,0529 no processo gerador da simulação (ii), e não −0,060 (seção 3c; seção 7, item 1).
- **Simulações:** 16 cenários, 32.000 ajustes, nenhum sorteio perdido.
  - **Os 16 cumprem o critério** no intervalo da regra de decisão.
  - A menor cobertura é de 93,55% (cenário ii7).
  - A maior frequência do limite inferior acima do valor verdadeiro é de 3,20% (ii1 e ii7). Nos dois, a margem até 3,5% é de 0,30 ponto, menor que o erro de Monte Carlo (0,39 ponto).
- **Erro-padrão só por município:** ficaria fora do critério em 7 dos 16 cenários, com cobertura de até 90,65% e limite inferior acima do verdadeiro em até 4,65%. O que mantém o intervalo dentro é a regra do maior dos dois.
- **Transbordamento de −2% aumenta o erro-padrão de θ̂:** na forma 5, a razão entre erro-padrão médio e desvio-padrão das estimativas passa de 1,00 para 1,09. A frase do formulário "a cobertura não depende do tamanho do transbordamento" vale para a estimativa, não para o erro-padrão (seção 7, item 2).
- **Ocorrências:** nenhuma célula sem convergência, com probabilidade 1 ou com controle aparado; nenhuma célula sem controles limpos (mínimo de 425).
- **Consequência:** não aplicada.

## 2. O que foi implementado

**`R/21_spillover.R`**, só funções. Usa `pw_att_gt` e `pw_se` de `R/17_pairwise_did.R` sem alteração; por isso `R/18_validate_pairwise_vs_did.R` não precisou rodar de novo.

| Item | Função | Definição implementada (seção 4.3 do passo 3) |
|---|---|---|
| a. ŝ(k), k de 0 a 8 | `sp_estimate()` | 44 células: coorte de exposição h de 2011 a 2018, ano t de h a 2019, ano-base h − 1; cada célula é uma chamada a `DRDID::drdid_panel` por `pw_att_gt`. Expostos da célula: coorte h sem equipe própria até t + 1 (quem adota sai da coorte a partir do ano anterior à adoção). Comparação: controles limpos do ano t (sem equipe própria até t + 1, em região sem outro município tratado até t + 1). ŝ(k) é a média das células com t − h = k, com peso proporcional à população de 2010 dos expostos de cada célula |
| a. faixa "5 ou mais" | `sp_estimate()` | Média de ŝ(5) a ŝ(8) com os pesos b₅ a b₈ da coluna dos controles, normalizados. O desconto pelas faixas é igual ao desconto ano a ano (conferido: diferença de 1,7 × 10⁻¹⁸) |
| b. desconto | `sp_estimate()` | B̂ = Σ bₖ × ŝ(k), k de 0 a 8, com a coluna `b_comparison` de `data/design_spillover_discount_coefficients.csv` (só a parcela dos controles). A versão com as duas parcelas (sensibilidade, coluna `b_total`) sai junto, como `B_total` |
| c. erros-padrão | `sp_weighted_mean()`, `sp_se()`, `sp_discounted()` | A função de influência de cada ŝ(k) é a média ponderada das funções das células mais o termo da estimação dos pesos, como em `did::aggte` e em `pw_aggte_dynamic` (seção 7, item 3). As de B̂ e de θ̂ − B̂ são combinações lineares das mesmas funções; a covariância entre θ̂ e B̂ é o produto delas. Cada erro-padrão sai agrupado por município e por região de saúde, e o maior dos dois |
| d. teste de tendência | `sp_estimate(trend = TRUE)` | 15 células: coortes de exposição de 2012 a 2016, anos h − 4, h − 3 e h − 2 contra h − 1, com os grupos da célula k = 3 de cada coorte (expostos sem equipe própria até h + 4; controles limpos até h + 4). Em cada ano, média das coortes com o peso da população dos expostos; a estatística é a média simples dos três anos (seção 7, item 4) |
| Estimando principal | `me_estimate()` | A regra do desenho de `R/20_coverage_simulation.R`, empacotada: coortes 2011–2016, anos 1 a 3, ano-base g − 1, comparação que não adota até t + 1 |
| Item 5 | `pw_ps_diagnostics()` | Ajusta o escore de propensão de cada célula exatamente como `drdid_panel` 1.4.1 (mesma rotina interna, mesmo método) |

- **Covariável e peso nas simulações:** logaritmo da população e população do Censo 2010, como em `R/20`. As covariáveis reais entram pelo argumento `xformla` quando existirem.
- **A amostra reproduz a seção 4.3:** expostos por k de 735, 684, 612, 550, 524, 451, 331, 195 e 64; controles limpos de 1.198 (2011) a 425 (2019); teste de tendência com 155, 141, 121, 42 e 6 expostos e de 689 a 425 controles. Arquivo: `data/passo4_spillover_cells.csv`.
- **`R/22_coverage_simulation_passo4.R`** tem três modos: `checks` (item 3 e diagnóstico do escore), `timing` (cronometragem, sem gravar nem imprimir estimativas) e `run` (as duas simulações). O modo `run` se recusa a começar se alguma identidade exigida não tiver fechado.

## 3. Conferências sem ruído

**Processo gerador comum.** Nenhum componente aleatório além do efeito fixo do município, sorteado uma vez (semente 2026121203).

| Componente | Quem recebe | Em que anos |
|---|---|---|
| Efeito fixo, N(0; 0,3²) | Os 1.599 municípios do universo | Todos |
| Tendência comum, 0,01 × (t − 2008) | Todos | Todos |
| Tendência ligada ao porte, 0,004 × (ln pop2010 − média) × (t − 2008) | Todos | Todos |
| Efeito do programa τ(e) = −0,04 − 0,01 × min(e, 3), e = t − g; média dos anos 1 a 3 = −0,060 | Quem tem adoção própria em qualquer ano (também as coortes de 2017 em diante) | t ≥ g |
| Transbordamento s(t − h) | Municípios do universo com outro município da região tratado desde h | De h em diante, sem equipe própria; depois da adoção própria, conforme a hipótese abaixo |
| Ruído | Ninguém | — |

**Hipóteses sobre o transbordamento depois da adoção própria.** Antes da adoção as três coincidem. Expostos e controles limpos não têm equipe própria até t + 1, por definição; por isso ŝ(k) não depende da hipótese, e θ̂ só depende dela pela parcela dos tratados.

| Hipótese | Município com equipe própria (t ≥ g) | Origem |
|---|---|---|
| Substitui | 0 | Seção 4.4: "a equipe própria substitui o transbordamento que o município já recebia". É o indicador S_k de `R/19` que gerou os coeficientes bₖ |
| Mantém o do ano-base | s(g − 1 − h), se h ≤ g − 1; senão 0 | A justificativa do desconto principal na seção 4.4 ("o efeito incremental da equipe própria é o que deve pagar o custo dela"): o município conserva o que já recebia e a equipe soma-se a isso |
| Continua | s(t − h), se h ≤ t | Leitura alternativa, que a seção 4.4 não trata: o transbordamento segue com k depois da adoção, e começa se o primeiro vizinho adota depois |

### 3a. Com transbordamento conhecido e sem ruído, ŝ(k) recupera s(k)

**Processo gerador:** o comum, com o efeito do programa, hipótese "substitui" e s(k) = −0,01 × (k + 1), um valor diferente em cada k (de −0,01 a −0,09), para que uma troca de k apareça.

| Quantidade | Estimativa sem ruído | Valor conhecido | Diferença |
|---|---|---|---|
| ŝ(0) a ŝ(8) | −0,01 a −0,09 | −0,01 a −0,09 | no máximo 2,8 × 10⁻¹⁷ |
| Cada uma das 44 células contra o seu s(k) | — | — | no máximo 2,8 × 10⁻¹⁷ |
| Faixa "5 ou mais" | −0,0645546973 | −0,0645546973 (média de s(5) a s(8) com os pesos do desconto) | 1,4 × 10⁻¹⁷ |
| B̂ | 0,0117125613 | Σ bₖ × s(k), coluna dos controles: 0,0117125613 | 0 |
| B̂ pelas faixas menos B̂ ano a ano | — | 0 | 1,7 × 10⁻¹⁸ |
| Estatística do teste de tendência | 7,5 × 10⁻¹⁹ | 0 | 7,5 × 10⁻¹⁹ |

### 3b. Sem efeito do programa, a estimativa principal se desloca em Σ bₖ × s(k)

**Processo gerador:** o comum, **sem** efeito do programa (τ = 0), com o mesmo s(k) de 3a.

| Coluna conferida | Hipótese | θ̂ sem ruído | Σ bₖ × s(k) da coluna | Diferença |
|---|---|---|---|---|
| Soma das duas parcelas | Substitui (a da seção 4.4) | 0,0186565007 | 0,0186565007 | 6,9 × 10⁻¹⁸ |
| Parcela dos tratados, isolada | Substitui | 0,0069439393 | 0,0069439393 (coluna dos tratados já expostos) | 8,7 × 10⁻¹⁹ |
| Controles (desconto principal) | Mantém o do ano-base | 0,0117125613 | 0,0117125613 | 1,7 × 10⁻¹⁸ |
| Controles (desconto principal) | Continua (leitura alternativa) | −0,0057827082 | 0,0117125613 | −0,0174952695 |

- **As duas colunas fecham no arredondamento da máquina**, cada uma sob uma hipótese. A da soma está escrita na seção 4.4. A da coluna dos controles não está: só fecha se o município tratado conservar, depois da adoção, o transbordamento que tinha no ano anterior a ela.
- **Sob a leitura "continua", a diferença é explicada por inteiro.** Os −0,0174952695 são exatamente a variação, entre o ano-base e o ano t, do transbordamento que as coortes tratadas recebem (calculada à parte só com dados de exposição; diferença de 3,5 × 10⁻¹⁸). Nenhuma das duas colunas contém essa variação. Item 1 da seção 7.

### 3c. O valor verdadeiro de θ̂ − B̂ no processo gerador da simulação (ii)

**Processo gerador:** o comum, com o efeito do programa, hipótese "substitui" e transbordamento constante s em todos os anos de exposição (s = −0,02 e s = 0). É o processo registrado em `logs/passo4_prerun.txt`.

**Valor verdadeiro.** θ̂ − B̂ estima τ̄ + Σ bₖ(tratados) × s(k): o efeito do programa menos o transbordamento que os tratados já expostos no ano-base deixam de receber ao adotar. É a parcela que a seção 4.4 deixa fora do desconto principal.
- Com s = −0,02: −0,060 + (−0,02) × (−0,3549218) = **−0,0529016**.
- Com s = 0: **−0,060**.

| s | Quantidade | Estimativa sem ruído | Fórmula | Valor da fórmula | Diferença |
|---|---|---|---|---|---|
| −0,02 | θ̂ | −0,0476582307 | τ̄ + Σ bₖ(soma) × s | −0,0476582307 | 6,9 × 10⁻¹⁸ |
| −0,02 | B̂ | 0,0052433343 | Σ bₖ(controles) × s | 0,0052433343 | 1,7 × 10⁻¹⁸ |
| −0,02 | θ̂ − B̂ | −0,0529015650 | τ̄ + Σ bₖ(tratados) × s | −0,0529015650 | 6,9 × 10⁻¹⁸ |
| −0,02 | θ̂ − B̂ | −0,0529015650 | valor escrito no registro prévio, com 15 casas | −0,052901564993719 | 2,1 × 10⁻¹⁷ |
| 0 | θ̂ | −0,060 | τ̄ | −0,060 | 0 |
| 0 | B̂ | 2,5 × 10⁻¹⁹ | 0 | 0 | 2,5 × 10⁻¹⁹ |
| 0 | θ̂ − B̂ | −0,060 | τ̄ | −0,060 | 0 |

**Contraste com o efeito em resultados potenciais.** Não é uma identidade pedida; entra porque diz o que o valor verdadeiro acima representa.
- **O efeito em resultados potenciais:** sem equipe própria, um tratado receberia s em todo ano a partir de h. Por esse critério, o efeito da equipe própria neste processo gerador é τ̄ − s × 0,642 = −0,0471543.
- **O que θ̂ − B̂ estima:** −0,0529016. A distância é de −0,0057473 = s × (0,642 − 0,355).
- **Origem da distância:** com os pesos do estimador, 35,5% dos tratados estão expostos no ano-base e 64,2% no ano t. A diferença, 28,7 pontos do peso, são tratados cuja região ganha outra equipe depois do ano-base.
- **Direção:** com s negativo, θ̂ − B̂ fica mais negativo que esse efeito. Isso torna "o programa não se paga" mais difícil de afirmar, e a afirmação oposta mais fácil.
- Arquivo: `data/passo4_target_contrast.csv`.

**Todas as identidades pedidas fecharam** (maior diferença de 2,8 × 10⁻¹⁷; `data/passo4_noise_free_checks.csv`). A única diferença que não é de arredondamento é a da leitura "continua", que não é a hipótese de nenhuma das colunas e está explicada acima. Por isso as simulações rodaram; o ponto vai para a seção 7.

## 4. Simulações

**Execução.** Processo gerador, cenários, sementes e valores verdadeiros como no registro prévio (`logs/passo4_prerun.txt`).

| Etapa | Resultado |
|---|---|
| Cronometragem | 40 sorteios por cenário, com 16 processos: 0,037 s por sorteio em (i) e 0,209 s em (ii), em tempo de relógio. Total estimado de 77 minutos, abaixo do limite de 4 horas |
| Simulação (i) | Semente 2026121201, 12.000 ajustes, das 21:10:02 às 21:16:29 |
| Simulação (ii) | Semente 2026121202, 20.000 ajustes, das 21:16:30 às 21:45:22 |
| Processos | 16; a simulação anterior usou 10. A máquina tem 20 núcleos lógicos e 64 GB |
| Perdas | Nenhum sorteio falhou e nenhum aviso foi emitido nos 32.000 ajustes, cada um com 18 células em (i) e 62 em (ii) |

O tempo real (35 minutos) ficou abaixo do estimado porque, na cronometragem, a partida dos processos pesa mais.

**Como ler as tabelas.**
- **Viés médio:** média de estimativa − valor verdadeiro.
- **Ep médio ÷ dp:** erro-padrão médio dividido pelo desvio-padrão das estimativas nos 2.000 sorteios.
- **Cobertura:** intervalo de ± 1,96 erro-padrão.
- **Menor multiplicador:** o menor valor que levaria o cenário a 95% de cobertura e a no máximo 2,5% de limite inferior acima do verdadeiro, nos mesmos sorteios e sem o piso de 1,96.
- **Erro de Monte Carlo:** de 0,42 a 0,55 ponto nas coberturas da coluna "maior dos dois".
- **Valor verdadeiro:** −0,060 em (i), ii1 e ii3; −0,0529016 nos demais cenários de (ii) (seção 3c).

**Simulação (i): intervalo de θ̂, ruído municipal mais componente comum à região de saúde.**

| Cenário | Erro-padrão | Sorteios | Viés médio | Ep médio ÷ dp das estimativas | Cobertura | Limite inferior acima do verdadeiro | Limite superior abaixo | Menor multiplicador |
|---|---|---|---|---|---|---|---|---|
| i1. forma 1 + regional 10% | município | 2.000 | +0,00014 | 0,962 | 93,95% | 2,95% | 3,10% | 2,040 |
|  | região | 2.000 | +0,00014 | 0,964 | 93,80% | 3,25% | 2,95% | 2,041 |
|  | maior dos dois | 2.000 | +0,00014 | 0,985 | 94,70% | 2,60% | 2,70% | 1,981 |
| i2. forma 1 + regional 30% | município | 2.000 | +0,00016 | 0,987 | 94,75% | 2,65% | 2,60% | 1,978 |
|  | região | 2.000 | +0,00016 | 0,999 | 95,00% | 2,55% | 2,45% | 1,962 |
|  | maior dos dois | 2.000 | +0,00016 | 1,016 | 95,25% | 2,40% | 2,35% | 1,937 |
| i3. forma 1 + regional 50% | município | 2.000 | −0,00003 | 0,945 | 93,40% | 3,30% | 3,30% | 2,135 |
|  | região | 2.000 | −0,00003 | 0,967 | 94,00% | 3,25% | 2,75% | 2,079 |
|  | maior dos dois | 2.000 | −0,00003 | 0,980 | 94,50% | 2,90% | 2,60% | 2,055 |
| i4. forma 5 + regional 10% | município | 2.000 | −0,00004 | 0,946 | 93,50% | 3,25% | 3,25% | 2,092 |
|  | região | 2.000 | −0,00004 | 0,984 | 94,40% | 2,80% | 2,80% | 2,009 |
|  | maior dos dois | 2.000 | −0,00004 | 0,992 | 94,70% | 2,75% | 2,55% | 1,993 |
| i5. forma 5 + regional 30% | município | 2.000 | −0,00006 | 0,914 | 92,50% | 3,75% | 3,75% | 2,115 |
|  | região | 2.000 | −0,00006 | 0,969 | 94,10% | 3,10% | 2,80% | 2,034 |
|  | maior dos dois | 2.000 | −0,00006 | 0,974 | 94,35% | 3,05% | 2,60% | 1,998 |
| i6. forma 5 + regional 50% | município | 2.000 | −0,00020 | 0,895 | 91,30% | 4,50% | 4,20% | 2,177 |
|  | região | 2.000 | −0,00020 | 0,957 | 93,55% | 3,20% | 3,25% | 2,039 |
|  | maior dos dois | 2.000 | −0,00020 | 0,961 | 93,85% | 2,95% | 3,20% | 2,019 |

**Simulação (ii): intervalo de θ̂ − B̂, com o erro-padrão conjunto.**

| Cenário | Erro-padrão | Sorteios | Viés médio | Ep médio ÷ dp das estimativas | Cobertura | Limite inferior acima do verdadeiro | Limite superior abaixo | Menor multiplicador |
|---|---|---|---|---|---|---|---|---|
| ii1. forma 1, s = 0 | município | 2.000 | +0,00040 | 0,951 | 93,35% | 3,55% | 3,10% | 2,098 |
|  | região | 2.000 | +0,00040 | 0,948 | 93,30% | 3,55% | 3,15% | 2,115 |
|  | maior dos dois | 2.000 | +0,00040 | 0,970 | 93,95% | 3,20% | 2,85% | 2,062 |
| ii2. forma 1, s = −2% | município | 2.000 | −0,00004 | 0,985 | 94,40% | 2,50% | 3,10% | 2,001 |
|  | região | 2.000 | −0,00004 | 0,986 | 94,25% | 2,60% | 3,15% | 2,031 |
|  | maior dos dois | 2.000 | −0,00004 | 1,007 | 94,70% | 2,35% | 2,95% | 1,983 |
| ii3. forma 5, s = 0 | município | 2.000 | −0,00007 | 0,984 | 95,40% | 2,45% | 2,15% | 1,946 |
|  | região | 2.000 | −0,00007 | 0,980 | 94,95% | 2,70% | 2,35% | 1,981 |
|  | maior dos dois | 2.000 | −0,00007 | 1,002 | 95,70% | 2,30% | 2,00% | 1,924 |
| ii4. forma 5, s = −2% | município | 2.000 | +0,00005 | 1,046 | 95,45% | 2,35% | 2,20% | 1,949 |
|  | região | 2.000 | +0,00005 | 1,079 | 96,05% | 2,00% | 1,95% | 1,887 |
|  | maior dos dois | 2.000 | +0,00005 | 1,089 | 96,35% | 1,80% | 1,85% | 1,868 |
| ii5. forma 1, s = −2%, regional 10% | município | 2.000 | −0,00006 | 0,974 | 93,95% | 2,85% | 3,20% | 2,044 |
|  | região | 2.000 | −0,00006 | 0,990 | 94,30% | 2,70% | 3,00% | 1,998 |
|  | maior dos dois | 2.000 | −0,00006 | 1,005 | 94,65% | 2,55% | 2,80% | 1,974 |
| ii6. forma 1, s = −2%, regional 30% | município | 2.000 | −0,00016 | 0,959 | 93,75% | 3,05% | 3,20% | 2,061 |
|  | região | 2.000 | −0,00016 | 0,997 | 94,70% | 2,55% | 2,75% | 1,979 |
|  | maior dos dois | 2.000 | −0,00016 | 1,004 | 94,90% | 2,55% | 2,55% | 1,965 |
| ii7. forma 1, s = −2%, regional 50% | município | 2.000 | −0,00031 | 0,910 | 91,95% | 4,10% | 3,95% | 2,218 |
|  | região | 2.000 | −0,00031 | 0,960 | 93,40% | 3,25% | 3,35% | 2,082 |
|  | maior dos dois | 2.000 | −0,00031 | 0,964 | 93,55% | 3,20% | 3,25% | 2,070 |
| ii8. forma 5, s = −2%, regional 10% | município | 2.000 | +0,00023 | 0,929 | 93,25% | 3,60% | 3,15% | 2,157 |
|  | região | 2.000 | +0,00023 | 1,016 | 95,25% | 2,80% | 1,95% | 1,997 |
|  | maior dos dois | 2.000 | +0,00023 | 1,017 | 95,30% | 2,75% | 1,95% | 1,997 |
| ii9. forma 5, s = −2%, regional 30% | município | 2.000 | +0,00014 | 0,877 | 90,70% | 4,50% | 4,80% | 2,280 |
|  | região | 2.000 | +0,00014 | 0,994 | 94,65% | 2,55% | 2,80% | 1,992 |
|  | maior dos dois | 2.000 | +0,00014 | 0,994 | 94,65% | 2,55% | 2,80% | 1,992 |
| ii10. forma 5, s = −2%, regional 50% | município | 2.000 | +0,00001 | 0,860 | 90,65% | 4,65% | 4,70% | 2,332 |
|  | região | 2.000 | +0,00001 | 0,990 | 94,65% | 2,80% | 2,55% | 1,993 |
|  | maior dos dois | 2.000 | +0,00001 | 0,990 | 94,65% | 2,80% | 2,55% | 1,993 |

**Em quantos sorteios B̂ foi positivo** (a condição com desconto só vale nesses):

| Cenário | B̂ > 0 |
|---|---|
| ii1 (s = 0) | 995 de 2.000 (49,8%) |
| ii3 (s = 0) | 985 (49,2%) |
| ii2, ii4, ii5, ii8, ii9 (s = −2%) | 2.000 (100%) |
| ii6 | 1.997 (99,9%) |
| ii7 | 1.986 (99,3%) |
| ii10 | 1.993 (99,7%) |

**Observações sobre as tabelas.**
- **Viés:** em nenhum cenário passa de 0,06 desvio-padrão das estimativas. Dois cenários (ii1 e ii8) ficam a cerca de 2,5 erros de Monte Carlo de zero.
  - O estimador é exatamente linear no desfecho, e a conferência 3c mostra que o valor sem ruído é o verdadeiro; leio isso como flutuação de Monte Carlo.
- **Qual erro-padrão é o maior:** o agrupado por região é o maior em 46% a 70% dos sorteios sem componente regional e em 50% a 99% com ele, crescendo com o nível. Com o componente de 30% e 50% na forma 5, o "maior dos dois" é quase sempre o regional.
- **Erro-padrão de θ̂ com e sem transbordamento.** Erro-padrão médio por município, sem componente regional:

| Forma | Quantidade | s = 0 | s = −2% | Variação |
|---|---|---|---|---|
| Forma 1 | θ̂ | 0,006960 | 0,007037 | +1,1% |
| Forma 5 | θ̂ | 0,002548 | 0,002794 | +9,7% |
| Forma 5 | B̂ | 0,0007659 | 0,0007645 | praticamente igual |

  Nos mesmos cenários, o desvio-padrão das estimativas de θ̂ muda 2,3% na forma 5, dentro do erro de Monte Carlo.
  - **Causa:** a função de influência de θ̂ conta como variabilidade a dispersão do termo de transbordamento entre municípios: tratados expostos no ano-base contra não expostos, controles expostos contra limpos. Na simulação esse termo é fixo de um sorteio para outro.
  - **Consequência:** com s = −2%, o erro-padrão de θ̂ fica maior que a variabilidade que ele deveria medir, e mais na forma 5, em que o ruído dos municípios grandes é pequeno. Seção 7, item 2.
- **Correlação entre θ̂ e B̂, média nos sorteios:**
  - pela função agrupada por município: de −0,001 a −0,021;
  - pela agrupada por região: de −0,001 a −0,187, crescendo com o componente regional (−0,04, −0,09 e −0,12 na forma 1; −0,11, −0,17 e −0,19 na forma 5).
  - Correlação negativa faz o erro-padrão conjunto de θ̂ − B̂ ser maior que √(ep² + ep_B²). A regra (a2) da conferência cega, que trata a covariância como zero (seção 12 do passo 3), fica por isso um pouco otimista quanto à precisão.

## 5. Ocorrências

Contadas e relatadas, sem decisão.

**Escore de propensão** (`data/passo4_ps_diagnostics.csv`). As 77 células: 18 do estimando principal, 44 do transbordamento e 15 do teste de tendência. O escore foi ajustado como em `drdid_panel`, com o logaritmo da população como única covariável.

| Análise | Células | Sem convergência | Com controle de probabilidade 1 (≥ 1 − 10⁻⁶) | Com controle aparado (≥ 0,995) | Maior escore de um controle | Menor grupo tratado ou exposto | Menor grupo de comparação |
|---|---|---|---|---|---|---|---|
| Estimando principal | 18 | 0 | 0 | 0 | 0,640 | 13 | 1.029 |
| Transbordamento | 44 | 0 | 0 | 0 | 0,447 | 6 | 425 |
| Teste de tendência | 15 | 0 | 0 | 0 | 0,353 | 6 | 425 |

- **A regra do formulário não foi acionada** (célula sem convergência ou com probabilidade 1 estimada só com o logaritmo da população). Nesta simulação ela não poderia mudar nada, porque a única covariável já é o logaritmo da população.
- **Vale para todos os sorteios:** o escore não depende do desfecho, e nenhum dos 32.000 ajustes emitiu aviso.
- **Com as covariáveis reais, a contagem precisa ser refeita** na conferência cega. Este resultado não a antecipa.

**Coortes de exposição pequenas** (`data/passo4_spillover_cells.csv`):

| Coorte h | Ano t | k | Expostos | Efetivo dos expostos (peso de população) | Controles limpos | Maior escore de um controle | Peso da célula dentro do seu k |
|---|---|---|---|---|---|---|---|
| 2016 | 2016 | 0 | 7 | 4,9 | 607 | 0,020 | 1,04% |
| 2016 | 2017 | 1 | 7 | 4,9 | 588 | 0,021 | 1,19% |
| 2016 | 2018 | 2 | 6 | 3,9 | 522 | 0,019 | 1,11% |
| 2016 | 2019 | 3 | 6 | 3,9 | 425 | 0,042 | 1,25% |
| 2018 | 2018 | 0 | 14 | 12,7 | 522 | 0,044 | 1,36% |
| 2018 | 2019 | 1 | 13 | 11,8 | 425 | 0,048 | 1,41% |

- **No teste de tendência**, a coorte de 2016 tem 6 expostos e pesa 1,6% da estatística. A de 2015 tem 42 e pesa 8,5%; as de 2012 a 2014 somam 89,9%.
- **Com peso de população**, as duas coortes pequenas quase não movem ŝ(k). O efetivo dos expostos da coorte de 2016 (3,9 a 4,9) é a menor base de qualquer célula.

**Células sem controles limpos:** nenhuma. O menor grupo de controles limpos tem 425 municípios (2019), e na célula de 2019 o maior escore de um controle é 0,042 (coorte de 2016).

**Sorteios perdidos:** nenhum.

## 6. Leitura do critério, cenário a cenário

**Critério** (registro prévio, seção 2): no intervalo com o maior dos dois erros-padrão, cobertura bilateral de pelo menos 93% e limite inferior acima do valor verdadeiro em no máximo 3,5% dos sorteios, em todo cenário.

| Cenário | Cobertura | Margem até 93% | Limite inferior acima do verdadeiro | Margem até 3,5% | Critério |
|---|---|---|---|---|---|
| i1. forma 1 + regional 10% | 94,70% | 1,70 | 2,60% | 0,90 | cumpre |
| i2. forma 1 + regional 30% | 95,25% | 2,25 | 2,40% | 1,10 | cumpre |
| i3. forma 1 + regional 50% | 94,50% | 1,50 | 2,90% | 0,60 | cumpre |
| i4. forma 5 + regional 10% | 94,70% | 1,70 | 2,75% | 0,75 | cumpre |
| i5. forma 5 + regional 30% | 94,35% | 1,35 | 3,05% | 0,45 | cumpre |
| i6. forma 5 + regional 50% | 93,85% | 0,85 | 2,95% | 0,55 | cumpre |
| ii1. forma 1, s = 0 | 93,95% | 0,95 | 3,20% | 0,30 | cumpre |
| ii2. forma 1, s = −2% | 94,70% | 1,70 | 2,35% | 1,15 | cumpre |
| ii3. forma 5, s = 0 | 95,70% | 2,70 | 2,30% | 1,20 | cumpre |
| ii4. forma 5, s = −2% | 96,35% | 3,35 | 1,80% | 1,70 | cumpre |
| ii5. forma 1, s = −2%, regional 10% | 94,65% | 1,65 | 2,55% | 0,95 | cumpre |
| ii6. forma 1, s = −2%, regional 30% | 94,90% | 1,90 | 2,55% | 0,95 | cumpre |
| ii7. forma 1, s = −2%, regional 50% | 93,55% | 0,55 | 3,20% | 0,30 | cumpre |
| ii8. forma 5, s = −2%, regional 10% | 95,30% | 2,30 | 2,75% | 0,75 | cumpre |
| ii9. forma 5, s = −2%, regional 30% | 94,65% | 1,65 | 2,55% | 0,95 | cumpre |
| ii10. forma 5, s = −2%, regional 50% | 94,65% | 1,65 | 2,80% | 0,70 | cumpre |

Margens em pontos percentuais.

**Leitura, sem aplicar a consequência.**
- **Os 16 cenários cumprem as duas condições.** Nenhum dos intervalos da regra de decisão falha.
- **Simulação (i):**
  - na forma 1, a cobertura não piora com o componente regional (94,70%, 95,25% e 94,50%);
  - na forma 5, cai de 94,70% para 93,85% de 10% a 50%;
  - o pior caso é i6, com 0,85 ponto de margem na cobertura e 0,55 no lado inferior.
- **Simulação (ii):**
  - os mais próximos do limite são ii1 (forma 1, sem transbordamento, sem componente regional) e ii7 (forma 1, −2%, regional 50%);
  - nos dois, o limite inferior fica acima do verdadeiro em 3,20% dos sorteios, 0,30 ponto abaixo de 3,5%. O erro de Monte Carlo dessa frequência é de 0,39 ponto, de modo que **a margem nesses dois cenários é menor que o erro da própria simulação**;
  - em ii7, a cobertura tem 0,55 ponto de margem, com erro de Monte Carlo de 0,55.
- **Multiplicador:** o menor que levaria cada cenário a 95% de cobertura e a no máximo 2,5% do lado inferior vai de 1,868 (ii4) a 2,070 (ii7). Passa de 1,96 em 13 dos 16 cenários. Não se aplica aqui: a consequência só vale para cenário que falhe o critério.
- **Os dois erros-padrão, cada um sozinho**, não teriam cumprido o critério em todos os cenários:
  - por município: falharia em 7 (i5, i6, ii1, ii7, ii8, ii9 e ii10), com cobertura de até 90,65% e limite inferior acima do verdadeiro em até 4,65%;
  - por região: falharia em 1 (ii1, 3,55% do lado inferior; o por município também dá 3,55% ali);
  - o maior dos dois cumpre em todos.
- **Comparação com a simulação anterior** (seção 14 do passo 3): na forma 1 sem componente regional, o intervalo de θ̂ teve cobertura de 94,10% com o maior dos dois; o de θ̂ − B̂ (ii1) tem 93,95%. O desconto quase não muda a cobertura.
- **O que a simulação não cobre:**
  - formas de ruído e níveis de componente regional fora dos simulados;
  - choques comuns a um estado inteiro, que nenhum dos dois agrupamentos capta;
  - viés de tendência;
  - a diferença entre o valor que θ̂ − B̂ estima e o efeito em resultados potenciais (seção 3c).

## 7. O que se mostrou ambíguo, inviável ou incompleto

Cada item traz o problema, o que fiz para poder executar e as opções de correção, sem escolher entre elas. Nenhum impediu a execução.

**1. Hipótese da coluna dos controles e valor que θ̂ − B̂ estima** (seções 4.4 do passo 3; 3b e 3c acima). *Incompleto.*
- **Problema:**
  - a seção 4.4 escreve a hipótese da soma das duas colunas ("a equipe própria substitui o transbordamento que o município já recebia"), mas não a da coluna dos controles;
  - a coluna dos controles só é o deslocamento exato de θ̂ se o tratado conservar, depois da adoção, o transbordamento que tinha no ano-base. Equivalentemente: sob a substituição, se o alvo for "o efeito da equipe própria menos o transbordamento que o tratado tinha no ano-base";
  - nenhuma das colunas contém a variação, entre o ano-base e t, do transbordamento que os tratados receberiam sem equipe própria. Com os pesos do estimador, 35,5% dos tratados estão expostos no ano-base e 64,2% no ano t;
  - com transbordamento constante s, θ̂ − B̂ fica a s × 0,287 do efeito da equipe própria em resultados potenciais: −0,0057 com s = −2%. Com s negativo isso torna "não se paga" mais difícil de afirmar e a afirmação oposta mais fácil; com s positivo, o contrário.
- **O que fiz:** o registro prévio definiu o valor verdadeiro da simulação (ii) como o valor sem ruído de θ̂ − B̂, que a conferência 3c confirmou. A cobertura não depende desse ponto.
- **Opções:**
  - a) escrever no registro a hipótese da coluna dos controles e o valor que θ̂ − B̂ estima (τ̄ + Σ bₖ(tratados) × s(k)), sem mudar o cálculo;
  - b) acrescentar ao desconto uma parcela para os tratados que passam a ser expostos entre o ano-base e t, com coeficientes calculados só com dados de exposição, como os da coluna dos tratados já expostos, e decidir se ela entra no principal ou na sensibilidade;
  - c) manter o desconto e declarar a distância como limitação, relatando o seu tamanho em função de s ao lado do resultado.

**2. "A cobertura não depende do tamanho do transbordamento simulado"** (formulário, "Statistical models"). *Impreciso.*
- **Problema:**
  - a frase vale para a distribuição da estimativa em torno do seu valor esperado, porque o estimador é linear no desfecho; não vale para o erro-padrão;
  - a função de influência de θ̂ conta como variabilidade a dispersão do termo de transbordamento entre municípios, que na simulação é fixa;
  - com s = −2%, a razão entre erro-padrão médio e desvio-padrão das estimativas passou de 1,002 para 1,089 na forma 5 e de 0,970 para 1,007 na forma 1 (parte disso é erro de Monte Carlo); o erro-padrão de B̂ não muda;
  - os seis cenários regionais de (ii) só existem com s = −2%. Os seus erros-padrão carregam esse termo e não há contrapartida com s = 0;
  - nos dados reais, a dispersão dos efeitos verdadeiros também entra na função de influência; não é óbvio qual das duas referências é a certa.
- **Opções:**
  - a) ler os cenários como registrados (cumprem) e corrigir a frase do formulário;
  - b) rodar os seis cenários regionais de (ii) também com s = 0. São cenários novos, que esta sessão não pode acrescentar; exigiriam decisão sua e novo registro prévio;
  - c) nos sorteios já gravados, descontar do erro-padrão a parte que vem do termo fixo, calculada com um ajuste sem ruído, e recalcular a cobertura. É aproximado (desconsidera o termo cruzado, de média zero), custa segundos e pode mudar a leitura de ii2 e de ii4 a ii10, não o resultado registrado. É uma verificação fora da lista; não a abri.

**3. Função de influência de ŝ(k) com ou sem o termo da estimação dos pesos** (seção 4.3: "pela função de influência"). *Ambíguo.*
- **Problema:** a seção não diz se a função de influência de ŝ(k) inclui a estimação dos pesos das células (a população dos expostos de cada célula).
- **O que fiz:** incluí o termo, como no estimando principal (formulário: "including the estimation of the cohort weights") e em `did::aggte`. O termo é zero quando os efeitos das células são iguais; não medi o seu tamanho.
- **Opções:** a) com o termo, como implementado; b) sem o termo.

**4. Agregação das coortes no teste de tendência** (seção 4.3). *Incompleto.*
- **Problema:** a seção define a estatística ("média dos efeitos nos anos −4, −3 e −2 contra o ano −1") e os grupos, mas não como as coortes de 2012 a 2016 se combinam.
- **O que fiz:** a mesma regra de ŝ(k). Em cada ano, média das coortes com peso da população dos expostos; depois, média simples dos três anos. Como os grupos de cada coorte são os mesmos nos três anos, é o mesmo que pesar cada coorte pela população dos seus expostos: 31,3%, 27,1%, 31,5%, 8,5% e 1,6%.
- **Opções:**
  - a) peso da população dos expostos, como implementado;
  - b) média simples das coortes. A de 2016, com 6 expostos, passaria a pesar 20%;
  - c) peso pelo número de expostos.

**5. "Probabilidade 1" e o corte de escores do `DRDID`** (formulário, "Assumption Violation/Model Non-Convergence"). *Incompleto.*
- **Problema:**
  - o formulário não define "probabilidade 1" numericamente;
  - `drdid_panel` limita o escore a 1 − 10⁻⁶ e, por padrão (`trim.level = 0,995`), tira do cálculo, sem aviso, os controles com escore de 0,995 ou mais. É uma regra do pacote que o desenho não menciona;
  - não há regra para o caso de a célula também falhar só com o logaritmo da população;
  - nada disso ocorreu aqui: o maior escore de um controle foi 0,640.
- **Opções:**
  - a) definir "probabilidade 1" como escore de 1 − 10⁻⁶ ou mais, e declarar o corte de 0,995 do pacote;
  - b) definir "probabilidade 1" como escore de 0,995 ou mais, para que o corte do pacote acione a regra do formulário;
  - c) desligar o corte (`trim.level = 1`).
  - Em qualquer caso, falta escolher o que fazer se a célula também falhar só com o logaritmo da população: excluir a célula e relatar, ou estimar sem covariáveis.

**6. Erro-padrão do desconto na regra (a2)** (seção 12 do passo 3). *Ambíguo.*
- **Problema:**
  - a regra diz que ep é "o maior dos dois erros-padrão do espelho", mas, para ep_B, só "o erro-padrão do desconto", sem dizer o agrupamento;
  - a regra trata a covariância entre o espelho e o desconto como zero. Na simulação, a correlação entre θ̂ e B̂ foi negativa, de até −0,19 com o agrupamento por região, o que torna √(ep² + ep_B²) um pouco menor que o erro-padrão conjunto;
  - na condição com desconto, usei o maior entre os dois erros-padrão da função de influência conjunta de θ̂ − B̂, e não a combinação do maior de cada um.
- **Opções:**
  - a) ep_B como o maior dos dois, como ep;
  - b) ep_B com o mesmo agrupamento que deu ep;
  - c) trocar √(ep² + ep_B²) pelo erro-padrão conjunto do espelho e do desconto. Os dois saem dos mesmos dados sem equipe própria, e a covariância pode ser calculada pelas funções de influência.

**7. Cobertura do intervalo com desconto quando B̂ é positivo** (seção 4.4 do passo 3; formulário). *Incompleto.*
- **Problema:**
  - a condição com desconto só se aplica quando B̂ é positivo; a simulação mediu a cobertura em todos os sorteios, como registrado;
  - com s = 0, B̂ foi positivo em cerca de metade dos sorteios;
  - a cobertura condicional a B̂ > 0 não foi calculada.
- **Opções:**
  - a) manter a cobertura em todos os sorteios, como registrado;
  - b) relatar também a cobertura condicional a B̂ > 0, a partir dos sorteios já gravados. Custa segundos, pode mudar a leitura de ii1 e ii3 (nos demais, B̂ é positivo em mais de 99% dos sorteios) e é uma verificação fora da lista; não a abri.

## 8. Arquivos

| Arquivo | Conteúdo |
|---|---|
| `logs/passo4_prerun.txt` | Registro prévio (commit `c5db605`) |
| `R/21_spillover.R` | Estimador do transbordamento, desconto, erros-padrão, teste de tendência, diagnóstico do escore |
| `R/22_coverage_simulation_passo4.R` | Conferências sem ruído, cronometragem e as duas simulações |
| `data/passo4_noise_free_checks.csv` | Item 3, todas as identidades |
| `data/passo4_target_contrast.csv` | Valor verdadeiro de (ii) contra o efeito em resultados potenciais |
| `data/passo4_spillover_cells.csv` | As 44 células do transbordamento: expostos, controles limpos, efetivos, peso dentro de k |
| `data/passo4_ps_diagnostics.csv` | Escore de propensão das 77 células |
| `data/passo4_sim_i_draws.csv`, `data/passo4_sim_ii_draws.csv` | Os sorteios |
| `data/passo4_coverage_summary.csv` | Resumo por cenário e por erro-padrão |
| `data/passo4_simulation_meta.csv` | Sementes, processos, horários, versões |
| `logs/passo4_checks_console.txt`, `logs/passo4_simulation_console.txt` | Saída do console |
