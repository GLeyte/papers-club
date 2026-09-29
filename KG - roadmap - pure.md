# Relatório: Roadmap de Knowledge Graph para a documentação de tabelas na AWS

**Data:** 28 de setembro de 2026
**Base:** "KG - roadmap.md" (versão Amazon Neptune) e "KG - roadmap - pure.md" (versão agnóstica), adaptados ao cenário de documentação padronizada de tabelas.

---

## 1. Resumo executivo

Este relatório propõe um caminho de aprendizado e construção de um Knowledge Graph (KG) que organiza a documentação das tabelas da empresa. O percurso vai dos fundamentos teóricos até um sistema em produção na AWS e leva cerca de 19 a 27 semanas em tempo parcial (8 a 10 horas por semana).

A decisão central vem do fato de a documentação ser padronizada. Tabelas, colunas, de-para e tags podem ser extraídos por um parser determinístico, que é barato, auditável e não alucina. O LLM (Amazon Bedrock) fica restrito à seção de explicação de negócio, que é texto livre e da qual se extraem conceitos e regras.

O grafo fica no Amazon Neptune Database, modelado como property graph e consultado em openCypher. Uma ontologia em Turtle, versionada no Git, funciona como contrato. A validação acontece antes da carga, porque o Neptune não oferece SHACL nativo nem reasoner.

A ordem das etapas foi pensada para gastar pouco. Tudo o que pode rodar localmente vem antes de provisionar o Neptune. Os 30 dias do free trial ficam reservados para o período mais prático (configuração da stack e projeto menor). Depois disso, o projeto passa para o modo Serverless com uma agenda de liga/desliga.

## 2. Contexto e premissas

As documentações descrevem tabelas hospedadas na AWS e seguem um formato padronizado, com as seguintes seções:

- explicação da funcionalidade de negócio;
- de-para entre tabelas e colunas;
- descrição das colunas;
- tags;
- outros metadados.

O trabalho acontece em uma conta AWS corporativa. Há acesso a recursos para testes, mas com restrição de custo.

Três pontos ainda estão em aberto e afetam o desenho do parser e da carga:

- o formato e a localização das documentações (Markdown no Git, Word, Confluence ou S3);
- se o de-para é tabular ou escrito em prosa;
- o volume aproximado de tabelas documentadas.

Este relatório assume um volume de centenas a poucos milhares de tabelas.

## 3. Decisões de arquitetura

| Decisão | Escolha | Justificativa |
|---|---|---|
| Modelo de grafo | Property graph com openCypher no Neptune Database | O ecossistema LLM/GraphRAG da AWS (LangChain, LlamaIndex, GraphRAG Toolkit) trabalha com openCypher. A curva de aprendizado é menor para quem vem de SQL, e o caminho até o Neptune Analytics é direto. No Neptune Database não é possível consultar o mesmo dado em RDF e em openCypher. |
| Ontologia | Turtle + shapes SHACL como contrato externo | O Neptune não tem reasoner OWL nem SHACL nativo. O contrato gera os modelos de validação (Pydantic) e as regras de qualidade. |
| Extração | Parser primeiro; LLM só na seção de negócio | Usar LLM no que já é estruturado custa mais e é menos confiável. |
| Fonte de verdade técnica | AWS Glue Data Catalog | Traz tipos e colunas reais. A comparação com a documentação revela divergências. |
| Identidade | `~id` determinístico em nós e arestas | É a única restrição de unicidade disponível no Neptune. Viabiliza cargas idempotentes. |
| Capacidade | Free trial (db.t4g.medium) → Serverless com agenda de liga/desliga | O Serverless não escala a zero. O maior risco de custo é deixar recursos ociosos ligados. |
| Acesso em desenvolvimento | Public endpoint + IAM auth | Dispensa VPN, bastion e NAT Gateway. Recurso disponível desde a engine 1.4.6.0, sem custo adicional. |
| Busca vetorial | Adiada. Se for necessária, S3 Vectors antes do Neptune Analytics | O Analytics tem mínimo de US$ 0,48/h (cerca de US$ 350/mês ligado). |
| Alternativa RDF | Reservada | Só entra se a organização exigir publicação em DCAT/SKOS ou federação SPARQL. |

## 4. Cronograma

| Etapa | Duração | Onde roda | Custo AWS | Marco |
|---|---|---|---|---|
| 0. Preparação e guarda-corpos | 1 sem. (em paralelo com A) | Console e reuniões | Zero | Inventário de fontes e alarme de billing |
| A. Fundamentos | 2–3 sem. | Local e cursos | Zero | Glossário e grafo desenhado a partir de documentações reais |
| B. Modelagem e contrato | 3–4 sem. | Local (Protégé, Git) | Zero | `ontologia.ttl`, `shapes.ttl`, `contrato_lpg.md`, competency questions |
| C. Extração local | 3 sem. | Laptop + Bedrock | Só tokens | Extratores idempotentes e CSVs no formato openCypher |
| D. Stack AWS | 1–2 sem. | Neptune (trial) | Coberto pelo trial | Cluster via IaC e primeiras consultas |
| E. Projeto menor | 3 sem. | Neptune (trial) | Coberto pelo trial | KG com 20–30 tabelas, relatório de divergência e de custo |
| F. Projeto final | 6–9 sem. | Arquitetura serverless | Neptune Serverless com agenda | Pipeline incremental, API de impacto e chat |
| G. Qualidade | Contínua | CI | Desprezível | Métricas por versão |
| **Total** | **~19–27 semanas** | | | |

## 5. Etapas detalhadas

### Etapa 0: Preparação e guarda-corpos de custo (1 semana)

**Objetivo:** remover, antes de começar, os bloqueios que poderiam travar ou encarecer o projeto.

**Com o time de cloud, confirme:**
- se a conta ainda é elegível ao free trial do Neptune (contas corporativas podem já tê-lo consumido);
- se é possível usar uma conta sandbox dedicada;
- se as políticas da organização (SCPs) permitem public endpoints do Neptune;
- se o acesso aos modelos do Bedrock está habilitado na região.

**Configure no primeiro dia:**
- um alarme no AWS Budgets;
- a tag de custo `projeto=kg-docs`.

**Faça o inventário das fontes:** separe de 20 a 30 documentações reais de um mesmo domínio e registre onde ficam, em que formato estão, se o de-para é tabular e se as tags seguem uma lista controlada.

**Verifique catálogos existentes:** SageMaker Catalog/DataZone, DataHub ou apenas o Glue Data Catalog. Se já houver um catálogo com linhagem, o KG deve estendê-lo, e não competir com ele.

**Entregável:** planilha de inventário com as respostas acima.
**Custo:** zero.

### Etapa A: Fundamentos (2–3 semanas)

**Objetivo:** entender os conceitos que sustentam o resto do projeto:
- o que é um KG;
- triplas, grafos dirigidos rotulados e grafos de propriedades;
- a diferença entre ontologia e dados;
- as diferenças entre RDF e LPG;
- a diferença entre os dois produtos Neptune (Database e Analytics).

**Atividades:**
- ler os capítulos 1 a 3 do livro gratuito de Hogan et al.;
- assistir às aulas iniciais do openHPI;
- consultar o Guia de Web Semântica do Ceweb.br como apoio em português;
- fazer o curso gratuito de introdução ao Neptune no Skill Builder;
- aprender o básico de Cypher no curso curto da DeepLearning.AI, que fornece o ambiente. O conteúdo se transfere quase todo para o openCypher do Neptune.

**Entregáveis:**
- glossário de termos;
- resumo de uma página comparando RDF com LPG e Neptune Database com Neptune Analytics;
- grafo desenhado à mão a partir de 3 a 5 documentações reais, com tabelas, colunas, de-para, tags e alguns conceitos de negócio.

**Custo:** zero.

### Etapa B: Modelagem e contrato (3–4 semanas)

**Objetivo:** definir o contrato do grafo. É a etapa que mais evita retrabalho, porque impede que o LLM invente rótulos e que surjam duplicatas.

**Atividades:**
- estudar RDFS e OWL em *Semantic Web for the Working Ontologist*;
- modelar a ontologia no Protégé;
- usar SKOS para tags e conceitos de negócio;
- usar PROV-O para alinhar o de-para à noção de derivação (`prov:wasDerivedFrom`);
- mapear cada seção da documentação para elementos do grafo (seção 6.1);
- definir a política de IDs (seção 6.2);
- escrever as competency questions em openCypher (seção 6.3).

**Entregáveis:**
- `ontologia.ttl`, com cerca de 10 classes e 15 propriedades;
- `shapes.ttl`;
- `contrato_lpg.md`, com rótulos, propriedades e formato de cada `~id`;
- de 15 a 25 competency questions.

**Custo:** zero.

### Etapa C: Extração local (3 semanas)

**Objetivo:** transformar as documentações em arquivos prontos para carga, sem nenhum banco provisionado.

**Atividades:**
1. **Parser.** Converte cada documentação em um JSON intermediário, validado por modelos Pydantic derivados do contrato. Documentações que não passam na validação vão para uma lista de "fora do padrão", que por si só já é um produto útil para a governança.
2. **Extração com LLM.** Só na seção de negócio: Bedrock com saída estruturada, restrita aos tipos do contrato. Cada fato extraído guarda fonte, trecho de evidência, modelo e confiança.
3. **Controle de custo do Bedrock.** Usar um modelo menor para extração e guardar o hash de cada documento para nunca reprocessar o que não mudou.
4. **Cruzamento com o Glue.** Ler o Glue Data Catalog (`GetTables`) e comparar com as documentações.
5. **Geração dos CSVs.** Arquivos `nodes_*.csv` e `edges_*.csv` no formato openCypher do bulk loader, com IDs de aresta explícitos.

**Entregáveis:**
- extratores idempotentes;
- CSVs gerados;
- amostra de 50 fatos extraídos pelo LLM, rotulados manualmente, para medir precisão.

**Custo:** apenas tokens do Bedrock, em volume baixo.

### Etapa D: Stack AWS (1–2 semanas, início do free trial)

**Objetivo:** provisionar e dominar o ambiente Neptune.

**Atividades:**
1. **Infraestrutura como código.** Criar o cluster com CDK ou Terraform desde o primeiro dia: db.t4g.medium no trial, instância única, sem réplicas. Testar o comando de destruição do ambiente antes de seguir.
2. **Acesso.** Habilitar IAM auth e o public endpoint, apenas em desenvolvimento.
3. **Ferramentas locais.** Rodar o graph-notebook e o Graph Explorer na própria máquina, conectados ao public endpoint. O Neptune Workbench é uma instância de notebook cobrada à parte e pode ser dispensado.
4. **Prática.** Fazer o workshop "Build Your First Graph Application with Amazon Neptune".

**Entregáveis:**
- cluster provisionado via IaC;
- consultas `%%oc` funcionando;
- alarme de billing ativo.

**Custo:** coberto pelo trial (750 h de db.t4g.medium em 30 dias).

### Etapa E: Projeto menor (3 semanas, ainda no trial)

**Objetivo:** construir um KG completo em pequena escala e consolidar o aprendizado.

**Base de dados:** as 20 a 30 documentações reais do inventário. Se houver restrição de confidencialidade, uma alternativa é escrever documentações no padrão da empresa para o Northwind ou o Chinook.

**Atividades:**
1. **Carga em lote.** Subir os CSVs no S3 e executar o bulk loader com `format=opencypher`, `userProvidedEdgeIds=TRUE` e `mode=AUTO`. O loader exige um VPC endpoint de S3 do tipo gateway, que não tem custo.
2. **Carga incremental.** Praticar também a carga via `MERGE` por `~id` com `UNWIND $rows`, usando o cliente `neptunedata` do boto3. É o método que será usado no incremental do projeto final.
3. **Consultas.** Responder às competency questions e visualizar os resultados no Graph Explorer.
4. **Validação.** Duas frentes complementares:
   - consultas de violação em openCypher, como coluna sem tabela, de-para apontando para coluna inexistente ou tag fora do vocabulário;
   - pySHACL sobre um export do subgrafo.
5. **Relatórios.** Produzir o relatório de divergência entre documentação e Glue e registrar o custo real no Cost Explorer.

**Variante opcional (1 semana):** carregar o mesmo conteúdo como RDF e responder às mesmas perguntas em SPARQL. É a forma mais barata de confirmar a escolha do modelo com evidência própria.

**Entregáveis:**
- KG navegável;
- 15 perguntas respondidas;
- relatório de divergência;
- relatório de custo.

**Custo:** coberto pelo trial.

### Etapa F: Projeto final (6–9 semanas)

**Objetivo:** colocar em produção um pipeline incremental, uma API de impacto e linhagem e um chat sobre o KG. A arquitetura está na seção 7.

**Princípios:**
- **Começar simples.** Um script agendado resolve antes de existir Step Functions.
- **Perguntas frequentes em templates.** As consultas de impacto e de-para usam templates parametrizados. O Text-to-openCypher fica para as perguntas abertas, sempre com role IAM somente de leitura e validação da query gerada (`LIMIT`, timeout, proibição de mutações).
- **Busca vetorial só com necessidade comprovada.** Ela entra apenas se perguntas do tipo "qual tabela guarda informação sobre X?" não forem bem atendidas por conceitos e tags. Nesse caso, a opção mais barata é guardar embeddings das descrições no S3 Vectors, suportado pelo GraphRAG Toolkit. O Neptune Analytics só se justifica quando é preciso combinar vetor e grafo na mesma consulta ou usar algoritmos de grafo.
- **Evitar o Bedrock Knowledge Bases GraphRAG neste caso.** O grafo que ele cria não segue a ontologia e depende do Analytics.
- **Fechar o ciclo (extensão possível).** As descrições validadas no KG podem ser devolvidas ao Glue Data Catalog.

**Entregáveis:**
- pipeline incremental em produção;
- API de impacto e linhagem;
- chat com Text-to-openCypher;
- documentação operacional.

**Custo:** Neptune Serverless com agenda de liga/desliga (seção 8). Lambda, Step Functions, API Gateway e S3 têm custo irrisório nesse volume.

### Etapa G: Qualidade (contínua)

**Objetivo:** medir continuamente se o grafo e o chat melhoram ou pioram a cada mudança.

**Atividades:**
- manter um conjunto fixo de 20 a 30 perguntas reais com resposta esperada, no estilo do benchmark de Sequeda, Allemang e Jacob;
- executar esse conjunto no CI a cada mudança de ontologia, prompt ou modelo;
- acompanhar as métricas da seção 10.

**Custo:** desprezível.

## 6. Modelo de dados

### 6.1 Mapeamento da documentação para o grafo

| Seção da documentação | Elemento no grafo | Método de extração |
|---|---|---|
| Identificação da tabela | Nó `Tabela`, ligado por `PERTENCE_A` a `BaseDeDados`, que por sua vez pertence a `Sistema` | Parser |
| Funcionalidade de negócio | O texto vira propriedade da `Tabela`. Os nós `ConceitoDeNegocio` e `RegraDeNegocio` são ligados por `REPRESENTA` e `GOVERNA`, com trecho de evidência | Parser guarda o texto; Bedrock extrai conceitos e regras |
| De-para | Aresta `DERIVA_DE` (da coluna de destino para a de origem) com a propriedade `transformacao`, mais uma aresta agregada entre tabelas. Se um destino tiver várias origens com lógica complexa, usa-se um nó `Mapeamento` | Parser, se tabular; LLM só se estiver em prosa |
| Descrição das colunas | Nós `Coluna` com tipo e descrição, ligados por `TEM_COLUNA` | Parser |
| Tags | Nós `Tag` ligados por `TEM_TAG`, organizados como vocabulário controlado em SKOS | Parser + normalização contra a lista oficial |
| O próprio documento | Nó `Documento` (caminho, hash, versão, data) ligado por `DESCREVE` à `Tabela` | Parser |
| Glue Data Catalog | Propriedades técnicas reais e a marca `existe_no_catalogo` | Leitura via API |

Tags são modeladas como nós, e não como propriedades, porque o grafo será navegado e filtrado por elas. Toda aresta inferida no ETL recebe `origem='inferido'`, e toda aresta extraída por LLM recebe `fonte` e `confianca`.

### 6.2 Política de IDs

| Entidade | Formato do `~id` |
|---|---|
| Sistema | `sis:{sistema}` |
| BaseDeDados | `db:{sistema}.{base}` |
| Tabela | `tab:{base}.{tabela}` |
| Coluna | `col:{base}.{tabela}.{coluna}` |
| Tag | `tag:{tag_normalizada}` |
| ConceitoDeNegocio | `con:{conceito_normalizado}` |
| Documento | `doc:{caminho}` (hash como propriedade) |
| Arestas | `{tipo}:{id_origem}->{id_destino}` |

A ID canônica vem sempre da documentação ou do Glue, nunca do LLM.

### 6.3 Competency questions (exemplos)

| Pergunta | Uso |
|---|---|
| Quais tabelas têm a tag X? | Descoberta |
| De quais colunas de origem deriva a coluna Y? | Linhagem |
| Se eu alterar a coluna Z, quais tabelas downstream são afetadas? | Análise de impacto |
| Quais tabelas tratam do conceito "contrato"? | Busca semântica |
| Quais colunas documentadas não existem no Glue? | Qualidade da documentação |
| Quais tabelas do Glue não têm documentação? | Cobertura |
| Quais regras de negócio governam a tabela W, e de que documento vieram? | Governança e proveniência |

## 7. Arquitetura do projeto final

```
Documentações (S3/Git/Confluence) + Glue Data Catalog
   │ (evento de alteração no S3 via EventBridge)
   ▼
Step Functions
   ├─ Lambda: parser + hash (pula documentos inalterados)
   ├─ Lambda: Bedrock apenas na seção de negócio (saída estruturada)
   ├─ Lambda: resolução de entidades (conceitos/tags duplicados → fila de revisão humana)
   ├─ Lambda: validação contra o contrato → falhas para S3 quarantine/ + SNS
   └─ Carga: MERGE por ~id (incremental) ou bulk loader (recargas completas)
   ▼
Neptune Database Serverless (openCypher, IAM auth, KMS, subnets privadas em produção)
   ▼
API Gateway
   ├─ Lambda: consultas parametrizadas (impacto, linhagem, tag, conceito)
   └─ Lambda chat: Bedrock + Text-to-openCypher, role IAM somente leitura,
      validação da query gerada
```

**Segurança:**
- public endpoint apenas em desenvolvimento;
- em produção, Neptune em subnets privadas;
- políticas IAM separadas para leitura e escrita;
- criptografia KMS em repouso e TLS em trânsito.

**Observabilidade:**
- métricas do Neptune no CloudWatch;
- X-Ray nas Lambdas;
- taxa de rejeição do contrato;
- custo de tokens do Bedrock por documento.

**CI/CD:** IaC para todo o ambiente e testes de contrato sobre fixtures a cada mudança na ontologia ou nos prompts.

## 8. Gestão de custos

| Recurso | Custo de referência | Estratégia |
|---|---|---|
| Neptune (free trial) | 750 h de db.t3.medium ou db.t4g.medium em 30 dias | Ativar só na Etapa D e concentrar D e E nessa janela |
| Neptune Serverless | ~US$ 0,1098/NCU-hora; 1 NCU ligado 24×7 ≈ US$ 80/mês (preço de terceiros, conferir na calculadora oficial) | Mínimo de 1 NCU e máximo baixo, com o cluster parado fora do horário de uso. Ligado ~170 h/mês, a computação fica perto de US$ 19 |
| Cluster parado | Apenas armazenamento e backup | O cluster religa sozinho após 7 dias. Automatizar a nova parada com EventBridge Scheduler + Lambda |
| db.t4g.medium on-demand | ~US$ 0,093/h (≈ US$ 68/mês), fonte de terceiros | Alternativa ao Serverless para uso contínuo e previsível |
| Neptune Analytics | US$ 0,03 por m-NCU-hora; mínimo de 16 m-NCU = US$ 0,48/h; parado paga 10% | Só no projeto final e com caso real; parar sempre após o uso |
| Neptune Workbench | Instância de notebook cobrada à parte | Rodar graph-notebook e Graph Explorer localmente |
| Rede | NAT Gateway e endpoints de interface são cobrados por hora; tráfego entre AZs também | Public endpoint em dev; endpoint gateway de S3 (gratuito); uma única AZ em dev |
| Bedrock | Por token | LLM apenas na seção de negócio, modelo menor e cache por hash |
| Lambda, Step Functions, API Gateway, S3 | Irrisório nesse volume | Nenhuma ação necessária |

O maior risco de custo não é o volume de dados, e sim esquecer recursos ligados. IaC com destruição testada, tags de custo e alarme de billing cobrem quase todos os casos. Os preços de Serverless e de instâncias vêm de fontes de terceiros citadas nos documentos de referência e devem ser confirmados no AWS Pricing Calculator.

## 9. Riscos e mitigações

| Risco | Mitigação |
|---|---|
| Nós duplicados por falta de constraints | `~id` determinístico em tudo. Uma propriedade `id` comum não garante unicidade |
| LLM inventando rótulos ou schema | Saída estruturada restrita ao contrato; LLM limitado à seção de negócio |
| Documentação desatualizada contaminando o KG | Cruzamento com o Glue e relatório de divergência como produto |
| Carga com falha impossível de retomar | IDs de aresta explícitos no bulk loader (`userProvidedEdgeIds=TRUE`) |
| `LOAD_DATA_DEADLOCK` no bulk loader | Evitar `parallelism` alto em cargas openCypher |
| Resultados não determinísticos | Não misturar escritas em Gremlin e openCypher no mesmo grafo |
| Consultas de linhagem limitadas | Caminhos de tamanho variável só aceitam filtros de igualdade com constantes; materializar o fechamento transitivo de `DERIVA_DE` no ETL quando necessário |
| Chat gerando mutações | Role IAM somente leitura e validação da query gerada |
| Timeout ao conectar de fora da VPC | Public endpoint em dev; em produção, executar dentro da VPC |
| Divergências entre Cypher do Neo4j e openCypher do Neptune | Não há APOC, `id()` retorna string e não há `MANDATORY MATCH`; validar sempre no Neptune real |
| Um grafo por cluster | Separar dev e prod em clusters distintos |

## 10. Métricas de sucesso

| Métrica | Como medir |
|---|---|
| Precisão da extração por LLM | Amostra de 50 a 100 fatos rotulados manualmente, por tipo de relação |
| Cobertura | Percentual de tabelas do Glue com documentação; percentual de colunas com descrição e conceito ligados |
| Conformidade das documentações | Percentual de documentos aprovados pelo parser sem quarentena |
| Consistência | Número de violações do contrato, nós órfãos e duplicatas após a resolução de entidades |
| Acurácia do chat | Acertos no conjunto fixo de 20 a 30 perguntas, medidos a cada versão |
| Custo | Custo mensal do Neptune e custo de tokens por documento, acompanhados no Cost Explorer |

## 11. Recursos por etapa

Os links abaixo vêm dos documentos de referência, exceto os marcados com †. Esses são páginas oficiais conhecidas que não constavam nos arquivos e merecem conferência rápida.

### Etapa 0: Preparação

| Recurso | Tipo | Link |
|---|---|---|
| Amazon Neptune Pricing | Preços oficiais | https://aws.amazon.com/neptune/pricing/ |
| AWS Pricing Calculator † | Estimativa de custo | https://calculator.aws/ |
| AWS Budgets † | Alarme de custo | https://aws.amazon.com/aws-cost-management/aws-budgets/ |
| DataHub: modelo de metadados | Referência de catálogo | https://docs.datahub.com/docs/metadata-modeling/metadata-model |
| DataHub: linhagem | Referência de catálogo | https://docs.datahub.com/docs/features/feature-guides/lineage |
| SageMaker Catalog: linhagem via API | Documentação AWS | https://docs.aws.amazon.com/sagemaker-unified-studio/latest/userguide/datazone-data-lineage-apis.html |

### Etapa A: Fundamentos

| Recurso | Tipo | Link |
|---|---|---|
| *Knowledge Graphs* (Hogan et al.), livro gratuito | Livro | https://kgbook.org/ |
| Hogan et al., versão arXiv | Artigo | https://arxiv.org/abs/2003.02320 |
| Exemplos do livro | Código | https://github.com/Knowledge-Graphs-Book/examples |
| openHPI: Knowledge Graphs – Foundations and Applications | Curso gratuito | https://open.hpi.de/courses/knowledgegraphs2023 |
| Guia de Web Semântica (Ceweb.br) | Guia em português | https://ceweb.br/guias/web-semantica/capitulo-1/ |
| *Dados Abertos Conectados* (Isotani & Bittencourt) | Livro gratuito em português | https://ceweb.br/publicacao/livro-dados-abertos/ |
| DeepLearning.AI: Knowledge Graphs for RAG | Curso curto | https://www.deeplearning.ai/courses/knowledge-graphs-rag |
| Skill Builder: Amazon Neptune Getting Started | Curso gratuito AWS | https://skillbuilder.aws/learn/32ZQME32AH/amazon-neptune-getting-started/J78HZ8TNSS |
| What Is Amazon Neptune? | Documentação AWS | https://docs.aws.amazon.com/neptune/latest/userguide/intro.html |
| Stanford CS520: Knowledge Graphs | Seminário | https://web.stanford.edu/class/cs520 |
| Pan et al.: Unifying LLMs and Knowledge Graphs | Artigo | https://arxiv.org/abs/2306.08302 |
| Edge et al.: GraphRAG (Microsoft) | Artigo | https://arxiv.org/abs/2404.16130 |

### Etapa B: Modelagem e contrato

| Recurso | Tipo | Link |
|---|---|---|
| *Semantic Web for the Working Ontologist*, 3ª ed. | Livro | https://www.abebooks.com/9781450376143/Semantic-Web-Working-Ontologist-Effective-1450376142/plp |
| Protégé † | Editor de ontologias | https://protege.stanford.edu/ |
| SKOS Reference † | Especificação W3C | https://www.w3.org/TR/skos-reference/ |
| PROV-O † | Especificação W3C | https://www.w3.org/TR/prov-o/ |
| SHACL | Especificação W3C | https://www.w3.org/TR/shacl/ |
| DCAT 3 | Especificação W3C | https://www.w3.org/TR/vocab-dcat-3/ |
| RDB2RDF (Direct Mapping e R2RML) | Visão geral W3C | https://www.w3.org/2001/sw/wiki/RDB2RDF |
| pySHACL | Biblioteca Python | https://github.com/RDFLib/pySHACL |
| Model-driven graphs using OWL in Amazon Neptune | Blog AWS | https://aws.amazon.com/blogs/database/model-driven-graphs-using-owl-in-amazon-neptune/ |
| Prescriptive Guidance: camada semântica e ontologia | Guia AWS | https://docs.aws.amazon.com/prescriptive-guidance/latest/semantic-layer-agentic-ai-ontology-reasoning-virtual-knowledge-graph/technology-tradeoffs-alternatives.html |
| Boas práticas de IDs customizados | Documentação AWS | https://docs.aws.amazon.com/en_us/neptune/latest/userguide/best-practices-content-15.html |
| Extensões openCypher (`~id`) | Documentação AWS | https://docs.aws.amazon.com/neptune/latest/userguide/access-graph-opencypher-extensions.html |

### Etapa C: Extração local

| Recurso | Tipo | Link |
|---|---|---|
| Pydantic † | Biblioteca Python | https://docs.pydantic.dev/ |
| Glue API: GetTables † | Documentação AWS | https://docs.aws.amazon.com/glue/latest/webapi/API_GetTables.html |
| Formatos de carga do Neptune | Documentação AWS | https://docs.aws.amazon.com/neptune/latest/userguide/bulk-load-tutorial-format.html |
| LlamaIndex: Property Graph com schema predefinido | Documentação | https://developers.llamaindex.ai/python/examples/property_graph/property_graph_advanced/ |
| LlamaIndex: Property Graph Index | Documentação | https://developers.llamaindex.ai/python/framework/module_guides/indexing/lpg_index_guide/ |
| llama-index-graph-stores-neptune | Pacote Python | https://pypi.org/project/llama-index-graph-stores-neptune/ |
| Neo4j: Creating Knowledge Graphs from Unstructured Data | Guia conceitual | https://neo4j.com/developer/genai-ecosystem/importing-graph-from-unstructured-data/ |
| Resolução de entidades por similaridade vetorial no Neptune | Blog AWS | https://aws.amazon.com/blogs/database/find-and-link-similar-entities-in-a-knowledge-graph-using-amazon-neptune-part-2-vector-similarity-search/ |
| Create a Virtual Knowledge Graph (Neptune + S3, uso do Glue) | Blog AWS | https://aws.amazon.com/blogs/database/create-a-virtual-knowledge-graph-with-amazon-neptune-and-an-amazon-s3-data-lake/ |

### Etapa D: Stack AWS

| Recurso | Tipo | Link |
|---|---|---|
| openCypher no Neptune | Documentação AWS | https://docs.aws.amazon.com/neptune/latest/userguide/access-graph-opencypher.html |
| Conformidade openCypher | Documentação AWS | https://docs.aws.amazon.com/neptune/latest/userguide/feature-opencypher-compliance.html |
| Compatibilidade com Neo4j | Documentação AWS | https://docs.aws.amazon.com/neptune/latest/userguide/migration-compatibility.html |
| Neptune Serverless: escalonamento de capacidade | Documentação AWS | https://docs.aws.amazon.com/neptune/latest/userguide/neptune-serverless-capacity-scaling.html |
| Boas práticas de custo com Neptune Serverless | Blog AWS | https://aws.amazon.com/blogs/database/use-cases-and-best-practices-to-optimize-cost-and-performance-with-amazon-neptune-serverless |
| Public endpoints | Documentação AWS | https://docs.aws.amazon.com/neptune/latest/userguide/neptune-public-endpoints.html |
| Public endpoints (lançamento) | Blog AWS | https://aws.amazon.com/blogs/database/build-graph-applications-faster-with-amazon-neptune-public-endpoints/ |
| IAM auth | Documentação AWS | https://docs.aws.amazon.com/neptune/latest/userguide/iam-auth-connecting.html |
| CDK: ServerlessScalingConfiguration | Documentação CDK | https://docs.aws.amazon.com/cdk/api/v2/docs/@aws-cdk_cfn-property-mixins.aws_neptune.CfnDBClusterPropsMixin.ServerlessScalingConfigurationProperty.html |
| graph-notebook | Ferramenta | https://github.com/aws/graph-notebook |
| Graph Explorer | Ferramenta | https://github.com/aws/graph-explorer |
| Graph Explorer no Neptune | Documentação AWS | https://docs.aws.amazon.com/neptune/latest/userguide/visualization-graph-explorer.html |
| Workshop: Build Your First Graph Application | Workshop AWS | https://catalog.us-east-1.prod.workshops.aws/v2/workshops/2ae99bf2-10df-444f-a21f-8ad0537a9bdd/en-US |
| Skill Builder: Amazon Neptune Learning Plan (com labs) | Trilha AWS | https://skillbuilder.aws/learning-plan/TKETRSFHHP/amazon-neptune-learning-plan-includes-labs/P3TDQT7SEE |
| Descobrir e visualizar schemas no Neptune | Blog AWS | https://aws.amazon.com/blogs/database/discover-and-visualize-graph-schemas-in-amazon-neptune/ |

### Etapa E: Projeto menor

| Recurso | Tipo | Link |
|---|---|---|
| Comando do bulk loader | Documentação AWS | https://docs.aws.amazon.com/neptune/latest/userguide/load-api-reference-load.html |
| Exemplo de carga no Neptune | Documentação AWS | https://docs.aws.amazon.com/neptune/latest/userguide/bulk-load-data.html |
| StartLoaderJob (Data API) | Documentação AWS | https://docs.aws.amazon.com/neptune/latest/data-api/API_StartLoaderJob.html |
| Bulk loader APIs (data plane) | Documentação AWS | https://docs.aws.amazon.com/neptune/latest/userguide/data-api-dp-loader.html |
| Northwind (Microsoft) | Banco de exemplo | https://github.com/microsoft/sql-server-samples/tree/master/samples/databases/northwind-pubs |
| Chinook | Banco de exemplo | https://github.com/lerocha/chinook-database |
| Workshop: Building a Knowledge Graph with Neptune and Comprehend Events | Workshop AWS | https://catalog.workshops.aws/build-a-knowledge-graph/en-US |
| Amazon Neptune Samples | Código | https://github.com/aws-samples/amazon-neptune-samples |
| Linhagem com Glue, Neptune e Spline | Blog AWS | https://aws.amazon.com/blogs/big-data/build-data-lineage-for-data-lakes-using-aws-glue-amazon-neptune-and-spline/ |
| Linhagem com Athena, Redshift, dbt e Neptune | Blog AWS | https://aws.amazon.com/blogs/big-data/building-end-to-end-data-lineage-for-one-time-and-complex-queries-using-amazon-athena-amazon-redshift-amazon-neptune-and-dbt |

### Etapa F: Projeto final

| Recurso | Tipo | Link |
|---|---|---|
| LangChain: Neptune com openCypher | Documentação | https://docs.langchain.com/oss/python/integrations/graphs/amazon_neptune_open_cypher |
| LlamaIndex: Property Graph com Neptune | Documentação | https://docs.llamaindex.ai/en/stable/examples/property_graph/property_graph_neptune/ |
| GraphRAG Toolkit | Código AWS Labs | https://github.com/awslabs/graphrag-toolkit |
| GraphRAG com Bedrock e Neptune (LlamaIndex) | Blog AWS | https://aws.amazon.com/blogs/database/using-knowledge-graphs-to-build-graphrag-applications-with-amazon-bedrock-and-amazon-neptune/ |
| Neptune + IA generativa (amostras) | Código | https://github.com/aws-samples/amazon-neptune-generative-ai-samples |
| Grafo de metadados e linhagem (Informatica) | Blog AWS | https://aws.amazon.com/blogs/database/how-informatica-cloud-data-governance-and-catalog-uses-amazon-neptune-for-knowledge-graphs |
| SHACL na prática (CSC Generation) | Blog AWS | https://aws.amazon.com/blogs/database/how-csc-generation-powers-product-discovery-with-knowledge-graphs-using-amazon-neptune/ |
| Raciocínio com RDFox + Neptune | Blog AWS | https://aws.amazon.com/blogs/database/use-semantic-reasoning-to-infer-new-facts-from-your-rdf-graph-by-integrating-rdfox-with-amazon-neptune |
| Neptune Analytics: índice vetorial | Documentação AWS | https://docs.aws.amazon.com/neptune-analytics/latest/userguide/vector-index.html |
| Neptune Analytics: topK.byEmbedding | Documentação AWS | https://docs.aws.amazon.com/neptune-analytics/latest/userguide/vectors.topK.byEmbedding.html |
| Neptune Analytics: parar o grafo | Documentação AWS | https://docs.aws.amazon.com/neptune-analytics/latest/userguide/managing-stopping.html |
| Neptune Analytics: boas práticas openCypher | Documentação AWS | https://docs.aws.amazon.com/neptune-analytics/latest/userguide/best-practices-content.html |
| openCypher sobre RDF no Neptune Analytics | Blog AWS | https://aws.amazon.com/blogs/database/triple-your-knowledge-graph-speed-with-rdf-linked-data-and-opencypher-using-amazon-neptune-analytics/ |
| Bedrock Knowledge Bases com grafos (para referência) | Documentação AWS | https://docs.aws.amazon.com/bedrock/latest/userguide/knowledge-base-build-graphs.html |
| RAG workshop com Bedrock KB (módulo 06-graph-rag) | Workshop | https://github.com/aws-samples/rag-workshop-amazon-bedrock-knowledge-bases |

### Etapa G: Qualidade

| Recurso | Tipo | Link |
|---|---|---|
| Sequeda, Allemang & Jacob: benchmark de KG e acurácia de LLM | Artigo | https://arxiv.org/abs/2311.07509 |
| Allemang & Sequeda: Ontologies to the Rescue! | Artigo | https://arxiv.org/html/2405.11706v1 |
| pySHACL | Biblioteca Python | https://github.com/RDFLib/pySHACL |

## 12. Próximos passos imediatos

Na primeira semana, execute a Etapa 0 em paralelo com o início da Etapa A:

1. confirmar com o time de cloud a elegibilidade ao free trial, o uso de public endpoints e o acesso ao Bedrock;
2. configurar o alarme de billing;
3. separar de 20 a 30 documentações reais;
4. começar a leitura do kgbook.org e o curso de introdução ao Neptune no Skill Builder.

Ao fim da primeira semana, escreva de 5 a 10 perguntas que o KG precisa responder. Elas vão guiar toda a modelagem da Etapa B.

A principal pendência deste relatório é conhecer o formato, a localização e o volume das documentações. Com essa informação, o desenho do parser e a escolha entre bulk loader e `MERGE` incremental podem ser detalhados.
