CONTEXTO

Projeto em C:\research\melhor-em-casa, já público no GitHub: https://github.com/SidneyBissoli/melhor-em-casa, commit b2d34a02f1c3bdf5b6581681ff33e112f9667b72 (etiqueta design-freeze-v1). O desenho está fixado em docs/passo3_fixacao_definicoes.md e nas respostas do formulário do pré-registro, prereg/osf_secondary_data_preregistration.md. O que só existe no formulário foi decidido por mim depois do passo 3 e vale como parte do desenho.  

Ordem decidida: repositório (feito), esta sessão, registro no Open Science Framework (OSF), e só então o download do Sistema de Informações Hospitalares (SIH).  

Esta sessão escreve o estimador do transbordamento, que ainda não existe, e roda as duas simulações pendentes. Nenhum dado de desfecho. O objetivo é saber, antes de congelar o registro, se as definições das seções 4.3 e 4.4 do passo 3 são executáveis como estão escritas.  

Leia antes de qualquer código:  
* docs/passo3_fixacao_definicoes.md, seções 4.3, 4.4, 8, 10, 12 e 14;  
* prereg/osf_secondary_data_preregistration.md, campos "Statistical models" (item das duas simulações), "Inference criteria" e "Assumption Violation/Model Non-Convergence";  
* R/17_pairwise_did.R, R/19_design_inputs_v3.R e R/20_coverage_simulation.R.  

O que já está fixado e não se discute nesta sessão:  
* Critério, no intervalo da regra de decisão (o maior entre o erro-padrão por município e por região de saúde), em todo cenário: cobertura bilateral de pelo menos 93% e limite inferior acima do valor verdadeiro em no máximo 3,5% dos sorteios.  
* Simulação (i), intervalo de θ̂: componente de ruído comum à região de saúde em cada ano, com 10%, 30% e 50% da variância do ruído do município de população mediana, somado às formas de ruído municipal 1 e 5 da simulação já feita. O componente regional é normal; independente entre anos sobre a forma 1 e com autocorrelação de 0,5 entre anos sobre a forma 5. São 6 cenários.  
* Simulação (ii), intervalo de θ̂ − B̂: transbordamento simulado de zero e de −2% em todos os anos de exposição, sobre as formas 1 e 5 (4 cenários); e o de −2% com o componente regional de (i), nos três níveis e nas duas formas (6 cenários).  
* 2.000 sorteios por cenário, com semente gravada antes de rodar.  
* Consequência de uma falha: valor crítico calibrado, escolhido pela correlação medida na conferência cega. Não se aplica nesta sessão; aqui só se informa o resultado.  

TAREFA

0. Antes de tudo, um commit à parte, com push. Há dois arquivos alterados no disco desde a etiqueta: README.md (correção de uma contagem na nota de alterações: 14 linhas, e não 15) e este prompt (que ganhou este item e o endereço do repositório). Confira com git status que são só esses dois e faça o commit com a mensagem "Fix line count in README note". Se houver outro arquivo alterado, pare e me mostre.  

1. Registro prévio, antes de qualquer execução. Grave logs/passo4_prerun.txt com: o critério, os 16 cenários, as sementes, o número de sorteios, o SHA-256 do passo 3 e do formulário, a data e a hora. Faça commit e push. Só depois comece. O push é o que data o critério antes do resultado.  

2. Estimador do transbordamento, em R/21_spillover.R, pelas definições congeladas da seção 4.3:  
   a. ŝ(k) para k de 0 a 8 e a faixa "5 ou mais";  
   b. o desconto B̂ = Σ bₖ × ŝ(k), com os coeficientes de data/design_spillover_discount_coefficients.csv, só a parcela dos controles;  
   c. erro-padrão de ŝ(k), de B̂ e de θ̂ − B̂ pela função de influência, agrupado por município e por região de saúde, com a covariância entre θ̂ e B̂ saindo das mesmas funções;  
   d. a estatística do teste de tendência anterior à exposição.  
   Use as funções de R/17_pairwise_did.R. Se precisar alterá-las, diga por quê e rode de novo R/18_validate_pairwise_vs_did.R.  

3. Conferências sem ruído, antes de simular. Para cada uma, escreva o processo gerador dos dados em uma tabela (quem recebe o quê, em que anos) e a diferença numérica encontrada.  
   a. Com transbordamento conhecido e sem ruído, ŝ(k) recupera s(k).  
   b. Com transbordamento conhecido, sem ruído e sem efeito do programa, a estimativa principal se desloca em Σ bₖ × s(k): confira a coluna dos controles e a soma das duas colunas, cada uma sob a hipótese que lhe corresponde na seção 4.4.  
   c. Diga qual é o valor verdadeiro que θ̂ − B̂ estima no processo gerador da simulação (ii) e mostre que, sem ruído, θ̂ − B̂ é igual a ele.  
   Se alguma identidade não fechar no nível do arredondamento da máquina, pare e me mostre antes de simular: é sinal de que uma definição congelada está ambígua ou incompleta.  

4. Simulações, em R/22_coverage_simulation_passo4.R, com processamento paralelo (o mesmo número de processos da simulação anterior, ou mais se a máquina permitir). Antes de rodar tudo, cronometre poucos sorteios e me diga o tempo total estimado; se passar de 4 horas, espere o meu sim.  
   Para cada cenário e para cada erro-padrão (município, região, o maior dos dois), informe: sorteios; viés médio; razão entre o erro-padrão médio e o desvio-padrão das estimativas; cobertura bilateral; frequência do limite inferior acima do valor verdadeiro; frequência do limite superior abaixo; e o menor multiplicador que levaria o cenário a 95% de cobertura e a no máximo 2,5% de erro do lado inferior.  
   Na simulação (ii), informe também em quantos sorteios B̂ foi positivo.  

5. Ocorrências. Conte e relate, sem decidir nada: células em que o escore de propensão não convergiu ou deu probabilidade 1 (a regra do formulário manda estimar a célula só com o logaritmo da população); coortes de exposição pequenas (2016 tem 7 municípios e 2018 tem 14); qualquer célula sem controles limpos.  

ENTREGA

* docs/passo4_transbordamento_simulacoes.md, com: o que foi implementado; as conferências do item 3; as tabelas do item 4; as ocorrências do item 5; a leitura do critério cenário a cenário, sem aplicar a consequência; e uma lista do que, no passo 3 ou no formulário, se mostrou ambíguo, inviável ou incompleto, com as opções de correção e sem escolher entre elas.  
* Scripts e tabelas de resultado em R/ e data/, logs em logs/.  
* Commit e push do resultado, separado do commit do item 1. Me informe os dois hashes.  
* Ao terminar, pare. O registro no OSF e a revisão do formulário não são desta sessão.  

LIMITES

* Nenhum arquivo do SIH é baixado ou lido. Nenhum dado de desfecho, nem agregado.  
* Nenhuma mudança de desenho. Se uma definição congelada não puder ser executada como está, pare, descreva o problema e as opções; a decisão é minha.  
* Critério, cenários, sementes e número de sorteios não mudam depois do push do item 1. Se um cenário falhar, relate; não rode de novo com outra semente nem acrescente cenários.  
* Não edite docs/passo0_verificacoes.md, docs/passo1_buscas.md, docs/passo2_adocao_cnes.md, docs/passo3_fixacao_definicoes.md, os prompts nem os arquivos de prereg/.  
* Sem reescrever histórico (sem amend, sem force push).  
* Convenções de código: tidyverse, operador |>, str_c() em vez de paste0(), comentários em inglês.  
* Antes de abrir uma verificação que não está na lista, diga o que ela pode mudar e quanto custa.  
