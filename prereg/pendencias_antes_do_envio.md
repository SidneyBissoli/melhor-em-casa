# Pré-registro no OSF: pendências antes do envio (12/12/2026)

O registro enviado não pode ser apagado e os arquivos anexos não podem ser trocados. As respostas do formulário admitem atualização posterior, com histórico público.  

## 1. Ordem (decidida em 12/12/2026)

1. Claude Code cria o repositório público (`prompts/03_code_repositorio.md`).  
2. Claude Code escreve o estimador do transbordamento e roda as duas simulações (`prompts/04_code_passo4_simulacoes.md`), com critério e cenários publicados antes de rodar.  
3. Revisão do formulário com o resultado: o item das simulações deixa de ser pendência e passa a registrar o que foi obtido.  
4. Você preenche o formulário no OSF (modelo "Secondary Data Preregistration"), anexa os dois arquivos e envia como público, sem embargo. O formulário cita o commit que contém o resultado das simulações.  
5. Claude Code grava o endereço do registro no repositório.  
6. Só então o SIH é baixado.  

## 2. Campos que só você preenche

| Marcador | Onde | O que é |
|---|---|---|
| `[[REPO_URL]]`, `[[COMMIT_HASH]]` | Formulário, README | Saem do passo 2 da ordem acima |
| `[[OSF_URL]]` | README | Sai do passo 3 |
| Subject | Formulário | Conferir contra a lista que o OSF oferece |
| Item 6 de "Prior knowledge" | Formulário | Declaração sobre o que você já conhecia do SIH. Confirmada por você em 12/12/2026 |

## 3. Três frases que eu acrescentei e que não estão no passo 3 (confirmadas por você em 12/12/2026)

Cada uma fecha um grau de liberdade que o passo 3 deixa aberto. Os marcadores saíram do formulário.  

| Marcador | Frase | O que muda |
|---|---|---|
| D1 | Forma das covariáveis: região em cinco indicadores; leitos e cobertura em nível; produto interno bruto per capita em logaritmo; SAMU e pronto atendimento como presença em 12/2010 | Pouco no resultado; fecha a escolha de forma funcional depois de ver o espelho |
| D2 | Desfecho zero em algum município-ano: o município sai da análise daquele desfecho e a contagem é informada | Nada, se não houver zero, que é o esperado acima de 20 mil habitantes |
| D3 | Escore de propensão que não converge ou dá probabilidade 1: a célula é estimada só com o logaritmo da população | Só importa se ocorrer; sem regra, a saída seria escolhida depois de ver o problema |

## 4. O que mais é meu, e não do passo 3

- **Cláusula de prevalência.** O original em português vale sobre a tradução e sobre o formulário. Motivo: tradução integral cria risco de divergência, e divergência em pré-registro é grau de liberdade.  
- **θp na escala do logaritmo.** O passo 3 dá 1,1% e 2,1% sem dizer a escala; converti pela regra do próprio passo 3, −ln(1 − c). Muda a terceira casa decimal.  
- **Lista "Items to be fixed after registration".** Reúne o que o passo 3 marca como "ainda a conferir" e as duas simulações que pedi antes da leitura do SIH. Critério fixado por você em 12/12/2026: cobertura bilateral de pelo menos 93% e limite inferior acima do valor verdadeiro em no máximo 3,5% dos sorteios, no intervalo da regra de decisão. Cenários e consequência fixados por você em 12/12/2026: grade de 10%, 30% e 50% de ruído regional; cenário escolhido pela correlação medida na conferência cega, arredondada para cima; valor crítico calibrado se esse cenário falhar; correlação dentro do estado só relatada. Completei a regra com três detalhes: estimador de análise de variância, sem peso, para a medida; parcela regional definida em relação ao município de população mediana; multiplicador nunca abaixo de 1,96. A extensão do ruído regional à simulação do intervalo de θ̂ − B̂ foi aceita por você em 12/12/2026.  
- **Expectativa declarada em "Hypotheses".** Diz que você espera sustentar H1 e tem menos certeza de H2. Vem da seção 5 do passo 0. Confirmada por você em 12/12/2026.  
- **Perguntas RQ3 e RQ4.** Transbordamento e reprodução do estudo de 2019 entram como perguntas de pesquisa, sem hipótese direcional.  
- **Orientação numérica.** "Erro-padrão do espelho de no máximo 0,027" é conta minha com o limite documental de 8,7%: (0,964 × 0,0910 − 0,0111) ÷ 2,80. Está marcada como orientação, não como critério.  

## 5. Conferências feitas

- Tradução: os números de todas as 404 linhas foram comparados com o original por script. As 34 linhas que diferem são datas por extenso, "mil" escrito em algarismos e números de portaria.  
- Formulário: contagens e regras conferidas contra o passo 3; aritmética do universo (1.651 − 19 − 9 − 24 = 1.599) e das coortes refeita.  
- Não conferido: os nomes das categorias de "Subject" no OSF; o caminho do SIH no FTP, que o formulário não cita.  
