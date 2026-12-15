# Melhor em Casa — Passo 4b: desconto completo e seis cenários novos (14/12/2026)

**Situação.**
- **Registro prévio:** decisões D1 a D5, critério, 16 cenários, sementes, valores verdadeiros e número de sorteios em `logs/passo4b_prerun.txt`, enviado ao GitHub antes de qualquer código desta etapa (commit `5723a20`, 14/12/2026, 20:44). O prompt desta sessão foi para um commit à parte (`9c8f7c5`).
- **Dados:** nenhum arquivo do SIH foi baixado ou lido; nenhum dado de desfecho, nem agregado. Só exposição, população do Censo 2010 e regiões de saúde.
- **Desenho:** nenhuma mudança além de D1 a D5. Não foram editados o passo 3, o formulário, `R/17`, `R/21`, `R/22` nem os arquivos `data/passo4_*`; os seus SHA-256 seguem os do registro prévio. D1 a D5 ainda não foram escritos no formulário (não era tarefa desta sessão). O SHA-256 do formulário no registro difere do registrado no passo 4 porque o arquivo mudou no commit `a481b53`, anterior a esta sessão.
- **Consequência de uma falha:** não aplicada; aqui só se informa o resultado.

## 1. Resumo

- **Coeficientes (D1):** os nove aₖ, cₖ e dₖ coincidem com os valores de referência na quarta casa. Σ a = 0,6422852, Σ c = 0,2873635, Σ d = 0,0251967.
- **Conferência sem ruído:** θ̂ − D̂ é igual ao efeito incremental em resultados potenciais nas três hipóteses (substitui, mantém o do ano-base, continua). Maior diferença: 6,9 × 10⁻¹⁸.
  - A coluna dos controles do passo 4 só fechava na hipótese "mantém" (passo 4, seção 3b).
  - O desconto completo fecha qualquer que seja o que acontece ao transbordamento depois da adoção própria.
- **Bloco A reproduz o passo 4:** est, se_mun e se_reg de θ̂ − B̂ batem com os 20.000 sorteios publicados. Maior diferença: 4,1 × 10⁻¹⁵, contra o limite de 10⁻¹⁰.
- **Simulações:** 16 cenários, 32.000 ajustes, nenhum sorteio perdido, nenhum aviso.
  - **Os 22 resumos cumprem o critério** no intervalo com o maior dos dois erros-padrão: θ̂ − D̂ nos 16 cenários e θ̂ − B̂ nos 6 novos.
  - **θ̂ − D̂:** menor cobertura de 94,05% (ii1). Maior frequência do limite inferior acima do verdadeiro: 3,20% (ii1), com margem de 0,30 ponto até 3,5%, menor que o erro de Monte Carlo (0,39 ponto). É o mesmo número de θ̂ − B̂ nesse cenário no passo 4.
  - **θ̂ − B̂ nos cenários novos:** menor cobertura de 93,75% e limite inferior acima do verdadeiro em 3,05%, os dois em ii15 (forma 5, s = 0, regional 30%).
- **D̂ positivo:** em cerca de metade dos sorteios com s = 0 (48,6% a 50,9%) e em 12,1% a 31,8% com s = −2%. Com s constante, E[D̂] = s × Σ d = s × 0,025, quase zero, porque os dₖ mudam de sinal em k = 3.
- **Correlação média entre θ̂ e D̂:** positiva. Por município, de +0,013 a +0,050; por região, de +0,012 a +0,172, crescendo com o componente regional. A de θ̂ com B̂ era negativa no passo 4. O erro-padrão de θ̂ − D̂ fica de 2% a 10% abaixo do de θ̂ − B̂.
- **Erro-padrão inflado pelo termo fixo do transbordamento (passo 4, seção 7, item 2):**
  - **Também aparece em θ̂ − D̂:** na forma 5 sem componente regional, a razão entre erro-padrão médio e desvio-padrão das estimativas vai de 0,997 (s = 0) a 1,097 (s = −2%).
  - **Os cenários de D2 (s = 0 com componente regional) cumprem o critério**, mas com margens menores. Na forma 5, a cobertura de θ̂ − B̂ fica de 0,30 a 1,05 ponto abaixo da dos cenários com s = −2%.
- **Consequência:** não aplicada.

## 2. O que foi implementado

**`R/23_discount_complete.R`.** Carrega `R/21_spillover.R` (que carrega `R/17`), sem alterar nenhum dos dois.

| Item | Função | O que faz |
|---|---|---|
| 2. Coeficientes | `dc_coefficients()` | aₖ: parcela dos tratados (coortes 2011–2016) com t − h = k, em t = g + e, com peso da população de 2010 dentro de cada ano de evento e média simples de e = 1, 2, 3. É a agregação do estimador principal. h é o ano em que o primeiro outro município da região adota (`other_first` de `data/design_universe_exposure.csv`). Depois, cₖ = aₖ + b_cohortₖ e dₖ = b_comparisonₖ + cₖ, com as duas colunas de `data/design_spillover_discount_coefficients.csv`, que não foi alterado |
| 2. Leitura | `dc_read_coefficients()` | Lê `data/passo4b_discount_coefficients.csv` (k de 0 a 8 e a linha da soma) e confere que k vai de 0 a 8 |
| 3. Estimador | `dc_discounted()` | D̂ = Σ dₖ × ŝ(k), k de 0 a 8, com os ŝ(k) de `sp_estimate()`. A função de influência de D̂ é Σ dₖ × a de ŝ(k), já com o termo dos pesos (D3). A de θ̂ − D̂ é a de θ̂ menos a de D̂. Erros-padrão por município, por região de saúde e o maior dos dois, como em `sp_discounted()`. A covariância e a correlação entre θ̂ e D̂ saem das mesmas funções |
| Execução direta | bloco final do arquivo | Calcula os coeficientes, compara com os valores de referência na quarta casa (para se algum diferir) e grava o arquivo |

**`R/24_coverage_simulation_passo4b.R`**, com três modos:
- `checks`: o item 4.
- `timing <n> <processos>`: cronometragem, sem gravar nem imprimir estimativas.
- `run <processos>`: blocos A e B.

O processo gerador é cópia literal do de `R/22` (efeito fixo, tendências, τ(e), transbordamento, ruído das formas 1 e 5, componente regional), com a mesma ordem de sorteio. Isso é o que permite reproduzir o bloco A. O modo `run` se recusa a começar se:
- os coeficientes gravados diferirem dos recalculados;
- a conferência sem ruído não fechar;
- houver menos de 16 processos.

Ele também para antes de qualquer resumo se o bloco A não reproduzir os sorteios publicados.

## 3. Coeficientes (item 2)

| k | b_comparison | b_cohort | a | c = a + b_cohort | d = b_comparison + c |
|---|---|---|---|---|---|
| 0 | +0,012243 | −0,130864 | 0,065323 | −0,065541 | −0,053299 |
| 1 | −0,028200 | −0,133515 | 0,097366 | −0,036149 | −0,064349 |
| 2 | −0,056709 | −0,073632 | 0,117614 | +0,043981 | −0,012728 |
| 3 | −0,073211 | −0,008950 | 0,138809 | +0,129859 | +0,056648 |
| 4 | −0,059481 | −0,007961 | 0,112670 | +0,104710 | +0,045228 |
| 5 | −0,036604 | 0 | 0,072032 | +0,072032 | +0,035429 |
| 6 | −0,015575 | 0 | 0,030181 | +0,030181 | +0,014606 |
| 7 | −0,003587 | 0 | 0,005637 | +0,005637 | +0,002050 |
| 8 | −0,001041 | 0 | 0,002654 | +0,002654 | +0,001612 |
| **Soma** | **−0,262167** | **−0,354922** | **0,642285** | **+0,287363** | **+0,025197** |

**Contra os valores de referência** (seis casas do arquivo; a comparação é na quarta):

| Quantidade | Referência | Calculado | Quarta casa |
|---|---|---|---|
| Σ a | 0,642285 | 0,6422852 | igual |
| Σ c | 0,287363 | 0,2873635 | igual |
| Σ d | 0,025197 | 0,0251967 | igual |
| d₀ a d₄ | −0,0533; −0,0643; −0,0127; +0,0566; +0,0452 | −0,0532985; −0,0643490; −0,0127283; +0,0566480; +0,0452283 | iguais |
| d₅ + … + d₈ | +0,0537 | +0,0536962 | igual |

**Ligação com o passo 4.**
- **Σ a = 0,642** é a parcela dos tratados expostos no ano t (passo 4, seção 3c).
- **−Σ b_cohort = 0,355** é a dos expostos no ano-base.
- **Σ c = 0,287** são os 28,7 pontos de diferença: tratados cuja região ganha outra equipe entre o ano-base e t. É a parcela que nenhuma coluna do passo 3 continha, e D̂ − B̂ = Σ cₖ × ŝ(k).
- **Sinal dos dₖ:** negativos de k = 0 a 2, positivos de k = 3 em diante. Por isso Σ d é pequeno e, com transbordamento constante, D̂ fica perto de zero (seção 5).

Arquivo: `data/passo4b_discount_coefficients.csv`. Console: `logs/passo4b_coefficients_console.txt`.

## 4. Conferência sem ruído (item 4)

**Processo gerador.** O de `R/22`, sem ruído. Efeito fixo do município sorteado uma vez, com a semente 2026121205.

| Componente | Quem recebe | Em que anos |
|---|---|---|
| Efeito fixo, N(0; 0,3²) | Os 1.599 municípios do universo | Todos |
| Tendência comum, 0,01 × (t − 2008) | Todos | Todos |
| Tendência ligada ao porte, 0,004 × (ln pop2010 − média) × (t − 2008) | Todos | Todos |
| Efeito do programa τ(e) = −0,04 − 0,01 × min(e, 3), e = t − g; média dos anos 1 a 3 = −0,060 | Quem tem adoção própria | t ≥ g |
| Transbordamento s(k) = −0,01 × (k + 1), k = t − h (de −0,01 a −0,09) | Municípios com outro município da região tratado desde h | Sem equipe própria: de h em diante. Com equipe própria: conforme a hipótese |
| Ruído | Ninguém | — |

| Hipótese | Transbordamento do município com equipe própria (t ≥ g) |
|---|---|
| Substitui | 0 |
| Mantém o do ano-base | s(g − 1 − h), se h ≤ g − 1; senão 0 |
| Continua | s(t − h), se h ≤ t |

**Efeito incremental em resultados potenciais.** Calculado direto do processo gerador, sem passar pelo estimador:
- **Média:** de Y(1) − Y(0) nos tratados das coortes 2011–2016, em t = g + e, com peso da população dentro de cada e e média de e = 1, 2, 3.
- **Y(1):** o resultado gerado.
- **Y(0):** o mesmo município sem equipe própria e com s(t − h) quando h ≤ t.

| Hipótese | θ̂ | B̂ | D̂ | θ̂ − D̂ | Efeito em resultados potenciais | Diferença |
|---|---|---|---|---|---|---|
| Substitui | −0,0413434993 | +0,0117125613 | −0,0057827082 | −0,0355607911 | −0,0355607911 | 6,9 × 10⁻¹⁸ |
| Mantém o do ano-base | −0,0482874387 | +0,0117125613 | −0,0057827082 | −0,0425047305 | −0,0425047305 | 6,9 × 10⁻¹⁸ |
| Continua | −0,0657827082 | +0,0117125613 | −0,0057827082 | −0,0600000000 | −0,0600000000 | 0 |

**Decomposição do efeito em resultados potenciais:**

| Hipótese | τ̄ | Transbordamento com equipe própria | Transbordamento sem equipe própria (Σ aₖ × s(k)) | Efeito = τ̄ + com − sem |
|---|---|---|---|---|
| Substitui | −0,060 | 0 | −0,0244392089 | −0,0355607911 |
| Mantém o do ano-base | −0,060 | −0,0069439393 | −0,0244392089 | −0,0425047305 |
| Continua | −0,060 | −0,0244392089 | −0,0244392089 | −0,060 |

**Leitura.**
- **Fecha nas três hipóteses, no arredondamento da máquina.**
- **O que muda entre as hipóteses é o próprio efeito**, não a distância entre ele e θ̂ − D̂. O transbordamento que o tratado com equipe própria conserva aparece em θ̂ e em Y(1), e D̂ desconta todo o que ele teria sem equipe própria.
- **D̂ e B̂ não dependem da hipótese:** expostos e controles limpos não têm equipe própria até t + 1.

**Linhas informativas.** Não eram exigidas; foram anunciadas antes de rodar e custaram cerca de 1 segundo.

| Quantidade | Diferença |
|---|---|
| maior \|ŝ(k) − s(k)\| | 1,4 × 10⁻¹⁷ |
| D̂ − Σ dₖ × s(k) | 1,7 × 10⁻¹⁸ |
| B̂ − Σ bₖ × s(k) | 0 |
| θ̂ − D̂ com s constante de −0,02, hipótese "substitui" (o processo do bloco A), contra −0,060 − s × Σ a | 6,9 × 10⁻¹⁸ (valor: −0,0471542958018) |
| O mesmo, contra o valor escrito no registro prévio, com 10 casas (−0,0471542958) | −1,8 × 10⁻¹², arredondamento do valor escrito |

Arquivos: `data/passo4b_noise_free_checks.csv`, `data/passo4b_truth_check.csv`. Console: `logs/passo4b_checks_console.txt`.

## 5. Simulações (item 5)

**Execução.**

| Etapa | Resultado |
|---|---|
| Cronometragem | 40 sorteios por cenário, semente 1, 16 processos: 0,23 s por sorteio no bloco A e 0,38 s no B, em tempo de relógio. Total estimado de 153 minutos, abaixo do limite de 4 horas. Nada gravado nem impresso |
| Bloco A (ii1 a ii10) | Semente 2026121202, 20.000 ajustes, das 20:50:53 às 21:57:58 |
| Bloco B (ii11 a ii16) | Semente 2026121204, 12.000 ajustes, das 21:58:01 às 22:43:25 |
| Processos | 16 (a máquina tem 20 núcleos lógicos) |
| Perdas | Nenhum sorteio falhou; nenhum aviso nos 32.000 ajustes |
| Versões | R 4.6.2, DRDID 1.4.1, furrr 0.4.0 |

**Reprodução do bloco A**, sorteio a sorteio, antes de qualquer resumo (`data/passo4b_block_A_reproduction.csv`):

| Coluna publicada | Sorteios comparados | Ausentes | Maior diferença absoluta |
|---|---|---|---|
| est (θ̂ − B̂) | 20.000 | 0 | 4,1 × 10⁻¹⁵ |
| se_mun | 20.000 | 0 | 1,8 × 10⁻¹⁵ |
| se_reg | 20.000 | 0 | 1,8 × 10⁻¹⁵ |

Para θ̂ − B̂ em ii1 a ii10 vale o resultado publicado no passo 4, que não é resumido de novo.

**Como ler as tabelas.** Como no passo 4:
- **Viés médio:** média de estimativa − valor verdadeiro.
- **Ep médio ÷ dp:** erro-padrão médio dividido pelo desvio-padrão das estimativas.
- **Cobertura:** intervalo de ± 1,96 erro-padrão.
- **Menor multiplicador:** o menor valor que levaria o cenário a 95% de cobertura e a no máximo 2,5% de limite inferior acima do verdadeiro, nos mesmos sorteios e sem piso de 1,96.
- **Erro de Monte Carlo das coberturas da coluna "maior dos dois":** de 0,41 a 0,54 ponto.
- **Valores verdadeiros:**
  - θ̂ − D̂: −0,060 com s = 0; −0,0471542958 com s = −2%.
  - θ̂ − B̂: −0,060 em ii11 a ii16.

**θ̂ − D̂, os 16 cenários.**

| Cenário | Erro-padrão | Sorteios | Viés médio | Ep médio ÷ dp das estimativas | Cobertura | Limite inferior acima do verdadeiro | Limite superior abaixo | Menor multiplicador |
|---|---|---|---|---|---|---|---|---|
| ii1. forma 1, s = 0 | município | 2.000 | +0,00045 | 0,960 | 93,65% | 3,40% | 2,95% | 2,083 |
|  | região | 2.000 | +0,00045 | 0,957 | 93,15% | 3,80% | 3,05% | 2,093 |
|  | maior dos dois | 2.000 | +0,00045 | 0,981 | 94,05% | 3,20% | 2,75% | 2,034 |
| ii2. forma 1, s = −2% | município | 2.000 | −0,00006 | 0,983 | 94,40% | 2,60% | 3,00% | 2,006 |
|  | região | 2.000 | −0,00006 | 0,985 | 94,25% | 2,75% | 3,00% | 2,057 |
|  | maior dos dois | 2.000 | −0,00006 | 1,007 | 94,80% | 2,40% | 2,80% | 1,970 |
| ii3. forma 5, s = 0 | município | 2.000 | −0,00009 | 0,977 | 94,85% | 2,25% | 2,90% | 1,998 |
|  | região | 2.000 | −0,00009 | 0,974 | 94,35% | 2,45% | 3,20% | 2,008 |
|  | maior dos dois | 2.000 | −0,00009 | 0,997 | 95,05% | 2,15% | 2,80% | 1,920 |
| ii4. forma 5, s = −2% | município | 2.000 | +0,00005 | 1,050 | 95,90% | 2,25% | 1,85% | 1,889 |
|  | região | 2.000 | +0,00005 | 1,084 | 96,40% | 1,90% | 1,70% | 1,866 |
|  | maior dos dois | 2.000 | +0,00005 | 1,097 | 96,50% | 1,90% | 1,60% | 1,836 |
| ii5. forma 1, s = −2%, regional 10% | município | 2.000 | −0,00002 | 0,994 | 94,40% | 2,70% | 2,90% | 2,015 |
|  | região | 2.000 | −0,00002 | 1,001 | 94,60% | 2,55% | 2,85% | 1,997 |
|  | maior dos dois | 2.000 | −0,00002 | 1,021 | 95,10% | 2,35% | 2,55% | 1,941 |
| ii6. forma 1, s = −2%, regional 30% | município | 2.000 | −0,00006 | 0,985 | 94,30% | 2,50% | 3,20% | 2,008 |
|  | região | 2.000 | −0,00006 | 0,999 | 94,80% | 2,30% | 2,90% | 1,976 |
|  | maior dos dois | 2.000 | −0,00006 | 1,015 | 95,15% | 2,20% | 2,65% | 1,944 |
| ii7. forma 1, s = −2%, regional 50% | município | 2.000 | −0,00027 | 0,951 | 93,40% | 3,20% | 3,40% | 2,100 |
|  | região | 2.000 | −0,00027 | 0,968 | 93,80% | 2,95% | 3,25% | 2,098 |
|  | maior dos dois | 2.000 | −0,00027 | 0,982 | 94,10% | 2,80% | 3,10% | 2,050 |
| ii8. forma 5, s = −2%, regional 10% | município | 2.000 | +0,00018 | 0,982 | 94,35% | 2,90% | 2,75% | 2,054 |
|  | região | 2.000 | +0,00018 | 1,023 | 94,75% | 2,70% | 2,55% | 1,990 |
|  | maior dos dois | 2.000 | +0,00018 | 1,033 | 95,05% | 2,60% | 2,35% | 1,975 |
| ii9. forma 5, s = −2%, regional 30% | município | 2.000 | +0,00012 | 0,936 | 93,20% | 3,40% | 3,40% | 2,100 |
|  | região | 2.000 | +0,00012 | 0,985 | 94,40% | 2,75% | 2,85% | 2,027 |
|  | maior dos dois | 2.000 | +0,00012 | 0,993 | 94,50% | 2,70% | 2,80% | 2,004 |
| ii10. forma 5, s = −2%, regional 50% | município | 2.000 | −0,00005 | 0,941 | 93,80% | 3,35% | 2,85% | 2,130 |
|  | região | 2.000 | −0,00005 | 0,995 | 94,85% | 2,65% | 2,50% | 1,970 |
|  | maior dos dois | 2.000 | −0,00005 | 1,002 | 94,95% | 2,65% | 2,40% | 1,970 |
| ii11. forma 1, s = 0, regional 10% | município | 2.000 | +0,00016 | 1,002 | 95,25% | 2,70% | 2,05% | 1,998 |
|  | região | 2.000 | +0,00016 | 1,003 | 94,80% | 2,70% | 2,50% | 1,998 |
|  | maior dos dois | 2.000 | +0,00016 | 1,024 | 95,75% | 2,35% | 1,90% | 1,923 |
| ii12. forma 1, s = 0, regional 30% | município | 2.000 | +0,00027 | 0,956 | 93,75% | 3,35% | 2,90% | 2,114 |
|  | região | 2.000 | +0,00027 | 0,964 | 94,15% | 3,30% | 2,55% | 2,109 |
|  | maior dos dois | 2.000 | +0,00027 | 0,982 | 94,45% | 3,05% | 2,50% | 2,042 |
| ii13. forma 1, s = 0, regional 50% | município | 2.000 | −0,00012 | 0,985 | 94,85% | 2,25% | 2,90% | 1,971 |
|  | região | 2.000 | −0,00012 | 0,999 | 94,80% | 2,35% | 2,85% | 1,996 |
|  | maior dos dois | 2.000 | −0,00012 | 1,016 | 95,30% | 2,00% | 2,70% | 1,928 |
| ii14. forma 5, s = 0, regional 10% | município | 2.000 | +0,00013 | 0,941 | 93,10% | 3,85% | 3,05% | 2,116 |
|  | região | 2.000 | +0,00013 | 0,966 | 93,90% | 3,35% | 2,75% | 2,064 |
|  | maior dos dois | 2.000 | +0,00013 | 0,978 | 94,25% | 3,10% | 2,65% | 2,040 |
| ii15. forma 5, s = 0, regional 30% | município | 2.000 | −0,00002 | 0,949 | 93,45% | 3,20% | 3,35% | 2,077 |
|  | região | 2.000 | −0,00002 | 0,993 | 94,65% | 2,70% | 2,65% | 1,985 |
|  | maior dos dois | 2.000 | −0,00002 | 1,001 | 94,95% | 2,45% | 2,60% | 1,960 |
| ii16. forma 5, s = 0, regional 50% | município | 2.000 | +0,00002 | 0,919 | 92,40% | 3,65% | 3,95% | 2,147 |
|  | região | 2.000 | +0,00002 | 0,966 | 94,10% | 2,95% | 2,95% | 2,011 |
|  | maior dos dois | 2.000 | +0,00002 | 0,973 | 94,30% | 2,80% | 2,90% | 2,005 |

**θ̂ − B̂, os seis cenários novos.**

| Cenário | Erro-padrão | Sorteios | Viés médio | Ep médio ÷ dp das estimativas | Cobertura | Limite inferior acima do verdadeiro | Limite superior abaixo | Menor multiplicador |
|---|---|---|---|---|---|---|---|---|
| ii11. forma 1, s = 0, regional 10% | município | 2.000 | +0,00011 | 0,991 | 94,80% | 2,60% | 2,60% | 2,003 |
|  | região | 2.000 | +0,00011 | 1,003 | 94,80% | 2,55% | 2,65% | 1,995 |
|  | maior dos dois | 2.000 | +0,00011 | 1,018 | 95,10% | 2,40% | 2,50% | 1,911 |
| ii12. forma 1, s = 0, regional 30% | município | 2.000 | +0,00021 | 0,929 | 93,20% | 3,65% | 3,15% | 2,148 |
|  | região | 2.000 | +0,00021 | 0,962 | 94,05% | 3,10% | 2,85% | 2,087 |
|  | maior dos dois | 2.000 | +0,00021 | 0,970 | 94,45% | 2,90% | 2,65% | 2,061 |
| ii13. forma 1, s = 0, regional 50% | município | 2.000 | −0,00012 | 0,941 | 93,00% | 3,15% | 3,85% | 2,065 |
|  | região | 2.000 | −0,00012 | 0,992 | 94,40% | 2,45% | 3,15% | 1,981 |
|  | maior dos dois | 2.000 | −0,00012 | 0,996 | 94,55% | 2,40% | 3,05% | 1,978 |
| ii14. forma 5, s = 0, regional 10% | município | 2.000 | +0,00015 | 0,882 | 92,20% | 4,20% | 3,60% | 2,233 |
|  | região | 2.000 | +0,00015 | 0,957 | 94,20% | 3,05% | 2,75% | 2,036 |
|  | maior dos dois | 2.000 | +0,00015 | 0,958 | 94,25% | 3,00% | 2,75% | 2,036 |
| ii15. forma 5, s = 0, regional 30% | município | 2.000 | −0,00007 | 0,868 | 91,00% | 4,30% | 4,70% | 2,327 |
|  | região | 2.000 | −0,00007 | 0,982 | 93,75% | 3,05% | 3,20% | 2,060 |
|  | maior dos dois | 2.000 | −0,00007 | 0,982 | 93,75% | 3,05% | 3,20% | 2,060 |
| ii16. forma 5, s = 0, regional 50% | município | 2.000 | +0,00006 | 0,851 | 90,35% | 4,75% | 4,90% | 2,329 |
|  | região | 2.000 | +0,00006 | 0,978 | 94,35% | 2,70% | 2,95% | 2,026 |
|  | maior dos dois | 2.000 | +0,00006 | 0,978 | 94,35% | 2,70% | 2,95% | 2,026 |

**D̂ positivo e correlação média entre θ̂ e D̂.**
- **D̂ > 0:** é a condição (3) de D1, que só vale nesses sorteios.
- **B̂ > 0:** contado nos cenários novos; para ii1 a ii10, ver o passo 4.
- **Correlação:** média, nos 2.000 sorteios, da correlação entre θ̂ e D̂ dada pelas funções de influência agrupadas.

| Cenário | D̂ > 0 | B̂ > 0 | Correlação θ̂–D̂, por município | Correlação θ̂–D̂, por região |
|---|---|---|---|---|
| ii1. forma 1, s = 0 | 988 (49,4%) | — | +0,045 | +0,045 |
| ii2. forma 1, s = −2% | 459 (22,9%) | — | +0,044 | +0,043 |
| ii3. forma 5, s = 0 | 1.018 (50,9%) | — | +0,013 | +0,012 |
| ii4. forma 5, s = −2% | 242 (12,1%) | — | +0,014 | +0,015 |
| ii5. forma 1, s = −2%, regional 10% | 467 (23,4%) | — | +0,041 | +0,059 |
| ii6. forma 1, s = −2%, regional 30% | 563 (28,1%) | — | +0,043 | +0,087 |
| ii7. forma 1, s = −2%, regional 50% | 636 (31,8%) | — | +0,046 | +0,107 |
| ii8. forma 5, s = −2%, regional 10% | 420 (21,0%) | — | +0,022 | +0,109 |
| ii9. forma 5, s = −2%, regional 30% | 545 (27,2%) | — | +0,031 | +0,156 |
| ii10. forma 5, s = −2%, regional 50% | 623 (31,1%) | — | +0,027 | +0,170 |
| ii11. forma 1, s = 0, regional 10% | 991 (49,5%) | 1.018 (50,9%) | +0,050 | +0,072 |
| ii12. forma 1, s = 0, regional 30% | 991 (49,5%) | 1.023 (51,1%) | +0,042 | +0,086 |
| ii13. forma 1, s = 0, regional 50% | 989 (49,5%) | 1.002 (50,1%) | +0,042 | +0,103 |
| ii14. forma 5, s = 0, regional 10% | 994 (49,7%) | 981 (49,0%) | +0,022 | +0,114 |
| ii15. forma 5, s = 0, regional 30% | 972 (48,6%) | 1.046 (52,3%) | +0,028 | +0,156 |
| ii16. forma 5, s = 0, regional 50% | 988 (49,4%) | 1.003 (50,1%) | +0,029 | +0,172 |

**Observações sobre as tabelas.**
- **D̂ quase nunca se afasta de zero.**
  - Com s = −2%, a média de D̂ nos sorteios vai de −0,00048 a −0,00055. É s × Σ d = −0,0005.
  - O desvio-padrão de D̂ (0,00042 a 0,00106) é da mesma ordem dessa média. Por isso D̂ é positivo em 12% a 32% dos sorteios, mais vezes quanto maior o componente regional.
  - Com s = 0, D̂ é positivo em cerca de metade dos sorteios.
  - O sinal de D̂ nos dados reais vai depender sobretudo do perfil de s(k), porque os dₖ são negativos de k = 0 a 2 e positivos de k = 3 em diante (seção 7, item 2).
- **Viés:**
  - Em nenhum cenário passa de 0,07 desvio-padrão das estimativas.
  - O maior é o de ii1 (+0,00045, 2,7 erros de Monte Carlo). Vêm depois ii8 (2,1) e ii12 (1,5).
  - ii1 e ii8 são os mesmos sorteios de θ̂ do passo 4, em que θ̂ − B̂ tinha viés da mesma ordem nesses dois cenários.
  - A conferência sem ruído mostra que o valor sem ruído é o verdadeiro; leio isso como flutuação de Monte Carlo, como no passo 4.
- **Qual erro-padrão é o maior:** o agrupado por região é o maior, para θ̂ − D̂, em 46% (ii1) a 80% (ii10 e ii16) dos sorteios, crescendo com o componente regional.
- **θ̂ − D̂ é mais preciso que θ̂ − B̂ nos mesmos sorteios.** O erro-padrão médio (maior dos dois) de θ̂ − D̂ fica de 1,7% (ii2) a 9,6% (ii16) abaixo do de θ̂ − B̂. Duas razões:
  - D̂ varia menos que B̂: desvio-padrão de 0,00042 a 0,00106, contra 0,00078 a 0,00208;
  - a correlação de θ̂ com D̂ é positiva, e a de θ̂ com B̂ é negativa.
- **Correlação entre θ̂ e D̂:**
  - **Média:** pequena por município (+0,013 a +0,050); por região, de +0,012 a +0,172, crescendo com o componente regional.
  - **Variação entre sorteios:** grande; desvio-padrão de cerca de 0,10 em ii1 e ii10, pela agrupada por município.
  - **Efeito na combinação das variâncias:** com correlação positiva, √(ep² + ep_D²) é maior que o erro-padrão conjunto de θ̂ − D̂. Uma combinação que trate a covariância como zero seria conservadora para D̂, ao contrário do que ocorre com B̂ (passo 4, seção 7, item 6).
- **Erro-padrão inflado pelo termo fixo do transbordamento** (passo 4, seção 7, item 2). Os cenários de D2 dão a contrapartida com s = 0 dos seis cenários regionais. Erro-padrão médio de θ̂ por município:

| Forma | Componente regional | s = 0 (ii11 a ii16) | s = −2% (ii5 a ii10) | Variação |
|---|---|---|---|---|
| Forma 1 | 10% | 0,007337 | 0,007374 | +0,5% |
| Forma 1 | 30% | 0,007931 | 0,007994 | +0,8% |
| Forma 1 | 50% | 0,008509 | 0,008598 | +1,0% |
| Forma 5 | 10% | 0,003513 | 0,003688 | +5,0% |
| Forma 5 | 30% | 0,004881 | 0,005017 | +2,8% |
| Forma 5 | 50% | 0,005942 | 0,006020 | +1,3% |

  - **Sem componente regional,** a variação foi de +1,1% na forma 1 e +9,7% na forma 5 (passo 4).
  - **O efeito encolhe à medida que o componente regional cresce**, porque o ruído regional passa a dominar o erro-padrão.
  - **Em θ̂ − D̂,** a razão entre erro-padrão médio e desvio-padrão das estimativas, na forma 5 sem componente regional, vai de 0,997 (ii3) a 1,097 (ii4). Também aqui a inflação aparece.
  - **Em θ̂ − B̂, forma 5,** a razão com s = 0 é 0,958, 0,982 e 0,978 (10%, 30%, 50%), contra 1,017, 0,994 e 0,990 com s = −2%. A cobertura é 1,05, 0,90 e 0,30 ponto menor. Os blocos usam sementes diferentes; o erro de Monte Carlo da razão é de cerca de 1,6%.
  - **Na forma 1,** as diferenças ficam dentro desse erro.

## 6. Leitura do critério, cenário a cenário

**Critério** (registro prévio, seção 3): no intervalo com o maior dos dois erros-padrão, cobertura bilateral de pelo menos 93% e limite inferior acima do valor verdadeiro em no máximo 3,5% dos sorteios, em todo cenário.

| Quantidade | Cenário | Cobertura | Margem até 93% | Limite inferior acima do verdadeiro | Margem até 3,5% | Critério |
|---|---|---|---|---|---|---|
| θ̂ − D̂ | ii1. forma 1, s = 0 | 94,05% | 1,05 | 3,20% | 0,30 | cumpre |
| θ̂ − D̂ | ii2. forma 1, s = −2% | 94,80% | 1,80 | 2,40% | 1,10 | cumpre |
| θ̂ − D̂ | ii3. forma 5, s = 0 | 95,05% | 2,05 | 2,15% | 1,35 | cumpre |
| θ̂ − D̂ | ii4. forma 5, s = −2% | 96,50% | 3,50 | 1,90% | 1,60 | cumpre |
| θ̂ − D̂ | ii5. forma 1, s = −2%, regional 10% | 95,10% | 2,10 | 2,35% | 1,15 | cumpre |
| θ̂ − D̂ | ii6. forma 1, s = −2%, regional 30% | 95,15% | 2,15 | 2,20% | 1,30 | cumpre |
| θ̂ − D̂ | ii7. forma 1, s = −2%, regional 50% | 94,10% | 1,10 | 2,80% | 0,70 | cumpre |
| θ̂ − D̂ | ii8. forma 5, s = −2%, regional 10% | 95,05% | 2,05 | 2,60% | 0,90 | cumpre |
| θ̂ − D̂ | ii9. forma 5, s = −2%, regional 30% | 94,50% | 1,50 | 2,70% | 0,80 | cumpre |
| θ̂ − D̂ | ii10. forma 5, s = −2%, regional 50% | 94,95% | 1,95 | 2,65% | 0,85 | cumpre |
| θ̂ − D̂ | ii11. forma 1, s = 0, regional 10% | 95,75% | 2,75 | 2,35% | 1,15 | cumpre |
| θ̂ − D̂ | ii12. forma 1, s = 0, regional 30% | 94,45% | 1,45 | 3,05% | 0,45 | cumpre |
| θ̂ − D̂ | ii13. forma 1, s = 0, regional 50% | 95,30% | 2,30 | 2,00% | 1,50 | cumpre |
| θ̂ − D̂ | ii14. forma 5, s = 0, regional 10% | 94,25% | 1,25 | 3,10% | 0,40 | cumpre |
| θ̂ − D̂ | ii15. forma 5, s = 0, regional 30% | 94,95% | 1,95 | 2,45% | 1,05 | cumpre |
| θ̂ − D̂ | ii16. forma 5, s = 0, regional 50% | 94,30% | 1,30 | 2,80% | 0,70 | cumpre |
| θ̂ − B̂ | ii11. forma 1, s = 0, regional 10% | 95,10% | 2,10 | 2,40% | 1,10 | cumpre |
| θ̂ − B̂ | ii12. forma 1, s = 0, regional 30% | 94,45% | 1,45 | 2,90% | 0,60 | cumpre |
| θ̂ − B̂ | ii13. forma 1, s = 0, regional 50% | 94,55% | 1,55 | 2,40% | 1,10 | cumpre |
| θ̂ − B̂ | ii14. forma 5, s = 0, regional 10% | 94,25% | 1,25 | 3,00% | 0,50 | cumpre |
| θ̂ − B̂ | ii15. forma 5, s = 0, regional 30% | 93,75% | 0,75 | 3,05% | 0,45 | cumpre |
| θ̂ − B̂ | ii16. forma 5, s = 0, regional 50% | 94,35% | 1,35 | 2,70% | 0,80 | cumpre |

Margens em pontos percentuais.

**Leitura, sem aplicar a consequência.**
- **Os 22 resumos cumprem as duas condições.** Com os 10 de θ̂ − B̂ publicados no passo 4, todos os intervalos da regra de decisão simulados até aqui cumprem o critério.
- **θ̂ − D̂, os mais próximos do limite:**
  - ii1 (forma 1, sem transbordamento, sem componente regional): limite inferior acima do verdadeiro em 3,20% dos sorteios, 0,30 ponto abaixo de 3,5%. O erro de Monte Carlo dessa frequência é de 0,39 ponto, de modo que **a margem é menor que o erro da própria simulação**. É o mesmo cenário e o mesmo número de θ̂ − B̂ no passo 4. Com s = 0, D̂ e B̂ são pequenos perto do ruído de θ̂, e os dois intervalos acompanham o de θ̂;
  - ii14 (forma 5, s = 0, regional 10%): 3,10%, margem de 0,40 ponto, praticamente igual ao erro de Monte Carlo (0,39);
  - ii12 (forma 1, s = 0, regional 30%): 3,05%, margem de 0,45;
  - a menor cobertura é a de ii1, 94,05%, com 1,05 ponto de margem.
- **θ̂ − B̂ nos cenários novos:** o mais próximo é ii15 (forma 5, s = 0, regional 30%):
  - cobertura de 93,75%, 0,75 ponto de margem, com erro de Monte Carlo de 0,54;
  - limite inferior acima do verdadeiro em 3,05%, margem de 0,45.

  É a menor cobertura de θ̂ − B̂ em qualquer cenário simulado até aqui. O mais baixo do passo 4 foi 93,55%, em ii7, com s = −2%.
- **O que D2 mostra:**
  - sem o termo fixo do transbordamento, os seis cenários regionais continuam dentro do critério;
  - na forma 5, porém, as coberturas ficam abaixo das dos cenários com s = −2% (seção 5). Os seis cenários regionais do passo 4 tinham, em parte, margem emprestada da inflação do erro-padrão.
- **Multiplicador:** não se aplica, porque a consequência só vale para cenário que falhe.
  - θ̂ − D̂: o menor multiplicador vai de 1,836 (ii4) a 2,050 (ii7) e passa de 1,96 em 10 dos 16 cenários.
  - θ̂ − B̂ nos novos: vai de 1,911 (ii11) a 2,061 (ii12) e passa de 1,96 em 5 dos 6.
- **Os dois erros-padrão, cada um sozinho:**
  - **θ̂ − D̂ por município:** falharia em 2 cenários. Em ii14, 3,85% do lado inferior; em ii16, cobertura de 92,40% e 3,65% do lado inferior.
  - **θ̂ − D̂ por região:** falharia em 1. Em ii1, cobertura de 93,15% e 3,80% do lado inferior.
  - **θ̂ − B̂ por município, nos novos:** falharia em 4 (ii12, ii14, ii15 e ii16), com cobertura de até 90,35% e lado inferior de até 4,75%.
  - **θ̂ − B̂ por região:** cumpriria nos 6.
  - **O maior dos dois cumpre em todos.**
- **θ̂ − D̂ contra θ̂ − B̂ nos mesmos sorteios:**
  - coberturas próximas: maior em 7 dos 10 cenários do bloco A e em 3 dos 6 do bloco B; iguais em 2 e menor em 1;
  - as diferenças ficam dentro do erro de Monte Carlo, que é em boa parte compartilhado, porque θ̂ é o mesmo;
  - o desconto completo não piora a cobertura e dá intervalos mais estreitos.
- **O que a simulação não cobre:**
  - perfis de s(k) que variam com k. Neles D̂ se afasta de zero, e é nesses perfis que a condição (3) passa a pesar;
  - a cobertura condicional a D̂ > 0 (seção 7, item 2);
  - as hipóteses "mantém" e "continua" com ruído. Sem ruído, θ̂ − D̂ acerta nas três;
  - formas de ruído e níveis de componente regional fora dos simulados;
  - choques comuns a um estado inteiro;
  - viés de tendência.

## 7. O que se mostrou ambíguo, inviável ou incompleto

Cada item traz o problema e as opções, sem escolher. Nenhum impediu a execução.

**1. Regra (a2) da conferência cega e revisão "transbordamento como sensibilidade" com a terceira condição** (passo 3, seção 12; D1, D5). *Incompleto.*
- **Problema:**
  - D1 acrescenta a condição (3) à afirmação "não se paga";
  - a regra de precisão (a2) do passo 3 está escrita só para o desconto B̂: √(ep² + ep_B²) ≤ (f × L − θp − m) ÷ 2,80, com m = −B̂ se B̂ for negativo. D5 fixa o agrupamento de ep_B; nenhuma das duas diz se D̂ entra em (a2);
  - a revisão admitida "transbordamento como sensibilidade" fala da "condição com desconto", no singular. Não diz se a condição (3) também passa a sensibilidade;
  - com s constante, D̂ fica perto de zero e tende a ser negativo quando s é negativo. Um m_D = −D̂ seria quase sempre pequeno;
  - a correlação entre θ̂ e D̂ é positiva, de modo que √(ep² + ep_D²) superestima o erro-padrão conjunto.
- **Opções:**
  - a) (a2) fica como está, só com B̂; D̂ entra apenas na afirmação final;
  - b) (a2) passa a exigir também √(ep² + ep_D²) ≤ (f × L − θp − m_D) ÷ 2,80, com m_D = −D̂ se D̂ for negativo e ep_D o maior dos dois agrupamentos (como D5);
  - c) trocar as combinações √(ep² + ep_·²) pelos erros-padrão conjuntos de θ̂ − B̂ e θ̂ − D̂, pelas funções de influência (passo 4, seção 7, item 6, opção c);
  - para a revisão: (i) as condições (2) e (3) passam juntas a sensibilidade; (ii) só a (2).

**2. Condição (3) só quando D̂ > 0** (D1). *Incompleto.*
- **Problema:**
  - **Sinal de D̂:** com transbordamento constante, E[D̂] = s × Σ d = s × 0,025, quase zero. O sinal de D̂ nos dados reais vai depender do perfil de s(k), porque dₖ é negativo de k = 0 a 2 e positivo de k = 3 em diante, e do ruído. Na simulação, D̂ foi positivo em 12% a 32% dos sorteios com s = −2% e em cerca de 50% com s = 0.
  - **Cobertura condicional:** a cobertura foi medida em todos os sorteios, como registrado. A cobertura condicional a D̂ > 0 não foi calculada. O mesmo vale para B̂ (passo 4, seção 7, item 7).
  - **Quando D̂ ≤ 0:** a condição (3) não se aplica, mesmo que o limite inferior de θ̂ − D̂ fique abaixo do de θ̂, o que pode ocorrer porque o erro-padrão de θ̂ − D̂ pode ser maior que o de θ̂. Não contei em quantos sorteios isso ocorre.
- **Opções:**
  - a) manter a cobertura em todos os sorteios, como registrado;
  - b) relatar também a cobertura condicional a D̂ > 0, e a contagem do último ponto, a partir dos sorteios já gravados. Custa segundos. Pode mudar a leitura dos cenários com s = −2%, em que a condição vale em 242 a 636 sorteios e o erro de Monte Carlo da cobertura sobe para cerca de 0,9 a 1,4 ponto. É uma verificação fora da lista; não a abri;
  - c) aplicar a condição (3) sempre, qualquer que seja o sinal de D̂. É mudança de desenho; decisão sua.

**3. Erro-padrão inflado pelo termo fixo do transbordamento** (passo 4, seção 7, item 2). *Parcialmente resolvido por D2.*
- **O que D2 resolveu:**
  - os seis cenários regionais agora existem com s = 0, e cumprem o critério;
  - na forma 5, as coberturas com s = 0 ficam de 0,30 a 1,05 ponto abaixo das com s = −2%, como a inflação do erro-padrão previa (seção 5).
- **O que fica:**
  - a frase do formulário "a cobertura não depende do tamanho do transbordamento simulado" continua imprecisa, e vale também para θ̂ − D̂ (razão de 0,997 para 1,097 na forma 5);
  - nos dados reais, a dispersão dos efeitos verdadeiros entre municípios também entra na função de influência.
- **Opções**, as do passo 4 que restam:
  - a) corrigir a frase do formulário;
  - c) descontar do erro-padrão a parte do termo fixo, nos sorteios gravados. É aproximado e custa segundos; fora da lista, não aberto.

## 8. Arquivos

| Arquivo | Conteúdo |
|---|---|
| `logs/passo4b_prerun.txt` | Registro prévio (commit `5723a20`) |
| `R/23_discount_complete.R` | Coeficientes aₖ, cₖ, dₖ; D̂, θ̂ − D̂ e erros-padrão pela função de influência conjunta |
| `R/24_coverage_simulation_passo4b.R` | Conferência sem ruído, cronometragem, blocos A e B, reprodução do bloco A, resumo |
| `data/passo4b_discount_coefficients.csv` | k, b_comparison, b_cohort, a, c, d e a soma |
| `data/passo4b_noise_free_checks.csv` | Item 4: as três hipóteses, diferenças e linhas informativas |
| `data/passo4b_truth_check.csv` | θ̂ − D̂ sem ruído com s = −0,02 contra a fórmula e o valor registrado |
| `data/passo4b_sim_A_draws.csv`, `data/passo4b_sim_B_draws.csv` | Os sorteios: θ̂, B̂, D̂, θ̂ − B̂, θ̂ − D̂, erros-padrão, covariâncias e correlações |
| `data/passo4b_block_A_reproduction.csv` | Comparação do bloco A com `data/passo4_sim_ii_draws.csv` |
| `data/passo4b_coverage_summary.csv` | Resumo por quantidade, cenário e erro-padrão |
| `data/passo4b_simulation_meta.csv` | Sementes, processos, horários, versões |
| `logs/passo4b_coefficients_console.txt`, `logs/passo4b_checks_console.txt`, `logs/passo4b_timing_console.txt`, `logs/passo4b_simulation_console.txt` | Saída do console |
