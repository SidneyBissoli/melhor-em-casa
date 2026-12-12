CONTEXTO

Projeto em C:\research\melhor-em-casa. O desenho está fixado em docs/passo3_fixacao_definicoes.md (versão final, 12/12/2026) e nas respostas do formulário do pré-registro. Ordem decidida: repositório público no GitHub (esta sessão); estimador do transbordamento e duas simulações, sem dados de desfecho (sessão seguinte, prompts/prompt_passo4_simulacoes.md); registro no Open Science Framework (OSF); só então o download do SIH.  

Organização da pasta: documentos de trabalho em docs/, prompts em prompts/, pré-registro em prereg/. Em R/00_setup.R, a linha que conferia a raiz do projeto passou a procurar R/00_setup.R em vez de um prompt; é a única alteração em script.  

Arquivos novos, já na pasta: README.md, LICENSE.md, .gitattributes, .gitignore ampliado, prereg/passo3_fixacao_definicoes_EN.md (tradução), prereg/osf_secondary_data_preregistration.md (respostas do formulário do OSF), prereg/pendencias_antes_do_envio.md, prompts/prompt_passo4_simulacoes.md (roteiro da sessão seguinte).  

Decisões minhas: repositório público; entra tudo como está (passos 0 a 3, prompts, R/, data/, logs/); as únicas alterações nos documentos de trabalho, já feitas e declaradas no README, são a troca de "etapa 1" por "passo 0" e a linha de conferência da raiz em R/00_setup.R; ficam fora data-raw/, references/ e .claude/; apareço com o meu nome, como projeto pessoal, sem vínculo institucional.  

TAREFA

1. Conferência antes de criar o repositório. Não crie nada ainda.  
   a. SHA-256 de docs/passo3_fixacao_definicoes.md. Tem de ser 0e35ad3c2ce4c02835ce4ba1197df24d3dcc79599447615648aa6d66e0ac8a21. Se não for, pare e me diga.  
   b. Liste o que entraria no commit (simulação, sem gravar): número de arquivos, tamanho total e os dez maiores. Confirme que nada de data-raw/, references/ ou .claude/ entra.  
   c. Procure, só nos arquivos que entram, por credenciais, tokens, endereços de e-mail e caminhos com nome de usuário. Caminhos C:/research/melhor-em-casa nos logs de download são esperados e ficam. Achou outra coisa: pare e me mostre.  
   d. Confirme que nenhum arquivo com dados de internação, gasto ou mortalidade por município existe em data/ ou logs/.  

2. Me pergunte o nome do repositório (sugestão: melhor-em-casa-break-even). Meu nome e o ORCID já estão em README.md, LICENSE.md e no formulário. Não toque nos marcadores [[...]] que restam.  

3. Grave logs/session_info.txt com a saída de sessionInfo() depois de carregar os pacotes usados nos scripts (tidyverse, arrow, curl, xml2, jsonlite, readxl, stringi, microdatasus, did, DRDID, future, furrr).  

4. Repositório local.  
   a. git init com ramo main. O arquivo .gitattributes já desliga a conversão de fim de linha (* -text): os arquivos têm de entrar byte a byte como estão no disco, porque o pré-registro cita o SHA-256 deles. Confira com git ls-files --eol que nenhum arquivo aparece com conversão pendente.  
   b. Um único commit com tudo. Mensagem: "Design freeze before any hospital outcome data is downloaded or read".  
   c. Etiqueta anotada design-freeze-v1 nesse commit.  
   d. Confira que o conteúdo gravado de docs/passo3_fixacao_definicoes.md tem o mesmo SHA-256 do item 1a (git show HEAD:docs/passo3_fixacao_definicoes.md | sha256sum).  

5. Publicação. Antes de executar, me mostre o comando e espere o meu sim: a partir daqui o conteúdo fica público.  
   a. gh repo create com visibilidade pública, a partir da pasta, com push do ramo e da etiqueta.  
   b. Confira no remoto: git ls-remote mostra o commit e a etiqueta.  

6. Me entregue, em uma tabela: endereço do repositório; hash completo do commit; SHA-256 de docs/passo3_fixacao_definicoes.md e de prereg/passo3_fixacao_definicoes_EN.md; data e hora do push.  

7. Pare. O registro no OSF não é agora: vem depois da sessão seguinte, e o formulário citará o commit que tiver o resultado das simulações. Não preencha os marcadores [[...]] que restam.  

LIMITES

* Nenhum arquivo do SIH é baixado ou lido nesta sessão. Nenhuma estimativa.  
* Não edite docs/passo0_verificacoes.md, docs/passo1_buscas.md, docs/passo2_adocao_cnes.md, docs/passo3_fixacao_definicoes.md, os prompts, R/, data/ nem os logs existentes. Confira os tamanhos antes e depois.  
* Não reescreva histórico depois do push (sem amend, sem force push). Erro depois do push se corrige com commit novo.  
* A data do commit não prova anterioridade; quem prova é o registro do OSF e o push no GitHub. Não ajuste datas.  
* Se algo não bater com o que está escrito aqui, pare e pergunte.  
