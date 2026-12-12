CONTEXTO

Sou Sidney, analista do DataSenado. Projeto: artigo quantitativo de avaliação de impacto feito só com IAs, reestimando o efeito do Programa Melhor em Casa sobre o uso de hospital (estudo a reestimar: Nishimura F, Carrara AF, Freitas CE. Revista de Saúde Pública, 2019;53. DOI 10.11606/s1518-8787.2019053000859). Princípio: metodologia inatacável; nulo vale tanto quanto efeito, se o desenho excluir efeitos de tamanho relevante.

Já feito, em C:\research\melhor-em-casa:

* etapa1_verificacoes.md (11/12/2026): documental. Leia as seções 3 (linha do tempo normativa), 7 (linha "Série de adoção" da tabela da seção 1 e critérios refeitos), 10 (o que falta fixar) e 11.
* passo1_buscas.md (12/12/2026): buscas de refutação. Veredito: segue. Leia a seção 1, os itens 2 e 5 da seção 3 e a seção 8 (decisão: avaliação não pública do Ministério é tratada como inexistente).
* references\: documentos do Ministério da Saúde. O que importa aqui é "Equipes habilitadas do PMeC 2026.xlsx": 2.166 equipes, colunas Região, UF, Município e Tipo Equipe, sem código do IBGE e sem data. Tipos: 960 do código 22 (equipe multiprofissional de atenção domiciliar tipo I), 389 do 46 (tipo II), 790 do 23 (equipe multiprofissional de apoio), 27 do 77 (equipe de apoio para reabilitação). 937 municípios distintos por UF e nome, 26 unidades da federação. O Ministério divulga 1.011 municípios: a diferença pode ser agrupamento de municípios e precisa ser explicada, não presumida.

Esta sessão constrói a série de adoção do programa no Cadastro Nacional de Estabelecimentos de Saúde (CNES). É a medida de exposição do artigo. Nada de desfecho.

---
TAREFA

Montar, a partir dos arquivos mensais de equipes do CNES, um painel município × mês com o número de equipes do programa por tipo (códigos 22, 23, 46 e 77), de 08/2011 até a última competência disponível, guardando a contagem bruta por tipo para que qualquer definição de tratamento possa ser derivada depois. Na ordem:

1. Fonte. Dizer de onde os arquivos vêm (FTP do DATASUS, pacote microdatasus, espelho em Parquet ou outro), o leiaute oficial das variáveis usadas (tipo de equipe, município, competência, identificador da equipe, estabelecimento, datas de ativação e desativação se existirem) e desde que competência cada código aparece. Pelo que sei, e não conferi: família "EP" dos arquivos de disseminação do CNES; código 46 só a partir de 07/2013 (Portaria SAS 761/2013); códigos 22 e 23 desde a Portaria SAS 672/2011. Confirme no leiaute e nos dados, não em mim.
2. Piloto verificável à mão, antes de escalar: uma unidade da federação pequena e três competências (12/2011, 12/2013 e a mais recente). Conferir as contagens por tipo com a tabulação oficial do CNES (TabNet, "Equipes de Saúde") e me mostrar o lado a lado. Só escale depois que eu conferir.
3. Painel completo: todas as unidades da federação e competências. Registrar arquivos ausentes, competências sem o código, mudanças de leiaute e duplicidades.
4. Datas por município: primeira competência com equipe 22 ou 46; primeira com qualquer equipe do programa; saídas e reentradas. Para interrupção, reportar com lacuna mínima de 1, 3, 6 e 12 meses, sem escolher.
5. Agrupamento de municípios (permitido desde a Portaria 963/2013). Dizer se o CNES permite saber quais municípios uma equipe atende além do município do estabelecimento. Se não permitir, dizer que fonte permitiria (portarias de habilitação, plano de atenção domiciliar) e quanto custa. Não resolver sem me perguntar.
6. Descritivo por porte, sem regressão: número de municípios com equipe 22 ou 46 por faixa de população do Censo 2010 (até 20 mil, 20 a 40 mil, 40 a 100 mil, acima de 100 mil) em 12/2011, 12/2012, 12/2013 e 12/2016. Serve para ver se a norma de cada período foi obedecida. Não estimar salto no limiar.
7. SAMU e UPA: só dizer como se identificam no CNES e desde quando; não construir série.

Validação. Antes de calcular qualquer comparação, proponha a tolerância e espere a minha resposta. Depois compare com:

* a planilha de 2026 em references\ (totais por tipo e lista de municípios);
* o anexo da Portaria 825/2016 (equipes por município);
* Souza et al. 2026: 1.346 equipes de atenção e 794 de apoio em 985 municípios em 2025;
* o estudo de 2019: número de municípios com o programa em 2011, 2012 e 2013 (confira os números no texto; no trecho que vi, 90 em 2012);
* Cavalcante 2021: 298 municípios que implantaram e 19 que interromperam, 2011–2019 (confira a definição dela antes de comparar);
* a tese de Albuquerque (2025), se ela publicar contagem de tratados por ano.

O que muda o projeto nesta etapa. Se aparecer, pare e diga diretamente:

* o cadastro não registra as equipes de forma utilizável em parte relevante do período (código ausente, defasagem longa entre habilitação e cadastro, quebras de série);
* a adoção se concentra em poucos anos, sem variação escalonada suficiente, ou quase não restam municípios comparáveis nunca tratados ou ainda não tratados;
* o agrupamento torna a exposição municipal imensurável para os municípios de 20 a 40 mil habitantes;
* divergência com as fontes oficiais acima da tolerância combinada, sem explicação.

---
ENTREGA

* passo2_adocao_cnes.md: fonte e leiaute; tabela do piloto; tabela de coortes por ano (municípios que entram, acumulado, saídas, reentradas, nunca tratados no total e entre os de 20 mil habitantes ou mais); série mensal de equipes por tipo; tabela por porte do item 6; tabela de validação com a tolerância; problemas de qualidade; resposta sobre agrupamento; o que ficou incerto.
* Painel em arquivo (Parquet ou CSV) e scripts em R numerados, reproduzíveis do zero.
* Lista do que esta etapa permite fixar da seção 10 da etapa 1, com opções, prós e contras. Sem fixar.
* Texto denso, sem introduções, siglas por extenso na primeira ocorrência, números no padrão brasileiro.

---
LIMITES

* Sem dados de internação, gasto ou mortalidade. Sem estimativa de efeito. Sem escolha de desenho, de grupo de comparação ou de definição de tratamento.
* Antes de baixar, diga o volume estimado, o destino e o tempo, e espere o meu de acordo. Dados brutos fora do controle de versão.
* Não invente nome de variável, código ou caminho: confirme no leiaute ou no próprio arquivo e diga onde confirmou.
* Rigor proporcional: antes de abrir verificação fora da lista, diga o que ela pode mudar e quanto custa.
* R com tidyverse, pipe nativo, comentários em inglês, paralelismo explícito no download e na leitura.
* Não altere etapa1_verificacoes.md nem passo1_buscas.md.
* Ao terminar, pare e pergunte se a etapa de fixação das definições (seção 10 da etapa 1) começa.

---
NOTAS OPERACIONAIS

* Ambiente: máquina local com R. No aplicativo de conversa, os terminais não alcançaram o FTP do DATASUS e a cópia de arquivo para o computador foi negada na sessão de 12/12/2026.
* Na planilha de 2026 o município vem por nome; o cruzamento com o CNES exige código do IBGE e cuidado com homônimos e grafias.
* A regra de população mudou três vezes (100 mil em 2011, 40 mil em 07/2012, 20 mil em 05/2013); as datas exatas estão na seção 3 da etapa 1.
