CONTEXTO

Projeto em C:\research\melhor-em-casa, público em https://github.com/SidneyBissoli/melhor-em-casa, commit a481b535c02784e8218fa9ba2c490cc9313944cc. O passo 4 (docs/passo4_transbordamento_simulacoes.md, commits c5db605 e 5850ce9) foi aceito. Esta sessão é o passo 4b. Nenhum dado de desfecho.

Decisões minhas, tomadas depois do passo 4 e antes do registro. Entram no formulário como diferença em relação ao passo 3; o passo 3 não é editado.

D1. Desconto completo. Sem equipe própria, o tratado também receberia transbordamento a partir de h. Coeficientes novos, só com dados de exposição, com a agregação do estimador (peso de população dentro de cada ano de evento, média dos anos 1 a 3):
  a_k = parcela dos tratados (coortes 2011–2016) com t − h = k;
  c_k = a_k + b_cohort_k (b_cohort é negativo);
  d_k = b_comparison_k + c_k.
  D̂ = Σ d_k × ŝ(k), k de 0 a 8.
  A afirmação "não se paga" passa a exigir três condições, com intervalo de 95% e o maior dos dois erros-padrão: limite inferior de θ̂ acima de −f × L; o de θ̂ − B̂, quando B̂ > 0; o de θ̂ − D̂, quando D̂ > 0. As duas primeiras são as do passo 3.
D2. Seis cenários novos: s = 0 com componente regional de 10%, 30% e 50%, sobre as formas 1 e 5.
D3. Função de influência de ŝ(k) com o termo dos pesos e agregação do teste de tendência pela população dos expostos: como implementado em R/21.
D4. "Probabilidade 1" na regra do escore: algum controle com escore de 0,995 ou mais.
D5. Em (a2), o erro-padrão do desconto é o maior dos dois agrupamentos.

Critério, o mesmo: no intervalo com o maior dos dois erros-padrão, em todo cenário, cobertura bilateral de pelo menos 93% e limite inferior acima do valor verdadeiro em no máximo 3,5% dos sorteios. A consequência de uma falha não se aplica nesta sessão.

TAREFA

0. Commit à parte, com push: este prompt em prompts/06_code_passo4b_desconto_completo.md e a linha dele em prompts/README.md. Confira com git status que são só esses dois. Se houver outro arquivo alterado, pare e me mostre.

1. Registro prévio, antes de qualquer código: logs/passo4b_prerun.txt, com D1 a D5, o critério, os 16 cenários, as sementes, os valores verdadeiros, o número de sorteios, data e hora, e o SHA-256 de: passo 3, formulário, data/design_spillover_discount_coefficients.csv, data/design_universe_exposure.csv, R/17, R/21, R/22 e data/passo4_sim_ii_draws.csv. Commit e push. Só depois comece.
   Cenários e sementes:
   * Bloco A: ii1 a ii10, com a mesma grade, a mesma ordem e a mesma semente do passo 4 (2026121202). Os sorteios têm de reproduzir os publicados.
   * Bloco B: ii11 a ii13 (forma 1, s = 0, regional 10%, 30%, 50%, independente entre anos) e ii14 a ii16 (forma 5, s = 0, regional 10%, 30%, 50%, autocorrelação 0,5). Semente 2026121204.
   * Conferências sem ruído: semente 2026121205.
   * 2.000 sorteios por cenário.
   Valores verdadeiros: θ̂ − B̂, os do passo 4 (−0,060 com s = 0). θ̂ − D̂: −0,060 com s = 0; com s = −0,02, −0,060 − s × Σ a_k = −0,0471542958.

2. Coeficientes, em R/23_discount_complete.R, gravados em data/passo4b_discount_coefficients.csv (k, b_comparison, b_cohort, a, c, d). Não altere data/design_spillover_discount_coefficients.csv. Valores de referência, calculados à parte: Σ a = 0,642285; Σ c = 0,287363; Σ d = 0,025197; d de k = 0 a 4: −0,0533; −0,0643; −0,0127; +0,0566; +0,0452; soma de d em k = 5 a 8: +0,0537. Diferença na quarta casa: pare e me mostre.

3. Estimador, no mesmo arquivo, sem alterar R/17, R/21 nem R/22: D̂, θ̂ − D̂ e os erros-padrão por município, por região e o maior dos dois, pela função de influência conjunta, como em sp_discounted().

4. Conferência sem ruído, antes de simular. Com τ(e) e s(k) = −0,01 × (k + 1), nas três hipóteses de R/22 (replace, keep_base, continue): θ̂ − D̂ é igual ao efeito incremental em resultados potenciais, calculado direto do processo gerador como a média, com a agregação do estimador, de Y(1) − Y(0), em que Y(0) é o município sem equipe própria e com s(t − h) quando h ≤ t. Escreva a tabela do processo gerador e a diferença numérica. Se não fechar no arredondamento da máquina em alguma das três, pare e me mostre.

5. Simulações, em R/24_coverage_simulation_passo4b.R, com processamento paralelo (16 processos ou mais). Cronometre poucos sorteios com outra semente, sem imprimir estimativas; se o total passar de 4 horas, espere o meu sim.
   * Bloco A: antes de qualquer resumo, compare est, se_mun e se_reg de θ̂ − B̂ com data/passo4_sim_ii_draws.csv, sorteio a sorteio. Maior diferença acima de 10⁻¹⁰: pare e me mostre. Para θ̂ − B̂ nesses dez cenários vale o resultado já publicado; não o resuma de novo.
   * Informe, como no passo 4 (sorteios, viés médio, razão entre erro-padrão médio e desvio-padrão das estimativas, cobertura, os dois lados, menor multiplicador, para cada erro-padrão): θ̂ − D̂ nos 16 cenários; θ̂ − B̂ nos 6 novos.
   * Informe também em quantos sorteios D̂ foi positivo e a correlação média entre θ̂ e D̂.

ENTREGA

* docs/passo4b_desconto_completo.md: o que foi implementado; a conferência do item 4; as tabelas do item 5; a leitura do critério cenário a cenário, sem aplicar a consequência; o que se mostrou ambíguo, inviável ou incompleto, com opções e sem escolher.
* Scripts em R/, tabelas em data/ (prefixo passo4b_), logs em logs/.
* Commit e push do resultado, separado do commit do item 1. Me informe os dois hashes.
* Ao terminar, pare.

LIMITES

* Nenhum arquivo do SIH é baixado ou lido. Nenhum dado de desfecho, nem agregado.
* Nenhuma mudança de desenho além de D1 a D5. Se algo não puder ser executado como está, pare, descreva o problema e as opções.
* Critério, cenários, sementes e número de sorteios não mudam depois do push do item 1. Se um cenário falhar, relate; não rode de novo nem acrescente cenários.
* Não edite docs/passo0 a passo4, os prompts já enviados, os arquivos de prereg/, R/17, R/21, R/22 nem os arquivos data/passo4_*.
* Sem reescrever histórico.
* Convenções de código: tidyverse, operador |>, str_c() em vez de paste0(), comentários em inglês.
* Antes de abrir uma verificação que não está na lista, diga o que ela pode mudar e quanto custa.
