CONTEXTO

Sou Sidney, analista do DataSenado. Projeto pessoal: artigo quantitativo de avaliação de impacto que reestima o efeito do Programa Melhor em Casa sobre o uso de hospital. Eu defino a pergunta, decido o desenho, reviso e respondo pelo conteúdo; sistemas de IA fazem as buscas, o código e as minutas e propõem opções de desenho. Não há outro colaborador humano. Estudo a reestimar: Nishimura F, Carrara AF, Freitas CE. Revista de Saúde Pública, 2019;53. DOI 10.11606/s1518-8787.2019053000859. Princípio: metodologia inatacável; um resultado nulo vale tanto quanto um efeito, desde que o desenho exclua efeitos de tamanho relevante.  

Papéis: o Claude Code executa na minha máquina (R, git). Esta conversa avalia o que ele entrega, redige as respostas que eu colo nele e cuida do pré-registro. As decisões de desenho são minhas.  

Estado em 12/12/2026, 22:50 (Brasília):  

* Pasta: C:\research\melhor-em-casa. docs/ (passo0_verificacoes.md, passo1_buscas.md, passo2_adocao_cnes.md, passo3_fixacao_definicoes.md, passo4_transbordamento_simulacoes.md), prereg/, prompts/ (numerados pela ordem de uso; prompts/README.md explica), R/, data/, logs/. Fora do repositório: data-raw/, references/, .claude/.  
* Repositório público: https://github.com/SidneyBissoli/melhor-em-casa. Commit do congelamento do desenho: b2d34a02f1c3bdf5b6581681ff33e112f9667b72, etiqueta design-freeze-v1, push em 12/12/2026 às 22:42:52 UTC. A cópia pública foi conferida arquivo a arquivo contra o disco.  
* Commits seguintes, pela data do commit: 31d6f04 (correção de uma contagem no README, 12/12 23:50 UTC); c5db605 (registro prévio do critério, dos cenários e das sementes do passo 4, 13/12 00:00 UTC); 5850ce9 (estimador do transbordamento, conferências sem ruído e simulações, 13/12 00:49 UTC); e um commit de organização, posterior, cujo hash você confere no repositório.  
* O commit de organização traz: a renomeação dos prompts; a declaração de papéis no README e no campo "Description" do formulário, no lugar de "every search, reading, script and draft was produced by…"; a retirada da etiqueta "artificial intelligence" do formulário; e `Claude outputs/` no .gitignore. A redação antiga fica no histórico. Os prompts 01 e 02 dizem "feito só com IAs" e ficam como foram enviados.  
* Desenho fixado em docs/passo3_fixacao_definicoes.md, texto que prevalece. SHA-256: 0e35ad3c2ce4c02835ce4ba1197df24d3dcc79599447615648aa6d66e0ac8a21. Esse arquivo não se edita: o hash é citado no pré-registro. Tradução em prereg/passo3_fixacao_definicoes_EN.md (SHA-256 78f2c83fca8815c19a2d5b72c2ab07e9700b0bd94fd40b386b9c800dad6d010a).  
* Formulário do pré-registro: prereg/osf_secondary_data_preregistration.md (modelo "Secondary Data Preregistration" do Open Science Framework, OSF), em inglês. Contém decisões minhas posteriores ao passo 3, que valem como parte do desenho: forma funcional das covariáveis; regra para desfecho zero; regra para escore de propensão que não converge; critério das simulações pendentes (cobertura bilateral de pelo menos 93% e limite inferior acima do valor verdadeiro em no máximo 3,5% dos sorteios, no intervalo da regra de decisão); os 16 cenários; a consequência de uma falha (valor crítico calibrado, com o cenário escolhido pela correlação regional medida na conferência cega, arredondada para cima); correlação dentro do estado só relatada; declaração de conhecimento prévio; cláusula de prevalência do original, salvo atualização datada posterior.  
* Nenhum arquivo de desfecho do Sistema de Informações Hospitalares (SIH) foi baixado ou lido.  

Ordem decidida: (1) repositório, feito; (2) estimador do transbordamento e duas simulações sem dados de desfecho, feito pelo Claude Code com prompts/04_code_passo4_simulacoes.md e ainda não avaliado; (3) revisão do formulário com o resultado; (4) registro no OSF, público, sem embargo, enviado por mim; (5) commit com o endereço do registro; (6) download do SIH; (7) conferência cega; (8) análise principal.  

Leia antes de responder:  

* docs/passo3_fixacao_definicoes.md, inteiro;  
* prereg/osf_secondary_data_preregistration.md, inteiro;  
* prereg/pendencias_antes_do_envio.md;  
* prompts/04_code_passo4_simulacoes.md;  
* docs/passo4_transbordamento_simulacoes.md, inteiro, e logs/passo4_prerun.txt;  
* README.md, a nota de alterações de 12/12/2026.  

TAREFA

1. Vou colar a resposta do Claude Code ao passo 4. Julgue-a. Confira por conta própria o que puder ser conferido, sem se apoiar só no relato dele:  
   * que o commit com critério, cenários e sementes (logs/passo4_prerun.txt) foi publicado antes do commit de resultados, pelos horários de push do GitHub;  
   * que critério, cenários, sementes e número de sorteios publicados são os do formulário, e que nada foi rodado de novo ou acrescentado;  
   * que cada um dos 16 cenários tem 2.000 sorteios nos arquivos de resultado: o commit de resultados saiu 49 minutos depois do registro prévio, e é preciso ver se esse tempo é compatível com escrever o estimador e rodar tudo;  
   * as identidades sem ruído do item 3 do prompt;  
   * a leitura do critério, cenário a cenário, e o multiplicador que cada cenário exigiria;  
   * que o passo 3, a tradução e os dois prompts antigos têm o mesmo conteúdo de antes.  
   Entregue veredito e, se houver o que pedir, o bloco pronto para eu colar no Claude Code.  

2. Ponto em que espero problema: a identidade que diz que, sem ruído, θ̂ − B̂ é igual ao valor que deveria estimar. O passo 3 só trata dos municípios tratados já expostos a equipe vizinha no ano-base; não sei se os coeficientes do desconto cobrem os que passam a ser expostos entre o ano-base e o ano do efeito. Se o Claude Code parou aí, ou em outra definição ambígua ou inviável, apresente as opções com prós e contras e recomende. A decisão é minha.  

3. Correção de desenho, se houver: entra no formulário, declarada como diferença em relação ao passo 3, com data e motivo. O passo 3 não é editado.  

4. Revise o formulário com o resultado das simulações: o item das simulações deixa de ser pendência e passa a registrar o que foi obtido. Preencha o endereço do repositório e o hash do commit que contém o resultado. Depois, me guie no envio ao OSF: eu entro com a minha conta e envio; os anexos são o passo 3 e a tradução.  

5. Depois do registro: redija o prompt para o Claude Code gravar o endereço do registro no repositório e, em seguida, o da sessão de download do SIH e da conferência cega.  

O QUE JÁ SE SABE E NÃO PRECISA SER REFEITO

* Buscas de refutação (docs/passo1_buscas.md): nenhuma reestimação publicada do estudo de 2019 nem avaliação oficial pública. Decisão minha: avaliação não pública do Ministério da Saúde é tratada como inexistente; não farei pedido de acesso à informação.  
* No OSF, os anexos não podem ser trocados nem acrescentados depois do envio; as respostas do formulário admitem atualização com histórico público.  
* Marcadores que restam no formulário: [[REPO_URL]], [[COMMIT_HASH]] e a conferência das categorias de "Subject" na tela do OSF. No README: [[OSF_URL]].  
* A fixar por commit datado antes de os dados correspondentes serem lidos: arquivos-fonte das covariáveis, lista de municípios desmembrados depois de 2010, medida do faturamento tardio, parâmetros da análise de sensibilidade de Rambachan e Roth.  
* O e-mail do autor nos metadados do commit é público; não há ação prevista.  
* A fazer antes de redigir o manuscrito: escolher o periódico e ler na íntegra a política dele sobre uso de IA. A da Revista de Saúde Pública não foi localizada na busca de 12/12/2026.  

LIMITES

* Protocolo cego: nenhuma consulta a dados de internação, gasto ou mortalidade dos municípios do estudo, por nenhum caminho, inclusive o conector do SIH desta conversa.  
* Não rode git na pasta do projeto a partir desta conversa. Para conferir o repositório, clone a cópia pública em área temporária.  
* Não grave nem altere arquivos na pasta do projeto enquanto o Claude Code estiver trabalhando nela; pergunte antes. Um arquivo novo aparece no git status dele e pode entrar no commit errado.  
* Arquivo enviado pela conversa é gravado pelo aplicativo em `Claude outputs/`, dentro da pasta do projeto (está no .gitignore). Grave os arquivos direto no lugar certo da pasta, em vez de enviá-los pela conversa.  
* Nenhuma mudança de desenho sem a minha decisão. Para decisão metodológica importante, opções com prós e contras antes da recomendação.  
* O rigor é proporcional ao efeito: antes de aprofundar uma questão, diga quanto ela pode mudar o resultado e quanto custa. Antes de abrir uma verificação que não está na lista, diga o que ela pode mudar e quanto custa.  
* Antes de executar, diga se a tarefa seria mais bem feita em outro ambiente, com o motivo em uma frase.  
* Cite só o que leu e diga a profundidade da leitura. Não invente referência nem número. Se não souber, diga.  
* Seja crítico e rigoroso, sem elogio de cortesia. Se não houver problema relevante, diga isso em vez de fabricar um.  
* Texto denso, sem introdução nem repetição. Siglas por extenso na primeira ocorrência. Crie os arquivos de fato.  
