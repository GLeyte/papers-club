# Roadmap unificado: dos fundamentos de Knowledge Graphs ao KG das documentações de tabelas

Este roadmap junta os dois documentos de referência. Do primeiro vêm a premissa de que a fonte é o Markdown do repositório, o parser determinístico como base, o GitHub Actions com OIDC, o Neo4j local para aprender e o "clone público" como projeto menor. Do segundo vêm o contrato de dados com validação antes da carga, a política de IDs, o cruzamento com o Glue, a gestão de custos e o uso planejado do free trial do Neptune.

Há duas mudanças em relação aos originais, ambas pensando na sua carreira. A fase de fundamentos ficou mais longa e inclui os padrões W3C (RDF, SPARQL, OWL, SHACL, SKOS, PROV-O) como competência real, e não apenas como leitura. O primeiro roadmap tratava SPARQL como opcional. E o projeto menor foi pensado como peça de portfólio pública, porque o projeto final, sendo interno, você não vai poder mostrar fora da empresa.

---

## 1. Princípios que guiam o roadmap

**Teoria antes de ferramenta.** Bancos e bibliotecas mudam a cada dois anos. RDF, OWL, SHACL e a distinção entre ontologia e instâncias continuam valendo há mais de uma década. Quem entende os dois modelos de grafo (RDF e property graph) consegue trabalhar com Neo4j, Neptune, GraphDB ou Stardog, e sabe explicar *por que* escolheu um deles. É isso que diferencia um engenheiro de KG de alguém que só sabe usar um banco de grafos.

**Parser primeiro, LLM só onde precisa.** Como as documentações são padronizadas e estão em Markdown, entre 70% e 80% do grafo sai de um parser determinístico, que é barato, auditável e não alucina. O LLM fica restrito à seção de funcionalidade de negócio.

**O contrato vem antes dos dados.** Uma ontologia explícita, com shapes de validação e política de IDs, impede que o LLM invente rótulos e que surjam nós duplicados. O Neptune não tem reasoner nem SHACL nativo, então a validação acontece no pipeline, antes da carga.

**Aprender de graça e gastar AWS só quando fizer diferença.** Tudo o que roda localmente vem antes de provisionar o Neptune. Os 30 dias de free trial ficam reservados para a transição e o início do projeto final.

**Dados internos só no projeto final.** Até a Etapa 5, o trabalho usa dados públicos. A única exceção é desenhar à mão algumas documentações reais, sem passá-las por nenhuma ferramenta externa.

---

## 2. Visão geral

| Fase | Etapa | Duração | Onde roda | Custo AWS | Marco |
|---|---|---|---|---|---|
| Preparação | 0. Guarda-corpos e inventário | 1 sem. (em paralelo com a 1) | Reuniões e console | Zero | Respostas de segurança/cloud e inventário das docs |
| Fundamentação | 1. Fundamentos de KG | 2–3 sem. | Local e cursos | Zero | Glossário, comparação RDF × LPG, grafo desenhado |
| Fundamentação | 2. Web Semântica e padrões W3C | 3–4 sem. | Local (rdflib, Fuseki, Protégé) | Zero | Repositório de estudos com Turtle, SPARQL e SHACL |
| Fundamentação | 3. Property graphs e openCypher portável | 2 sem. | Neo4j em Docker | Zero | Mesmas perguntas respondidas em SPARQL e Cypher |
| Modelagem | 4. Ontologia e contrato do domínio | 3 sem. | Local | Zero | `ontologia.ttl`, `shapes.ttl`, `contrato_lpg.md`, competency questions |
| Consolidação | 5. Projeto menor: clone público | 5–6 sem. | Local + GitHub Pages pessoal | Zero | Repositório público de portfólio |
| Transição | 6. Stack AWS e portabilidade | 2 sem. | Neptune (início do trial) | Coberto pelo trial | Cluster via IaC e relatório de portabilidade |
| Projeto | 7. Projeto final | 8–10 sem. | Neptune + GitHub Actions + Bedrock | Trial → Serverless com agenda | MVP → camada semântica → API e chat |
| Contínuo | 8. Qualidade | Contínua | CI | Desprezível | Métricas por versão |
| **Total** | | **~25–30 semanas** | | | |

Com 8 a 10 horas por semana, são de 6 a 7 meses. Se precisar comprimir, as Etapas 2 e 3 podem ser encurtadas em uma semana cada. Mas, pelo objetivo de carreira, eu evitaria cortar a Etapa 2.

---

## 3. Etapa 0 — Preparação e guarda-corpos (1 semana, em paralelo com a Etapa 1)

O objetivo é remover cedo o que poderia travar ou encarecer o projeto lá na frente. Nada disso bloqueia as Etapas 1 a 5.

**Com a área de segurança e cloud, confirme:**
- se o Neptune já está aprovado ou em uso em alguma conta da empresa;
- qual provedor de LLM está liberado para documentação interna (idealmente o Bedrock, dentro da conta);
- qual é a classificação da informação dessas documentações. Elas são metadado, mas revelam onde há PII, regras de negócio e a arquitetura dos sistemas;
- se a conta ainda é elegível ao free trial do Neptune (contas corporativas podem já tê-lo consumido) e se é possível usar uma conta sandbox dedicada;
- se as SCPs da organização permitem public endpoint do Neptune em desenvolvimento;
- se a empresa já tem contrato com a Neo4j. Se tiver, o Enterprise self-hosted vira uma alternativa real ao Neptune.

**Inventário das fontes.** No repositório, separe de 20 a 30 documentações de um mesmo domínio. Para cada uma, registre se segue o template à risca, se o de-para é tabular ou em prosa, se o de-para é entre tabelas ou entre colunas, e se as tags vêm de uma lista controlada. Verifique também se já existe um catálogo com linhagem (SageMaker Catalog/DataZone, DataHub ou só o Glue Data Catalog). Se existir, o KG deve estender esse catálogo, e não competir com ele.

**Entregável:** planilha de inventário e respostas das perguntas acima.

---

## 4. Fase de fundamentação

### Etapa 1 — Fundamentos de Knowledge Graphs (2–3 semanas)

**Objetivo:** construir o vocabulário e o modelo mental. Isso inclui o que é um KG e o que ele resolve que um banco relacional ou um catálogo não resolvem; triplas e grafos dirigidos rotulados; property graphs; a diferença entre ontologia (esquema) e instâncias (dados); identidade de entidades; e a diferença entre os dois produtos Neptune (Database e Analytics).

**Estudar:**
- capítulos 1 a 3 do livro gratuito de Hogan et al. (https://kgbook.org/, versão arXiv em https://arxiv.org/abs/2003.02320);
- aulas iniciais do openHPI, *Knowledge Graphs – Foundations and Applications* (https://open.hpi.de/courses/knowledgegraphs2023);
- Guia de Web Semântica do Ceweb.br, como apoio em português (https://ceweb.br/guias/web-semantica/capitulo-1/);
- curso curto *Knowledge Graphs for RAG*, da DeepLearning.AI, para um primeiro contato com Cypher (https://www.deeplearning.ai/courses/knowledge-graphs-rag);
- curso gratuito *Amazon Neptune Getting Started*, no Skill Builder.

**Entregáveis:**
- glossário pessoal de termos, já num repositório Git de estudos que vai crescer ao longo das etapas;
- resumo de uma página comparando RDF com LPG e Neptune Database com Neptune Analytics;
- o grafo que 3 a 5 documentações reais gerariam, desenhado à mão ou numa ferramenta aprovada: a tabela, algumas colunas, os de-paras, as tags e 1 ou 2 conceitos de negócio;
- de 5 a 10 **competency questions** escritas com usuários reais. Por exemplo: "Quais tabelas alimentam a tabela X?", "Quais tabelas têm a tag PII?", "Onde o conceito Cliente aparece?" e "Se eu mudar a coluna Y, o que quebra downstream?".

### Etapa 2 — Web Semântica e padrões W3C (3–4 semanas)

Esta é a etapa que mais rende para a carreira. É ela que transforma "sei usar um banco de grafos" em "sei modelar conhecimento". Ontologia, validação por shapes, vocabulários controlados e proveniência são exatamente o que falta na maioria dos projetos de GraphRAG feitos às pressas.

**Estudar e praticar, nesta ordem:**
1. **RDF e Turtle:** RDF 1.1 Primer do W3C†. Escreva triplas à mão até a sintaxe ficar natural.
2. **SPARQL:** pratique no Wikidata Query Service†, que é público e tem dados reais. Depois, rode suas próprias consultas num Apache Jena Fuseki† local ou via `rdflib`† em Python.
3. **RDFS e OWL:** capítulos correspondentes do *Semantic Web for the Working Ontologist* (3ª ed.). Modele no Protégé (https://protege.stanford.edu/).
4. **SKOS:** para vocabulários controlados, que é o caso exato das suas tags (https://www.w3.org/TR/skos-reference/).
5. **PROV-O:** para derivação e proveniência, que é o caso exato do seu de-para (https://www.w3.org/TR/prov-o/).
6. **SHACL e pySHACL:** validação de grafos por shapes (https://www.w3.org/TR/shacl/ e https://github.com/RDFLib/pySHACL).
7. **Leitura de panorama:** DCAT 3 e RDB2RDF, só para saber que existem e quando usá-los.

**Exercício integrador:** pegue um subconjunto do Chinook (https://github.com/lerocha/chinook-database), que será reaproveitado no projeto menor. Modele-o em Turtle com uma pequena ontologia, carregue no Fuseki e responda a 10 perguntas em SPARQL. Escreva shapes SHACL que peguem erros propositais nos dados e monte um mini esquema SKOS de tags com hierarquia via `skos:broader`.

**Entregável:** repositório de estudos com ontologia, dados em Turtle, consultas SPARQL comentadas e shapes SHACL.

### Etapa 3 — Property graphs e openCypher portável (2 semanas)

**Objetivo:** dominar o modelo que o projeto final vai usar, sem se prender ao dialeto do Neo4j.

**Estudar:**
- GraphAcademy, *Cypher Fundamentals* (https://graphacademy.neo4j.com/);
- Neo4j Community rodando em Docker;
- ferramental Python: `python-frontmatter`, `markdown-it-py` ou `mistune` (parsing de Markdown), `pydantic` (validação) e o driver `neo4j`;
- **nesta etapa, e não depois:** as páginas da AWS sobre compatibilidade Neptune–Neo4j e conformidade openCypher.

> **Regra de ouro:** escreva só openCypher portável. Nada de APOC, `shortestPath()`, `allShortestPaths()`, `LOAD CSV`, `MANDATORY MATCH`, constraints de unicidade ou procedures do Neo4j. Use o ID canônico como identidade do nó desde o primeiro exercício.

**Exercício integrador:** carregue o mesmo subconjunto do Chinook da Etapa 2 como property graph no Neo4j e responda às mesmas 10 perguntas em Cypher. Depois, escreva uma nota curta comparando as duas experiências: o que ficou mais natural em cada modelo, onde a ontologia fez falta no LPG e onde o RDF ficou verboso. Essa nota é a evidência própria que vai justificar a escolha do modelo na Etapa 4, e é o tipo de argumento que se usa numa entrevista ou numa discussão de arquitetura.

---

## 5. Etapa 4 — Ontologia e contrato do domínio (3 semanas)

**Objetivo:** transformar o template de documentação numa ontologia pequena e explícita e num contrato que o pipeline possa verificar. É a etapa que mais evita retrabalho.

O contrato tem duas camadas. A ontologia em Turtle, versionada no Git, é o modelo conceitual (a parte "de carreira", alinhada a padrões). O `contrato_lpg.md` e os modelos Pydantic derivados dela são a tradução operacional para o property graph do Neptune. No Neptune Database não dá para consultar o mesmo dado em RDF e em openCypher, então a escolha recomendada é property graph com openCypher, que é o que o ecossistema de LLM/GraphRAG da AWS usa. O RDF fica como camada conceitual e de exportação.

### Mapeamento template → grafo

| Seção do template | Vira no grafo | Extração |
|---|---|---|
| Cabeçalho (nome, base, schema) | Nó `Tabela`; `(:Tabela)-[:PERTENCE_A]->(:BaseDeDados)-[:PERTENCE_A]->(:Sistema)`, com `Schema` intermediário se a origem tiver schemas | Parser |
| Descrição das colunas | Nós `Coluna` com `tipo` e `descricao`; `(:Tabela)-[:TEM_COLUNA]->(:Coluna)` | Parser |
| De-para | `(:Coluna)-[:DERIVA_DE {transformacao}]->(:Coluna)`, do destino para a origem, alinhado a `prov:wasDerivedFrom`. Aresta agregada `DERIVA_DE` entre tabelas com `origem='inferido'`. Se um destino tiver várias origens com lógica complexa, usa-se um nó `Mapeamento` | Parser (LLM só se o de-para estiver em prosa) |
| Tags | Nós `Tag` como `skos:Concept` num `skos:ConceptScheme`, normalizados contra a lista oficial; `(:Tabela)-[:TEM_TAG]->(:Tag)` | Parser + normalização |
| Funcionalidade de negócio | Texto no nó `Documento`/`Secao`; nós `ConceitoDeNegocio` e `RegraDeNegocio` ligados por `REPRESENTA` e `GOVERNA`, com trecho de evidência | Parser guarda o texto; LLM extrai conceitos e regras |
| Metadados do arquivo | Nó `Documento` com `caminho`, `commit_sha`, `hash` e `data_ultima_alteracao`; `(:Documento)-[:DESCREVE]->(:Tabela)` | Parser + git |
| Glue Data Catalog | Tipos reais e a marca `existe_no_catalogo` | API do Glue |

> **Decisão importante:** o de-para do template é entre tabelas ou entre colunas? Se for entre colunas, você tem linhagem fina, e a **análise de impacto** ("o que quebra se eu mudar isto?") passa a ser a funcionalidade principal do projeto.

### Política de IDs

O Neptune não tem constraints de unicidade. O `~id` determinístico é a única garantia contra duplicatas e o que torna a carga idempotente.

| Entidade | Formato do `~id` |
|---|---|
| Sistema | `sis:{sistema}` |
| BaseDeDados | `db:{sistema}.{base}` |
| Tabela | `tab:{base}.{schema}.{tabela}` (omita `schema` se a origem não tiver, como no Glue) |
| Coluna | `col:{base}.{schema}.{tabela}.{coluna}` |
| Tag | `tag:{tag_normalizada}` |
| ConceitoDeNegocio | `con:{conceito_normalizado}` |
| Documento | `doc:{caminho}` (hash e commit como propriedades) |
| Arestas | `{tipo}:{id_origem}->{id_destino}` |

O ID canônico vem sempre da documentação ou do Glue, nunca do LLM.

**Entregáveis:**
- `ontologia.ttl`, com cerca de 10 classes e 15 propriedades, abrindo sem erros no Protégé;
- `shapes.ttl`;
- `contrato_lpg.md`, com rótulos, propriedades e formato de cada `~id`;
- de 15 a 25 competency questions escritas em openCypher, com as 5 principais também em SPARQL.

---

## 6. Etapa 5 — Projeto menor: clone público do cenário real (5–6 semanas)

**Objetivo:** reproduzir o cenário real de ponta a ponta com dados públicos, para errar à vontade e sair com um repositório que você pode mostrar em qualquer lugar. Como os dados são públicos, qualquer provedor de LLM serve aqui.

1. **Mini data warehouse.** A partir do Chinook ou do Northwind (https://github.com/microsoft/sql-server-samples/tree/master/samples/databases/northwind-pubs), crie camadas de staging e de dimensões/fatos. Isso gera de-paras reais, inclusive entre colunas.
2. **Documentações no template da empresa.** Escreva de 10 a 15 documentações em Markdown com a mesma estrutura das reais: funcionalidade de negócio, de-para, colunas e tags. Inclua regras de negócio inventadas no texto (por exemplo, "uma fatura só é emitida se o cliente tiver e-mail") e, de propósito, dois documentos fora do padrão.
3. **Publicação.** Suba tudo num repositório pessoal com GitHub Pages (MkDocs ou Jekyll).
4. **Parser determinístico.** Lê o Markdown e devolve objetos Pydantic (`Tabela`, `Coluna`, `DePara`, `Tag`, `Documento`). Quando um documento não segue o template, o parser **falha de forma explícita**, com mensagem clara, e o documento vai para uma lista de "fora do padrão".
5. **Extração com LLM.** Só na seção de negócio, com saída estruturada restrita ao contrato. Compare três abordagens no mesmo texto: `LLMGraphTransformer` com `allowed_nodes`/`allowed_relationships`, `SchemaLLMPathExtractor` com `strict=True` e chamada direta com JSON schema (costuma ser a mais fácil de controlar). Toda aresta criada pelo LLM leva `fonte`, `trecho`, `modelo` e `confianca`. Guarde o hash de cada documento para nunca reprocessar o que não mudou. Rotule manualmente uma amostra de fatos e anote os erros típicos.
6. **Validação antes da carga.** pySHACL sobre um export RDF e consultas de violação em openCypher (coluna sem tabela, de-para apontando para coluna inexistente, tag fora do vocabulário).
7. **Carga idempotente.** `MERGE` por ID no Neo4j local. Gere também os CSVs `nodes_*.csv` e `edges_*.csv` no formato openCypher do bulk loader do Neptune, com IDs de aresta explícitos, para usar na Etapa 6.
8. **Consultas e CI.** Responda às competency questions e crie uma GitHub Action que reconstrói o grafo a cada push, processando só os arquivos alterados.
9. **Variante RDF.** Exporte o grafo para Turtle, carregue no Fuseki e responda a 5 perguntas em SPARQL. Com isso, o repositório demonstra os dois modelos.

**Entregável:** repositório público com ontologia, contrato, pipeline, de 10 a 15 consultas documentadas, relatório curto de qualidade (precisão do LLM, documentos rejeitados) e um README que explique as decisões de modelagem. Esse README é tão importante quanto o código, porque é ele que mostra que você sabe *por que* fez cada escolha.

---

## 7. Etapa 6 — Stack AWS e teste de portabilidade (2 semanas, início do free trial)

**Objetivo:** dominar o Neptune e provar que o que você construiu é portável antes de tocar em dados internos. Comece o trial só aqui. Ele dá 750 h de db.t4g.medium em 30 dias, o que cobre esta etapa e o começo do MVP.

1. **Guarda-corpos de custo:** alarme no AWS Budgets e tag `projeto=kg-docs` antes de criar qualquer recurso.
2. **Infraestrutura como código (CDK ou Terraform):** db.t4g.medium, instância única, sem réplicas. Duas configurações precisam estar no template desde o primeiro dia. A **criptografia em repouso** vem desligada, precisa ser ligada na criação e não pode ser ativada depois. A **autenticação IAM** também vem desligada. Teste o comando de destruição do ambiente antes de seguir.
3. **Acesso:** public endpoint com IAM auth, só em desenvolvimento e só se as SCPs e a segurança permitirem. Isso dispensa VPN, bastion e NAT Gateway. Rode o graph-notebook e o Graph Explorer na sua máquina, sem pagar pelo Neptune Workbench.
4. **Carga do projeto menor:** bulk loader a partir do S3, com `format=opencypher`, `userProvidedEdgeIds=TRUE` e `mode=AUTO`, usando um VPC endpoint de S3 do tipo gateway (gratuito). Pratique também a carga incremental com `MERGE` por `~id` e `UNWIND $rows` via cliente `neptunedata` do boto3, que é o método do projeto final.
5. **Portabilidade:** rode as mesmas consultas da Etapa 5 e registre tudo o que quebrou.
6. **Prática guiada:** workshop *Build Your First Graph Application with Amazon Neptune*.

**Entregáveis:** cluster via IaC, relatório de portabilidade Neo4j → Neptune e custo real anotado no Cost Explorer.

---

## 8. Etapa 7 — Projeto final (8–10 semanas)

### Arquitetura

```
[Repositório interno de docs (Markdown)]        [AWS Glue Data Catalog]
            │  merge na main                              │
            ▼                                             │
[GitHub Actions + OIDC → role temporária na AWS]          │
            │  só arquivos alterados (git diff + hash)    │
            ▼                                             │
[1. Parser do template] ──falhas──▶ relatório p/ time de documentação
            ▼                                             │
[2. Validação Pydantic + resolução de entidades] ◀────────┘ (tabela/coluna existe?)
            │   IDs canônicos; normalização de tags
            ▼
[3. Extração LLM via Bedrock] (só a seção de negócio; schema fixo; proveniência)
            ▼
[4. Validação contra o contrato] ──violações──▶ quarentena + fila de revisão
            ▼
[5. Carga idempotente no Neptune] (MERGE por ~id; IAM; KMS; TLS)
            ▼
[6. Consumo]
   ├─ Graph Explorer / notebooks
   ├─ API de impacto e linhagem (consultas parametrizadas)
   └─ Chat: Text-to-openCypher, role IAM somente leitura
```

Comece simples: um script rodando na GitHub Action resolve antes de existir Step Functions. Migre para Lambda e Step Functions só quando o volume ou a operação exigirem. Nunca use access keys fixas no CI, só OIDC.

### Três entregas incrementais, cada uma útil por conta própria

| Entrega | Duração | Conteúdo |
|---|---|---|
| 7.1 MVP determinístico | 3–4 sem. (começa dentro do trial) | Sem LLM. Estrutura, de-para, tags e cruzamento com o Glue. Já responde "o que alimenta o quê", "quais tabelas têm a tag X" e a análise de impacto. Gera o relatório de divergência: tabelas documentadas que não existem mais, colunas sem documentação e tipos divergentes |
| 7.2 Camada semântica | 2–3 sem. | Conceitos e regras de negócio extraídos pelo Bedrock (ou pelo provedor aprovado), com modelo menor, cache por hash e fila de revisão humana para baixa confiança e conceitos quase duplicados |
| 7.3 API e chat | 3 sem. | Perguntas frequentes (impacto, linhagem, tag, conceito) como templates parametrizados. Text-to-openCypher só para perguntas abertas, com o schema da ontologia no prompt, role somente leitura e validação da query gerada (`LIMIT`, timeout, proibição de mutações). Avaliação contra um conjunto fixo de perguntas |

**Depois do trial**, use o Neptune Serverless com mínimo de 1 NCU, máximo baixo e agenda de liga/desliga via EventBridge Scheduler + Lambda. O Serverless não escala a zero, e um cluster parado religa sozinho após 7 dias, então a parada precisa ser automatizada. Se o uso for contínuo e previsível, compare com uma db.t4g.medium on-demand.

**Em produção:** subnets privadas (sem public endpoint), políticas IAM separadas para leitura e escrita, KMS e TLS, logs de auditoria no CloudWatch e clusters distintos para dev e prod.

**Decisões adiadas de propósito:**
- **Busca vetorial:** só entra se perguntas como "qual tabela guarda informação sobre X?" não forem bem atendidas por conceitos e tags. Nesse caso, S3 Vectors vem antes do Neptune Analytics, que tem mínimo de cerca de US$ 0,48/h.
- **Bedrock Knowledge Bases GraphRAG:** no máximo como linha de base para comparação. O grafo que ele cria não segue a sua ontologia.
- **Extensão possível:** devolver as descrições validadas ao Glue Data Catalog, fechando o ciclo.

---

## 9. Etapa 8 — Qualidade (contínua)

| Métrica | Como medir |
|---|---|
| Conformidade ao template | % de documentos processados sem quarentena; os erros viram feedback para quem escreve a documentação |
| Cobertura | % de tabelas do Glue com documentação no grafo; % de colunas com descrição e conceito ligados |
| Integridade | De-paras para tabelas inexistentes, tags quase duplicadas ("financeiro" / "Financeiro" / "finanças"), nós órfãos |
| Precisão do LLM | Amostra de 50 a 100 fatos por versão, rotulados manualmente, por tipo de relação |
| Acurácia do chat | Acertos num conjunto fixo de 20 a 30 perguntas reais, no estilo do benchmark de Sequeda, Allemang e Jacob, rodado no CI a cada mudança de ontologia, prompt ou modelo |
| Custo | Custo mensal do Neptune e custo de tokens por documento, no Cost Explorer |

---

## 10. Armadilhas do Neptune e como contorná-las

| Armadilha | Como contornar |
|---|---|
| Sem constraints de unicidade | `~id` determinístico em nós e arestas; uma propriedade `id` comum não garante unicidade |
| Sem `shortestPath`, APOC, `LOAD CSV` e `MANDATORY MATCH`; `id()` retorna string | openCypher portável desde a Etapa 3; carga via código ou bulk loader; validar sempre no Neptune real |
| Caminhos de tamanho variável com filtros limitados | Materializar o fechamento transitivo de `DERIVA_DE` no ETL quando a análise de impacto exigir |
| Criptografia e IAM desligadas por padrão | Ambas no IaC desde a criação do cluster |
| `LOAD_DATA_DEADLOCK` no bulk loader | Evitar `parallelism` alto em cargas openCypher |
| Resultados não determinísticos | Não misturar escritas em Gremlin e openCypher no mesmo grafo |
| Recursos esquecidos ligados | IaC com destruição testada, tag de custo, alarme de billing e agenda de parada |

Os preços de Serverless e de instâncias citados nos documentos de referência vêm de fontes de terceiros. Confirme-os no AWS Pricing Calculator antes de apresentar qualquer estimativa.

---

## 11. Trilha contínua de leitura (para a carreira)

Reserve cerca de uma hora por semana, do início ao fim, para leituras que vão além do projeto. Uma sugestão de ordem:

- capítulos 4 e 5 do kgbook (conhecimento dedutivo e indutivo: raciocínio e embeddings de grafos), depois que terminar a Etapa 2;
- Pan et al., *Unifying LLMs and Knowledge Graphs* (https://arxiv.org/abs/2306.08302);
- Edge et al., *GraphRAG* (https://arxiv.org/abs/2404.16130);
- Sequeda, Allemang & Jacob, sobre KGs e acurácia de LLMs (https://arxiv.org/abs/2311.07509), e *Ontologies to the Rescue!* (https://arxiv.org/html/2405.11706v1). Os dois sustentam, com dados, o argumento central deste projeto;
- seminário Stanford CS520 (https://web.stanford.edu/class/cs520);
- *Dados Abertos Conectados*, de Isotani & Bittencourt, em português (https://ceweb.br/publicacao/livro-dados-abertos/);
- modelos de metadados e linhagem do DataHub, para ver como catálogos maduros resolvem o mesmo problema.

Depois do projeto, os aprofundamentos naturais são resolução de entidades, raciocínio sobre ontologias (o blog da AWS sobre RDFox + Neptune é um bom ponto de partida) e embeddings de grafos.

---

## 12. Primeira semana

1. Marcar a conversa com segurança e cloud usando as perguntas da Etapa 0.
2. Separar de 20 a 30 documentações reais e preencher o inventário.
3. Criar o repositório de estudos e começar o glossário.
4. Ler o capítulo 1 do kgbook e iniciar o curso do openHPI.
5. Escrever as primeiras 5 competency questions junto com alguém que usa essas tabelas no dia a dia. Elas vão guiar toda a modelagem da Etapa 4.

Os recursos marcados com † não constavam nos documentos de referência. São páginas e ferramentas conhecidas, mas vale uma conferência rápida dos links.
