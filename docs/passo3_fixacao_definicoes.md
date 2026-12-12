# Melhor em Casa — Passo 3: fixação das definições (versão final, 12/12/2026)

**Situação: versão final, aprovada por você em 12/12/2026 com emendas. As definições abaixo estão fixadas.** É a versão 3 com as emendas; a seção 1 diz onde cada uma entrou.

- **Dados de desfecho:** nenhum dado de internação, gasto ou mortalidade foi aberto.
- **Baixado nesta rodada, com a sua autorização:** `TAB_SIH.zip` (6 MB), as tabelas de conversão do Sistema de Informações Hospitalares (SIH), em `data-raw/sih/doc/tab_sih/`.
- **Lido nesta rodada, para a decisão 3:** texto oficial da Portaria 2.395/2011 e da Portaria de Consolidação 6/2017, no Saúde Legis, guardados em `data-raw/validation/normas/`.
- **Instalado, para a decisão 8:** pacote `did` 2.5.1 do R, com `DRDID` 1.4.1.
- **Números novos:** `R/19_design_inputs_v3.R`, só com dados de exposição (adoção, população do Censo 2010, regiões de saúde).

## 1. Onde está cada decisão sua

| Sua decisão | Seção |
|---|---|
| 1. Comparação principal com todos os ainda não tratados; transbordamento medido e descontado do limite | 4 e 5 |
| 2. Afirmação principal unilateral | 8 |
| 3. Limite das diárias pelo custo de oportunidade do leito de retaguarda | 7 |
| 4. Custeio com fator 1,0 no principal | 5 e 7 |
| 5. Efeitos plausíveis de 1,1% e 2,1% | 12 |
| 6. Produção ambulatorial não aberta | 5 |
| 7. Ponderação justificada pela pergunta; efetivo de controles e precisão por porte | 4, 6 e 12 |
| 8. Reprodução do pacote `did` | 10 |

**Pontos que acrescentei na versão 3, com a sua resposta:**

| Ponto | Sua resposta | Seção |
|---|---|---|
| 1. Incerteza do desconto de transbordamento dentro do intervalo | Aceito, com as duas condições | 4.4 e 8 |
| 2. Tratados já expostos dentro do desconto | Recusado: ficam fora do desconto principal e viram sensibilidade, relatada em separado | 4.4 e 5 |
| 3. Transbordamento dentro da conferência cega | Aceito, com a definição de exposição, as faixas de k, o estimador e o teste de tendência anterior congelados | 4.3 e 12 |
| 4. Diária em valor nominal do ano | Aceito | 7.2 |

**Suas emendas:**

| Emenda | Seção |
|---|---|
| a) Regra (a) da conferência cega informada das duas formas; nova revisão admitida: "transbordamento como sensibilidade" | 12 |
| b) Diária de retaguarda de R$ 300 no principal, como teto; R$ 200 como sensibilidade | 7.2 |
| c) Simulação de cobertura do intervalo, com o critério de 93% fixado antes de rodar | 10 e 14 |

**O que eu completei para poder congelar, e que você ainda não tinha visto:**
- o critério e a consequência do teste de tendência anterior à exposição, que vira a condição (c) da conferência cega (seções 4.3 e 12);
- a agregação de ŝ(k) e a construção da faixa "5 ou mais" (seção 4.3);
- a leitura de que a forma (a2) continua decidindo e a (a1) é informada (seção 12);
- os cenários da simulação e a leitura de que o critério de 93% vale para o erro-padrão por município, em qualquer cenário (seção 10).

## 2. Estimando principal e afirmação

> Efeito de ter equipe de atenção domiciliar (código 22 ou 46) **ativa e cadastrada** no Cadastro Nacional de Estabelecimentos de Saúde (CNES) sobre o desfecho dos residentes, **nos anos 1 a 3 depois do ano de adoção**, nas coortes que adotaram de 2011 a 2016.

| Elemento | Definição |
|---|---|
| Desfechos primários | Dias de permanência e valor total das autorizações de internação, por habitante |
| Escala | Logaritmo |
| Ponderação | População do Censo 2010 |
| Tempo de evento | Média dos anos 1, 2 e 3; o ano 0 fica fora |
| Coortes | 2011 a 2016: 337 municípios (17, 57, 89, 123, 38 e 13) |
| Universo | 1.599 municípios de 20 mil a 679 mil habitantes no Censo 2010 |
| Comparação | **Todos os municípios do universo que não adotam até o ano seguinte (t+1)** |
| Limite | Valor que o estimando teria se cada equipe se pagasse exatamente, com os descontos de atenuação (seções 5 e 7) |
| Afirmação | **Unilateral: "o programa não se paga" se o limite inferior do intervalo de 95% ficar acima do limite negativo** (seção 8) |
| Janela | 2008 a 2019 |

## 3. Universo e suporte comum

Sem mudança em relação à versão 2.

| Passo | Municípios | Tratados de 2011 a 2019 | Tratados depois de 2019 | Nunca tratados |
|---|---|---|---|---|
| 20 mil habitantes ou mais no Censo 2010 | 1.651 | 474 | 506 | 671 |
| Sem os 19 que têm equipe 47 ou 77 e nunca tiveram 22 ou 46 | 1.632 | 474 | 506 | 652 |
| Sem os 9 que tiveram 47 ou 77 antes da própria adoção de 22 ou 46 | 1.623 | 471 | 500 | 652 |
| Sem os 24 acima do limite de suporte comum | **1.599** | **448** | **499** | **652** |

- **Os 9:** enquanto não adotam 22 ou 46, seriam municípios de comparação com equipe domiciliar de outro tipo. Um município que teve 47 só depois de perder a equipe 22 ou 46 continua no universo, como tratado.
- **Dos 448 tratados até 2019:** 337 são das coortes do estimando e 111 das coortes de 2017 a 2019, que só servem de comparação.

**Regra de suporte comum.**
- **Regra:** logit da adoção até 2016 contra a não adoção até 2020, com o logaritmo da população do Censo 2010 como única variável. Sai do universo todo município com probabilidade ajustada de 0,9 ou mais (corte de Crump e coautores, 2009).
- **Resultado:** o corte cai em 679 mil habitantes (658 mil com termo quadrático). Saem 24 municípios: 23 tratados até 2019 (5, 9, 5, 3 e 1, nas coortes de 2011 a 2015) e 1 tratado em 2020.
- **Só o lado de cima:** probabilidade baixa não infla pesos quando o alvo é o efeito nos tratados.
- **Sem segunda regra:** os escores com todas as covariáveis serão relatados, mas não geram nova exclusão.

| Faixa (Censo 2010), antes do corte | Adotaram até 2016 | Não adotaram até 2020 | Parcela que adotou até 2016 |
|---|---|---|---|
| 20 a 40 mil | 91 | 675 | 11,9% |
| 40 a 100 mil | 118 | 279 | 29,7% |
| 100 a 150 mil | 39 | 39 | 50,0% |
| 150 a 200 mil | 26 | 12 | 68,4% |
| 200 a 300 mil | 29 | 13 | 69,0% |
| 300 a 500 mil | 23 | 10 | 69,7% |
| 500 mil a 1 milhão | 20 | 1 | 95,2% |
| 1 milhão ou mais | 14 | 0 | 100% |

## 4. Comparação e transbordamento

### 4.1 Comparação principal

Para a coorte g no ano t, a comparação são **todos os municípios do universo que não adotam até t+1**. A restrição a regiões de saúde sem município tratado passa a sensibilidade.

| Ano | Municípios de comparação | Em região de saúde com município tratado | Parcela | Parcela ponderada pela população |
|---|---|---|---|---|
| 2012 | 1.436 | 296 | 20,6% | 22,9% |
| 2014 | 1.275 | 528 | 41,4% | 42,8% |
| 2016 | 1.219 | 550 | 45,1% | 46,5% |
| 2019 | 1.029 | 534 | 51,9% | 51,9% |

### 4.2 Efetivo de controles, já medido

O estimador dá a cada município de comparação o peso ω = peso da análise × p ÷ (1 − p), em que p é o escore de propensão. O número efetivo é (Σω)² ÷ Σω². Calculei-o nas 18 células do estimando (6 coortes × 3 anos), com o logaritmo da população como única variável do escore. Com mais covariáveis, o efetivo tende a cair.

| Recorte | Peso | Comparação | Tratados (efetivo) | Controles por célula: mínimo / mediana | Efetivo de controles: mínimo / mediana | Parcela dos 5 maiores pesos |
|---|---|---|---|---|---|---|
| Todos | População | **Todos os ainda não tratados** | 337 (156) | 1.029 / 1.240 | **26 / 100** | 15,7% |
| Todos | População | Só regiões limpas | 337 (156) | 495 / 683 | 13 / 50 | 24,5% |
| Todos | Sem peso | Todos os ainda não tratados | 337 (337) | 1.029 / 1.240 | 47 / 465 | 4,8% |
| 20 a 40 mil | População | Todos os ainda não tratados | 91 (87) | 675 / 763 | 202 / 592 | 1,6% |
| 40 a 100 mil | População | Todos os ainda não tratados | 118 (110) | 279 / 337 | 204 / 303 | 3,0% |
| 100 mil ou mais | População | Todos os ainda não tratados | 128 (95) | 98 / 125 | 34 / 50 | 22,2% |

- **A sua decisão 1 dobra o efetivo de controles:** a mediana passa de 50 para 100 e o mínimo de 13 para 26.
- **O gargalo continua nos municípios de 100 mil ou mais:** eles somam 76,2% da população tratada, e ali há cerca de 50 controles efetivos para 128 tratados.
- **Nas faixas**, ficam fora as coortes com menos de 5 municípios: 2011 e 2012 em 20 a 40 mil; 2011 em 40 a 100 mil; 2016 em 100 mil ou mais.
- Arquivo: `data/design_effective_controls.csv`.

### 4.3 Transbordamento: definições congeladas

Nada nesta seção muda depois de ver o resultado.

**Efeito estimado.** s(k), o efeito de estar sem equipe própria numa região de saúde que tem outro município tratado há k anos.

**Exposição.**
- **Região de saúde:** a da divisão de 12/2026 (`BR_regsaudmun.cnv`, 439 regiões), a mesma em todos os anos.
- **Ano de exposição (h):** ano do primeiro mês em que outro município da mesma região tem equipe 22 ou 46 ativa. Conta qualquer município da região, inclusive os de fora do universo.
- **Exposto no ano t:** município do universo sem equipe própria até t+1 e com h ≤ t. O tempo de exposição é k = t − h.
- **Controle limpo no ano t:** município do universo sem equipe própria até t+1, em região sem nenhum outro município tratado até t+1.

**Faixas de k.** 0, 1, 2, 3, 4 e 5 ou mais.
- O efeito é estimado para cada k de 0 a 8, o máximo que a janela permite.
- A faixa "5 ou mais" é a média de ŝ(5) a ŝ(8) com os pesos do próprio desconto. Assim o desconto pelas faixas é igual ao desconto ano a ano.

**Estimador.**
- **O mesmo do estimando principal:** duplamente robusto, par a par, com as mesmas covariáveis, o peso de população de 2010 e o logaritmo do desfecho.
- **Coortes de exposição:** h de 2011 a 2018. Cada célula é uma coorte h num ano t, de h a 2019, com ano-base h−1.
- **Grupo exposto da célula:** os municípios da coorte h sem equipe própria até t+1. Quem adota equipe própria sai da coorte a partir do ano anterior à adoção.
- **Comparação da célula:** os controles limpos no ano t.
- **Agregação:** ŝ(k) é a média das células com t − h = k, com peso proporcional à população de 2010 dos expostos de cada célula.
- **Erro-padrão:** pela função de influência, agrupado por município e por região de saúde; vale o maior dos dois. A covariância com a estimativa principal sai das mesmas funções de influência.

**Teste de tendência anterior à exposição**, por desfecho primário.
- **Estatística:** média dos efeitos nos anos −4, −3 e −2 da exposição contra o ano −1 (espelho da exposição).
- **Coortes:** exposição de 2012 a 2016, as que têm os três anos anteriores e o ano 3 de exposição dentro da janela.
- **Grupos:** os da célula k = 3 de cada coorte, isto é, expostos sem equipe própria até h+4 e controles limpos até h+4. São 465 expostos (155, 141, 121, 42 e 6) e de 689 a 425 controles limpos.
- **Critério:** passa se o intervalo de 95% da estatística ficar dentro de ± f × L do desfecho, com o maior dos dois erros-padrão. É o mesmo critério do espelho do estimando (seção 12).
- **Alcance do critério:** uma tendência no limite desloca o desconto em até 0,29 × f × L, porque a soma dos valores absolutos dos coeficientes do desconto é 0,29.
- **Consequência:** é a condição (c) da regra de decisão da conferência cega (seção 12). O resultado é relatado em qualquer caso.

**Amostra** (`data/design_spillover_cells.csv`):
- coortes de exposição de 2011 a 2018, com 735 municípios (133, 182, 154, 138, 46, 7, 61 e 14);
- expostos por tempo de exposição: 735, 684, 612, 550 e 524 de k = 0 a 4; 451, 331, 195 e 64 de k = 5 a 8;
- controles limpos: de 1.198 em 2011 a 425 em 2019;
- controles limpos com 100 mil habitantes ou mais: de 137 em 2011 a 28 em 2019.

**Limites da medida:**
- o agrupamento com município de outra região de saúde não é captado;
- a divisão regional é a de 12/2026, não a de cada ano;
- equipes de código 47 ou 77 em município vizinho não contam como exposição;
- o desconto aplica aos controles do estimando principal o efeito médio estimado nos expostos, como se fosse igual para todos.

### 4.4 Como o transbordamento entra no limite

O estimador é linear no desfecho. Se o transbordamento é s(k), a estimativa principal se desloca em B = Σ bₖ × s(k). Os coeficientes bₖ saem só dos dados de exposição (`data/design_spillover_discount_coefficients.csv`):

| Anos de exposição (k) | Pelos controles (desconto principal) | Pelos tratados já expostos no ano-base (sensibilidade) | Soma das duas parcelas |
|---|---|---|---|
| 0 | +0,012 | −0,131 | −0,119 |
| 1 | −0,028 | −0,134 | −0,162 |
| 2 | −0,057 | −0,074 | −0,130 |
| 3 | −0,073 | −0,009 | −0,082 |
| 4 | −0,059 | −0,008 | −0,067 |
| 5 ou mais | −0,057 | 0 | −0,057 |
| **Soma** | **−0,262** | **−0,355** | **−0,617** |

- **Desconto principal: só a parcela dos controles.** B̂ = Σ bₖ × ŝ(k), com os bₖ da primeira coluna.
- **Leitura:** um transbordamento de −1% em todos os anos de exposição aproxima a estimativa de zero em 0,26 ponto percentual.
- **Aplicação:** o limite passa de f × L para f × L − B̂ quando B̂ é positivo (f é o fator das demais fontes, seção 5). Se B̂ for zero ou negativo, não há desconto nem acréscimo.

**Incerteza do desconto dentro do intervalo.**
- B̂ é estimado com erro. Comparar a estimativa principal θ̂ com um limite descontado por um número incerto, usando só o erro-padrão de θ̂, subestima a incerteza.
- **A afirmação exige duas condições, ambas com intervalo de 95%:**
  - sem desconto: o limite inferior de θ̂ fica acima de −f × L;
  - com desconto: o limite inferior de θ̂ − B̂ fica acima de −f × L, com o erro-padrão conjunto de θ̂ e B̂. Só se aplica quando B̂ é positivo; nos demais casos vale a primeira.
- A segunda condição é o seu desconto (θ̂ − B̂ > −f × L equivale a θ̂ > −(f × L − B̂)), com a incerteza de B̂ dentro do intervalo. Exigir as duas mantém o nível do teste.
- **Relatada como secundária, sem valer para a afirmação:** a versão que desconta a estimativa pontual de B̂ e usa só o erro-padrão de θ̂.

**Tratados já expostos: fora do desconto principal.**
- **Motivo:** o efeito incremental da equipe própria é o que deve pagar o custo dela; somar o transbordamento da equipe vizinha seria contagem dupla.
- **Quem são:** 141 dos 337 tratados, com 35,5% da população tratada, já estavam em região com equipe no ano-base.
- **Sensibilidade, relatada em separado:** o desconto com as duas parcelas (soma de −0,617). Vale sob a hipótese de que a equipe própria substitui o transbordamento que o município já recebia.

**O que o desconto não resolve.** Se ŝ(k) for negativo e distinguível de zero, o programa economiza também nos municípios vizinhos sem equipe. Nesse caso, "não se paga" vale para o município com equipe, não para o programa inteiro. A conta agregada, com a economia nos vizinhos, entra como análise secundária declarada.

## 5. Atenuação

Cada fonte de viés para zero sai do estimando ou é medida e descontada do limite. As medidas referem-se aos 337 municípios do estimando.

| Fonte | Tratamento | Medida com os dados de exposição |
|---|---|---|
| Ano 0 parcial | **Sai.** O estimando é a média dos anos 1 a 3 | No ano de adoção há equipe em 50,6% dos meses; só 6,2% dos municípios têm o ano inteiro |
| Saídas com tratamento absorvente | **Medida e reescalada.** O limite usa o custeio só dos meses com equipe ativa | Nos anos 1 a 3 há equipe em 96,2% dos meses (97,6% com peso de população); 66 municípios têm lacuna |
| Controles atendidos por agrupamento e transbordamento | **Medida e descontada** (seção 4) | De 20,6% a 51,9% dos controles estão em região com município tratado |
| Tratados já expostos a equipe vizinha | **Fora do desconto principal:** o efeito incremental da equipe própria é o que deve pagar o custo dela. **Sensibilidade**, relatada em separado (seção 4.4) | 141 de 337; 35,5% da população tratada |
| Código 47 e código 77 | **Sai.** 28 municípios excluídos | — |
| Erro na data: equipe ativa antes do cadastro | **Medida e reescalada.** Limite multiplicado por 0,964. Sensibilidade com base no ano −2 | A data declarada cai antes do ano de adoção em 23 municípios e cobre 3,6% dos meses do ano −1 |
| Erro na data nos controles | **Sai.** Só entra na comparação do ano t quem não adota até t+1 | — |
| Faturamento tardio | **Medida e reescalada**, se passar de 1% | Só se mede nos dados do SIH; entra na conferência cega |
| Cadastro acima da habilitação | **Sensibilidade**, com custeio × 0,90. No principal, fator 1,0 (sua decisão 4) | O CNES excede a habilitação em até 6,5% em 2015 e em cerca de 10% em 2017–2019 (indício fraco) |
| Equipe cadastrada que não atende | **Não medida.** A produção ambulatorial não será aberta agora (sua decisão 6) | Faz parte da definição do estimando (seção 9) |
| Atenção domiciliar anterior a 2011 | **Não medida** | Exige os arquivos de serviços do CNES anteriores a 2011; não conferi leiaute nem código |

**Limite usado:** f × L − B̂, com f = 0,964 hoje e B̂ só quando positivo e só com a parcela dos controles. Os fatores medidos na conferência cega entram em f do mesmo modo.

## 6. Desfechos, escala, ponderação e denominador

**Desfechos e longa permanência.**
- **Nota técnica do TabNet:**
  - a internação de longa permanência gera "várias AIH para uma mesma internação em meses consecutivos";
  - "Internações" não conta as autorizações de prorrogação;
  - "Dias de permanência" e "Valor total" referem-se às "AIH aprovadas", que a nota define como as de novas internações e as de prorrogação.
- **Tabelas de conversão, conferidas agora no `TAB_SIH.zip`:**
  - `IDENT.CNV`: 1 é "Normal", 5 é "Longa permanência"; os demais valores caem em "Outras/ignorado";
  - `RD2008.DEF`: a medida "Permanência" soma DIAS_PERM, "Diárias" soma QT_DIARIAS e "Valor Total" soma VAL_TOT; "Tipo de AIH" é o campo IDENT; "Seqüencial" é o campo SEQ_AIH5.
- **Definição:**
  - dias de permanência e valor total somam **todas** as autorizações, inclusive as de prorrogação (IDENT = 5);
  - só a contagem de internações exclui as de prorrogação.
- **Ainda a conferir, nos dados anteriores ao tratamento:**
  - o que DIAS_PERM e as datas registram numa autorização de prorrogação;
  - a diferença entre DIAS_PERM e QT_DIARIAS.
- **Ano da observação:** ano de processamento (ANO_CMPT), que permite conferir os totais com o TabNet.

| Papel | Desfecho |
|---|---|
| Primário | Dias de permanência por habitante |
| Primário | Valor total por habitante |
| Secundário | Internações por 1.000 habitantes |
| Secundário | Permanência média (dias ÷ internações) |
| Secundário | Valor médio por internação (valor ÷ internações) |
| Secundário | Os dois primários entre pessoas de 60 anos ou mais |

**Escala: logaritmo.**
- **Por que não o nível:** os tratados partem de níveis mais altos, e os choques comuns são proporcionais. Tendências paralelas em reais por habitante não se sustentam com níveis de partida diferentes.
- **Por que não a contagem como principal:** o modelo de Poisson estima a razão de médias, mas não é o estimador duplamente robusto da seção 10. Fica como robustez.
- **Como o efeito mínimo relativo entra:** uma redução relativa c vira −ln(1 − c). O limite é calculado nessa escala, município a município, e relatado também como percentual.

**Ponderação: população do Censo 2010.**
- **A pergunta é sobre o programa no agregado:** o custeio federal das equipes retorna em menor uso de hospital? Custeio total e uso total são somas sobre habitantes. O efeito que responde a essa pergunta é o médio por habitante coberto, isto é, o ponderado pela população.
- **A média simples responde a outra pergunta:** a equipe se paga no município típico que adota? Fica como secundária, com limite próprio calculado pela mesma regra.
- **Custo da escolha:** o efetivo de tratados cai de 337 para 156 e o de controles, na mediana, de 465 para 100 (seção 4.2).
- **Custeio por habitante, para referência** (R$ correntes por habitante-ano, anos 1 a 3, valores cheios das normas):

| Faixa | Municípios | Custeio federal por habitante-ano |
|---|---|---|
| 20 a 40 mil, média simples | 91 | 17,10 |
| 40 a 100 mil, média simples | 118 | 10,80 |
| 100 mil ou mais, média simples | 128 | 4,61 |
| Todos, média simples | 337 | 10,20 |
| Todos, com peso de população | 337 | 6,05 |

**Denominador populacional.**
- **Problema:** as estimativas anuais do IBGE quebram em 2013 (193,9 para 201,0 milhões) e de novo no Censo 2022.
- **Definição:** interpolação geométrica entre Censos, sem as estimativas anuais.
  - De 2010 a 2019: entre o Censo 2010 (tabela 1378 do Sistema IBGE de Recuperação Automática, SIDRA) e o Censo 2022 (tabela 9514).
  - Em 2008 e 2009: entre o Censo 2000 e o de 2010 (tabela 200, da amostra).
  - 60 anos ou mais: o mesmo cálculo por grupo de idade.
  - Confirmei as três tabelas nos metadados do SIDRA: têm nível municipal e a variável de população residente.
- **Sensibilidades:** população fixa do Censo 2010; estimativas do Ministério da Saúde, se cobrirem a janela (não conferi).
- **Municípios desmembrados depois de 2010:** somados ao município de origem. A lista ainda precisa ser confirmada no IBGE.

## 7. Limites: gasto e dias de permanência

Os dois limites são o valor que o estimando teria se cada equipe se pagasse exatamente, com os municípios, anos e pesos do estimando. O custeio usa as equipes ativas (22, 46 e 23) e os valores das normas, **com fator 1,0**.

### 7.1 Gasto

Para o município i da coorte g, no ano de evento e (1, 2 ou 3):

- **Custeio:** soma, nos meses do ano, das equipes ativas vezes o valor mensal da norma em vigor, em reais de 2010.
- **Gasto de referência:** valor total por habitante do próprio município na média de 2008 a 2010, em reais de 2010, vezes a população do ano.
- **Razão:** c = custeio ÷ gasto de referência.
- **Limite:** L = média ponderada de −ln(1 − c) nos três anos.

Características da regra:
- **Só dados anteriores ao tratamento.** O gasto de 2008 a 2010 é anterior a toda adoção.
- **Hipótese embutida:** sem o programa, o gasto real por habitante ficaria no nível de 2008–2010. Depois da abertura, recalculo o limite com o crescimento observado nos controles e mostro a diferença, sem trocar o limite.
- **Fica de fora:** a contrapartida municipal e estadual, o que torna o limite menor.
- **O número** depende do gasto de 2008–2010 e é o primeiro cálculo da conferência cega.

### 7.2 Dias de permanência: custo de oportunidade do leito de retaguarda

**Norma e valor, conferidos no texto oficial:**
- **Portaria GM/MS 2.395, de 11/10/2011, art. 12:** as instituições que disponibilizarem leitos de retaguarda em enfermarias clínicas recebem "custeio diferenciado, no valor de R$ 300,00 (trezentos reais) por diária do leito novo ou qualificado".
- **Anexo da mesma portaria (memória de cálculo):** os R$ 300 são R$ 200 de incentivo mais R$ 100, "o valor médio da diária de leitos clínicos de adultos no país em 2010", faturados pelo SIH.
- **Vigência:** o texto está no art. 862 da Portaria de Consolidação 6/2017, com origem no art. 12 da Portaria 2.395. A versão compilada do Saúde Legis anota alterações em outros artigos até 11/2023 e nenhuma nesse. Pelo texto compilado, o valor nominal é o mesmo de 2011 a 2019.
- **Comparação com o que eu tinha de memória:** o valor e a norma conferem. A leitura acrescentou que os R$ 300 incluem o faturamento da internação; não são pagos além dele.

**Regra:**
- **Valor do dia evitado: R$ 300, como teto.** É tudo o que o Ministério paga por uma diária de leito clínico de retaguarda, com o faturamento da internação incluído. Quanto maior o valor do dia, menor o limite e mais difícil afirmar que o programa não se paga.
- **Razão:** c_D = custeio ÷ (R$ 300 × dias de referência), em que os dias de referência são os dias de permanência por habitante do município na média de 2008 a 2010, vezes a população do ano.
- **Limite:** L_D = média ponderada de −ln(1 − c_D) nos três anos.
- **Leitura:** o programa se paga em leitos se os dias evitados, avaliados pelo que o Ministério paga por uma diária de retaguarda, cobrem o custeio.

**Sensibilidade com R$ 200 (o incentivo, sem o faturamento).**
- **Justificativa:** pela memória de cálculo da portaria, R$ 200 é o incentivo que o Ministério paga além do faturamento. Os outros R$ 100 são o valor médio da diária faturada pelo SIH, que já entra no desfecho de gasto. Com R$ 200, o dia evitado vale só o que não aparece no gasto.
- **Efeito:** o limite fica maior e a afirmação "não se paga" fica mais fácil. Por isso é sensibilidade, e não o principal.

**Valor nominal do ano.**
- **Definição:** custeio e diária nos valores nominais em vigor em cada ano. A diária ficou em R$ 300 em todo o período; o custeio da equipe principal subiu de R$ 34.560 para R$ 50.000 em 06/2013.
- **Sensibilidade:** diária corrigida pelo Índice Nacional de Preços ao Consumidor Amplo (IPCA) desde 10/2011. Dá um limite menor.

**Limitações:**
- todo dia evitado é avaliado pela diária de enfermaria clínica; a de terapia intensiva vale R$ 800 na mesma portaria (art. 21);
- as duas afirmações (gasto e dias) são avaliações alternativas e não se somam: os R$ 300 já contêm o faturamento da internação.

**Leitura secundária (condição necessária).** Os dias de permanência comparados com o limite do gasto: se os dias caem menos que c, o gasto não pode ter caído c, desde que os dias evitados não valham mais por dia do que a média. Essa suposição é verificável em 2008–2010 e será relatada.

## 8. Afirmação, nível e multiplicidade

**Afirmação principal, por desfecho primário:**

| Resultado | Afirmação |
|---|---|
| Limite inferior do intervalo de 95% acima do limite negativo, nas duas condições da seção 4.4 | **"O programa não se paga"** nesse desfecho |
| Limite superior do intervalo de 95% abaixo do limite negativo | "O efeito é pelo menos o necessário para o programa se pagar" |
| Demais casos | Inconclusivo |

- **Nível:** cada afirmação é um teste unilateral a 2,5%. Com dois desfechos primários, a probabilidade de pelo menos uma afirmação falsa fica em no máximo 5%.
- **Afirmação conjunta:** "não se paga nem pelo gasto nem pelos leitos" exige os dois desfechos.
- **Informado, sem ser a afirmação principal:**
  - a equivalência bilateral: intervalo de 95% inteiro dentro de ± o limite, que exclui também aumento relevante;
  - o teste de efeito diferente de zero, bilateral, com correção de Holm entre os dois primários.
- **Secundários:** intervalos de 95% sem correção, com esse aviso.

## 9. Tratamento

Sem mudança em relação à versão 2.

- **Nome do estimando:** efeito de ter **equipe ativa cadastrada no CNES**. Não é o efeito da habilitação nem do repasse federal. A série bate com a habilitação até 2016; depois disso a relação é desconhecida.
- **Definição:** pelo menos uma equipe 22 ou 46 sem data de desativação no arquivo do mês. Ano de adoção = ano do primeiro mês com equipe. Tratamento absorvente.
- **Ano de adoção: arquivo do mês contra data declarada:**

| Conjunto | Municípios | Mesmo ano | Declarada 1 ano antes | Declarada 2 anos ou mais antes | Declarada 1 ano depois | Ano muda em |
|---|---|---|---|---|---|---|
| Todos os que adotaram | 1.108 | 1.020 | 50 | 10 | 28 | 88 (7,9%) |
| Coortes do estimando | 337 | 297 | 19 | 4 | 17 | 40 (11,9%) |

- **Sensibilidades:** adoção pela data declarada; exclusão dos 66 municípios com lacuna nos anos 1 a 3; todos os registros em vez de só ativas.

## 10. Estimador e reprodução do pacote `did`

**Estimador.** Callaway e Sant'Anna (2021), duplamente robusto, calculado par a par: cada célula (coorte g, ano t) é uma chamada a `DRDID::drdid_panel`, a mesma função que o `did` usa por dentro.

**Por que não o `did` direto.** A regra "não adota até t+1, com ano-base g−1" não existe no pacote: nele, antecipação de 1 ano recua também o ano-base para g−2. A sensibilidade por região e a análise de transbordamento também exigem conjuntos de comparação que mudam no tempo.

**Reprodução, feita sem dados de desfecho** (`R/17_pairwise_did.R`, `R/18_validate_pairwise_vs_did.R`, `data/validation_pairwise_vs_did.csv`). Especificação padrão do `did`: ainda não tratados, sem restrição de região, duplamente robusto, ano-base variável, erro-padrão analítico.

| Dados | Células | Maior diferença no efeito por célula | No erro-padrão por célula | No efeito médio dos anos 1 a 3 | No erro-padrão desse efeito |
|---|---|---|---|---|---|
| `mpdta` (exemplo do pacote), sem peso | 12 | 1,1 × 10⁻¹⁶ | 3,1 × 10⁻¹⁷ | 1,4 × 10⁻¹⁷ | 0 |
| `mpdta`, com peso de população | 12 | 3,6 × 10⁻¹⁷ | 5,6 × 10⁻¹⁷ | 0 | 3,5 × 10⁻¹⁸ |
| Coortes reais do universo (2011 a 2019), peso de população, **desfecho simulado** | 99 | 8,5 × 10⁻¹⁵ | 6,6 × 10⁻¹⁵ | 1,5 × 10⁻¹⁶ | 5,2 × 10⁻¹⁸ |

- **Resultado:** as diferenças estão no nível do arredondamento da máquina. Os efeitos por tempo de evento também coincidem (maior diferença de 5,9 × 10⁻¹⁵).
- **Regra do desenho no mesmo dado simulado:** o padrão do `did` dá −0,0676 e a regra do desenho (coortes de 2011 a 2016, comparação que não adota até t+1) dá −0,0686, com erro-padrão de 0,0058 nos dois. O efeito simulado é −0,060. É um único sorteio; a distância ao valor simulado é de 1,3 e 1,5 erro-padrão.
- **O que falta:** repetir a reprodução com os desfechos reais, primeiro nas células anteriores ao tratamento (conferência cega) e depois em todas. O resultado do `did` padrão será relatado ao lado do principal.

**Simulação de cobertura do intervalo analítico (critério fixado antes de rodar).**
- **Motivo:** os pesos são concentrados (26 a 100 controles efetivos), e o intervalo analítico pode cobrir menos que o nominal.
- **O que é simulado:** o estimador principal (regra do desenho, peso de população, logaritmo da população como covariável) na estrutura real de adoção dos 1.599 municípios. O desfecho é simulado: efeito fixo do município, tendência comum, tendência que depende do logaritmo da população, efeito conhecido (−0,060 na média dos anos 1 a 3) e ruído.
- **Cenários de ruído (5):**
  1. independente, homocedástico e normal;
  2. variância inversamente proporcional à população;
  3. autocorrelação de 0,5 dentro do município;
  4. caudas pesadas (t de Student com 3 graus de liberdade);
  5. os três desvios juntos.
- **Por que dispensa dado real:** com efeito homogêneo, o erro da estimativa e o erro-padrão são proporcionais ao ruído. A cobertura depende da forma do ruído, não da escala.
- **Sorteios:** 2.000 por cenário, com semente 20261212. O erro de Monte Carlo de uma cobertura de 95% é de 0,5 ponto percentual.
- **Critério:** cobertura abaixo de 93%, para intervalo nominal de 95%, leva ao bootstrap. Vale para o intervalo com erro-padrão agrupado por município; basta um cenário abaixo de 93%.
- **Relatados:** número de sorteios; viés médio; razão entre o erro-padrão médio e o desvio-padrão das estimativas; cobertura com erro-padrão por município, por região de saúde e com o maior dos dois; frequência de erro de cada lado do intervalo.
- **Fora da simulação:**
  - o intervalo de θ̂ − B̂, da condição com desconto;
  - ruído correlacionado entre municípios da mesma região;
  - viés por tendência mal especificada, que o espelho mede com dados reais.
- **Script e resultado:** `R/20_coverage_simulation.R`; o resultado fica registrado na seção 14.

## 11. Demais itens

| Item | Definição | Sensibilidade |
|---|---|---|
| Unidade e frequência | Município-ano | Município-trimestre |
| Local | Município de residência (MUNIC_RES) | — |
| Comparação | Todos os que não adotam até t+1 | Só regiões de saúde sem município tratado; só nunca tratados; `did` padrão |
| Covariáveis | Só de 2010 ou antes: logaritmo da população, região, leitos do SUS por 1.000 habitantes em 12/2010, cobertura da Estratégia Saúde da Família, produto interno bruto per capita, presença de SAMU e de pronto atendimento | Com a média do desfecho em 2008–2010; sem covariáveis |
| Erro-padrão | Analítico, pela função de influência, agrupado por município. Passa a bootstrap se a simulação da seção 10 ficar abaixo do critério | Por região de saúde. **A regra de decisão usa o maior dos dois** |
| Janela | 2008 a 2019 | 2008 a 2025, com 2020–2021 em separado |
| SAMU e UPA | Presença em 2010 como covariável | Sem as coortes que ganham SAMU ou pronto atendimento a 12 meses da adoção |
| Deflator | IPCA, média anual, para o limite do gasto e a apresentação | — |
| Efeitos relatados | Por tempo de evento (−4 a +5), por coorte, por ano e por porte | — |

**Reprodução do estudo de 2019.**
- **Contagem de tratados:** comparação descritiva, sem tolerância.
- **Coeficiente:** critério fixado antes de qualquer estimativa: sinal igual e estimativa reproduzida dentro do intervalo de 95% publicado, com a especificação do estudo.
- **Depois:** a mesma especificação com erro agrupado por município e com o primeiro estágio, que o passo 2 mostra nulo em 2011 e 2012.

## 12. Conferência cega

**O que é lido.** Só observações sem equipe própria: todos os municípios-ano anteriores à adoção e os municípios nunca tratados. As linhas posteriores à adoção ficam num arquivo separado, que nenhum script lê até o seu de acordo.

**O que é calculado.**
1. **Limites** L (gasto) e L_D (dias), com e sem peso e por faixa de porte, e os fatores de atenuação medidos nos dados. L_D também com a diária de R$ 200 (sensibilidade).
2. **Transbordamento**, pelas definições congeladas da seção 4.3: ŝ(k), o desconto B̂ e o seu erro-padrão, e o teste de tendência anterior à exposição. O desconto com as duas parcelas é relatado em separado (sensibilidade). É a única estimativa de efeito da conferência; será relatada qualquer que seja o resultado.
3. **Espelho do estimando antes do tratamento:** média dos anos −4, −3 e −2 contra o ano −1, nas coortes de 2012 a 2016 (320 municípios), com os mesmos pesos e covariáveis. Para cada coorte, a comparação é a do ano 3 do estimando real (quem não adota até g+4), a menor das três.
4. **Precisão:** erro-padrão do espelho, agrupado por município e por região de saúde, como aproximação do erro-padrão do estimando.
5. **Por faixa de porte** (20 a 40 mil; 40 a 100 mil; 100 mil ou mais): efetivo de controles, erro-padrão do espelho e limite da faixa.
6. **Reprodução do `did`** com os desfechos reais, nas células anteriores ao tratamento.
7. **Verificações de dados:** DIAS_PERM e datas nas autorizações de prorrogação, faturamento tardio e valor por dia das internações clínicas longas.

**O que é informado.**
- **Menor limite demonstrável:** θp + 2,80 × erro-padrão, isto é, o menor limite para o qual "não se paga" seria afirmado com poder de 80% se o efeito verdadeiro fosse θp.
- **Menor efeito detectável:** 3,08 × erro-padrão (teste bilateral a 2,5%, poder de 80%).
- **θp:** 1,1% no gasto e 2,1% nos dias, aceitos por você para esta regra.

**Regra de decisão**, por desfecho primário. Em cada desfecho, L é o limite dele (L no gasto, L_D nos dias), ep é o maior dos dois erros-padrão do espelho e ep_B é o erro-padrão do desconto.

| Condição | Conteúdo |
|---|---|
| (a) Precisão, informada das duas formas | **(a1) só com o erro-padrão do espelho:** ep ≤ (f × L − θp) ÷ 2,80. **(a2) com o erro do desconto somado:** √(ep² + ep_B²) ≤ (f × L − θp − m) ÷ 2,80 |
| (b) Espelho do estimando | Intervalo de 95% do espelho dentro de ± f × L |
| (c) Tendência anterior à exposição | O teste da seção 4.3 passa |

- **Decide a forma (a2).** A (a1) mostra quanto de uma falha vem do transbordamento.
- **m** é a margem para transbordamento de sinal contrário: m = −B̂ se B̂ for negativo, e zero nos demais casos.
- Em (a2), a covariância entre a estimativa principal e o desconto é tratada como zero; é aproximação.

| Resultado | Consequência |
|---|---|
| Pelo menos um primário cumpre (a2), (b) e (c) | **Segue**, sem revisão. O outro primário segue com a ressalva de poder insuficiente, se for o caso |
| Nenhum primário cumpre as três | **Muda**: uma única revisão, escolhida por você na lista abaixo e registrada com data e motivo antes de qualquer estimativa do efeito do programa. A conferência roda mais uma vez |
| Depois da revisão, nenhum primário cumpre as condições em vigor | **Cai** como estudo de equivalência. Sobra o resultado documental; publicá-lo como nota é decisão sua |

**Revisões admitidas (no máximo uma):**
- **Ponderação:** média simples, com o limite recalculado pela mesma regra. A afirmação muda de "o programa, no agregado" para "o município típico que adota".
- **Covariáveis**, se a falha for no espelho: incluir a média do desfecho em 2008–2010 ou retirar todas.
- **Transbordamento como sensibilidade:** a afirmação principal passa a exigir só a condição sem desconto e é declarada **condicional à ausência de interferência entre vizinhos**. A condição com desconto vira sensibilidade. Na nova rodada decide a forma (a1), e a condição (c) deixa de valer.

A troca do grupo de comparação saiu da lista (sua decisão 1).

**Limites da conferência.**
- O erro-padrão do espelho é aproximação. Se, depois da abertura, o do estimando for maior e o intervalo não excluir o limite, o resultado é "inconclusivo", sem nova revisão.
- O espelho mede tendência anterior; não prova tendências paralelas depois. Na análise final entra a sensibilidade de Rambachan e Roth (2023).

## 13. O que falta conferir ou baixar

| Item | Para | Volume |
|---|---|---|
| SIH, arquivos RD, 2008–2019 | Desfechos | 3.888 arquivos, 9,86 GB, pela listagem do FTP de 12/12/2026. Depende do seu de acordo |
| SIDRA 200 e 9514 | Denominador | Poucos MB |
| CNES, arquivos de leitos de 12/2010; cobertura da Estratégia Saúde da Família e PIB de 2010 | Covariáveis | Pequeno; fontes a confirmar |
| CNES, arquivos de estabelecimentos | SAMU e pronto atendimento | A estimar |
| IPCA | Limite do gasto | Série pública |

**Arquivos desta versão.**

| Arquivo | Conteúdo |
|---|---|
| `R/16_design_inputs.R` | Universo, suporte comum, datas, exposição, custeio, regiões de saúde |
| `R/17_pairwise_did.R` | Estimador par a par (funções) |
| `R/18_validate_pairwise_vs_did.R` | Reprodução do `did`, sem dados de desfecho |
| `R/19_design_inputs_v3.R` | Efetivo de controles, coeficientes do desconto e amostra do transbordamento |
| `R/20_coverage_simulation.R` | Simulação de cobertura do intervalo analítico, sem dados de desfecho |
| `data/design_universe_exposure.csv` | Universo com região de saúde e ano de exposição |
| `data/design_effective_controls.csv` | Efetivo de controles por recorte |
| `data/design_spillover_discount_coefficients.csv` | Coeficientes bₖ |
| `data/design_spillover_cells.csv` | Amostra da análise de transbordamento |
| `data/validation_pairwise_vs_did.csv` | Diferenças entre o par a par e o `did` |
| `data/validation_pairwise_design_rule_simulated.csv` | Regra do desenho no dado simulado |
| `data/coverage_simulation_summary.csv`, `_draws.csv` e `_meta.csv` | Resultado, sorteios e registro da simulação de cobertura |
| `data-raw/sih/doc/tab_sih/` | Tabelas de conversão do SIH |
| `data-raw/validation/normas/` | Portaria 2.395/2011 e Portaria de Consolidação 6/2017 |

## 14. Registro posterior à fixação: simulação de cobertura

Rodada em 12/12/2026, das 17:07 às 17:19, depois de gravado o critério da seção 10 (`logs/coverage_simulation_prerun.txt`). Foram 2.000 sorteios em cada cenário, 10.000 ajustes ao todo. O efeito simulado é −0,060.

| Cenário de ruído | Sorteios | Viés médio | Viés ÷ desvio-padrão das estimativas | Erro-padrão médio ÷ desvio-padrão das estimativas | Cobertura, erro-padrão por município | Cobertura, por região de saúde | Cobertura, maior dos dois | Limite inferior acima do valor verdadeiro | Limite superior abaixo do valor verdadeiro |
|---|---|---|---|---|---|---|---|---|---|
| 1. Independente, homocedástico, normal | 2.000 | −0,00015 | −0,02 | 0,95 | 93,75% | 93,30% | 94,10% | 2,60% | 3,65% |
| 2. Variância inversa à população | 2.000 | −0,00005 | −0,02 | 1,01 | 95,05% | 95,10% | 95,35% | 2,75% | 2,20% |
| 3. Autocorrelação de 0,5 | 2.000 | +0,00014 | +0,02 | 1,00 | 94,70% | 94,70% | 95,35% | 2,90% | 2,40% |
| 4. Caudas pesadas | 2.000 | −0,00006 | −0,01 | 0,94 | 93,90% | 93,60% | 94,50% | 3,00% | 3,10% |
| 5. Os três desvios juntos | 2.000 | +0,00001 | 0,00 | 0,98 | 95,25% | 95,05% | 95,60% | 2,15% | 2,60% |

- **Critério:** a menor cobertura com erro-padrão por município é 93,75%, no cenário 1. Nenhum cenário fica abaixo de 93%. **A inferência continua analítica.**
- **Margem:** 0,75 ponto percentual acima do critério, com erro de Monte Carlo de 0,54 ponto.
- **Onde o intervalo fica curto:** nos dois cenários homocedásticos (1 e 4), o erro-padrão médio é 5% a 6% menor que o desvio-padrão das estimativas. Nos cenários com variância inversa à população, a cobertura é a nominal.
- **Lado que importa para "não se paga":** o limite inferior fica acima do valor verdadeiro em 2,15% a 3,00% dos sorteios; o nominal é 2,5%, com erro de Monte Carlo de 0,35 ponto.
- **Viés:** em nenhum cenário passa de 0,02 desvio-padrão das estimativas nem do erro de Monte Carlo.
- **Não coberto:** os três itens "fora da simulação" da seção 10.
- **Arquivos:** `data/coverage_simulation_summary.csv`, `data/coverage_simulation_draws.csv` e `data/coverage_simulation_meta.csv`.
