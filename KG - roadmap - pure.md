# Roadmap para construir um Knowledge Graph a partir da documentação das bases de um sistema

Para o seu caso, que é documentação de bancos de dados, a melhor estratégia é **extração determinística primeiro e LLM depois**. Tire tabelas, colunas, tipos e FKs direto do catálogo do banco (information_schema) ou dos dicionários de dados estruturados. Guarde os LLMs para o que só existe em texto livre: regras de negócio, sinônimos e conceitos de negócio. Por baixo de tudo, defina uma ontologia pequena e explícita. Chegar lá leva de 4 a 6 meses em tempo parcial. O caminho vai dos fundamentos (Hogan et al.), passa por modelagem e ontologias (RDF/OWL/SKOS/DCAT), por um projeto-piloto com um banco de exemplo (Chinook ou Northwind) e termina no projeto final.

## TL;DR

- **O que estudar:** fundamentos de KG (triplas, grafos de propriedades vs. RDF); ontologias e vocabulários (RDFS, OWL, SKOS, DCAT 3, R2RML/Direct Mapping); consultas (Cypher/GQL e SPARQL); extração de informação (NER, relações, resolução de entidades); construção de KGs com LLMs (LLMGraphTransformer, PropertyGraphIndex, Neo4j LLM Graph Builder, GraphRAG); e validação (SHACL). Leitura obrigatória: o livro gratuito *Knowledge Graphs* (kgbook.org) e o survey de Pan et al. sobre LLMs + KGs.
- **Stack recomendada para quem está começando:** Neo4j (property graph) com Python, extração estruturada do catálogo SQL e um LLM restrito a um schema fixo (`allowed_nodes`/`allowed_relationships` ou `SchemaLLMPathExtractor` com `strict=True`). Mantenha a ontologia versionada em Turtle e use a abordagem RDF (rdflib + SHACL + SPARQL) quando interoperabilidade e validação formal forem requisitos.
- **Por que vale a pena:** no benchmark de Sequeda, Allemang & Jacob (data.world, arXiv 2311.07509, novembro de 2023), o GPT-4 com *zero-shot* acertou 16% das perguntas corporativas feitas direto sobre o banco SQL, e a acurácia "increases to 54% when questions are posed over a Knowledge Graph representation". Num trabalho posterior (arXiv 2405.11706), Allemang & Sequeda usaram a ontologia para verificar e reparar consultas e levaram a acurácia geral a cerca de 72% (72,55% no corpo do artigo), incluindo 8% de respostas "I don't know", o que deixa a taxa de erro em 20%. A documentação das suas bases vira justamente essa camada semântica.

## Key Findings

1. **Seu problema é metade "dados estruturados → grafo" e metade "texto → grafo".** Desde 2012 o W3C tem dois padrões para a primeira metade: o *Direct Mapping*, que converte o schema relacional em RDF automaticamente e sem controle sobre a forma do grafo, e o *R2RML*, uma linguagem de mapeamentos customizados escritos em Turtle.\[1\] Isso é regra, não NLP. Use LLM apenas na segunda metade.
2. **Os LLMs extraem bem, mas só quando têm um schema.** O Neo4j LLM Knowledge Graph Builder, o LangChain `LLMGraphTransformer` e o LlamaIndex `PropertyGraphIndex` aceitam restringir os tipos de nós e de relações.\[2\] Sem essa restrição, cada documento gera rótulos diferentes para a mesma coisa ("Tabela", "Table", "DB_Table"), e o grafo deixa de ser navegável.\[3\]
3. **O GraphRAG da Microsoft resolve outro problema.** Ele cria um grafo de entidades e pré-gera resumos de "comunidades" para responder perguntas globais sobre um corpus, como "quais são os temas principais?".\[4\] No seu caso, a maior parte das perguntas é precisa ("quais tabelas usam o CPF do cliente?"), e isso pede consultas Cypher/SPARQL sobre um grafo bem modelado. O GraphRAG é, no máximo, uma camada opcional.
4. **Catálogos de metadados já são grafos.** O modelo do DataHub é descrito como um grafo de metadados: entidades são os nós, *aspects* são pedaços de metadado e *relationships* são arestas nomeadas.\[5\] Ele tem linhagem em nível de tabela e de coluna.\[6\] Estude esse modelo antes de desenhar a sua ontologia; ele pode até ser a fonte de ingestão.
5. **Padrões de consulta estão convergindo.** Em 12 de abril de 2024 (o artigo do JTC 1 dá 11/04), a ISO publicou o GQL (ISO/IEC 39075:2024), inspirado no Cypher e desenvolvido pelo ISO/IEC JTC 1/SC 32/WG3, o mesmo grupo do SQL. Segundo o JTC 1, é "the first time in more than 35 years that ISO will be releasing a new database query language". O que você aprender de Cypher agora continua útil.

## Details

### 1. Mapa de conhecimentos necessários

| Área | O que aprender | Por que importa no seu caso |
|---|---|---|
| Fundamentos de KG | Entidade, relação, tripla (sujeito-predicado-objeto), grafo dirigido rotulado, grafo de propriedades, *named graphs*, raciocínio dedutivo vs. indutivo | Base conceitual para modelar "Tabela –[TEM_COLUNA]→ Coluna" |
| Modelos de grafo | RDF (triplas + IRIs globais) vs. Property Graph (nós e arestas com propriedades) | Escolha da stack (seção 3) |
| Ontologias e vocabulários | RDFS (classes, subclasses, domain/range), OWL (restrições, equivalências, propriedades inversas/funcionais), SKOS (glossários e taxonomias de termos de negócio), schema.org, DCAT 3 (catálogos e datasets), Dublin Core, PROV-O (linhagem) | Dá um "vocabulário controlado" para base, tabela, coluna, conceito de negócio e linhagem |
| Mapeamento relacional → RDF | W3C Direct Mapping e R2RML; RML (extensão para CSV/JSON); ferramentas como Morph-KGC | Converter o catálogo do banco em grafo sem escrever código ad hoc |
| Linguagens de consulta | Cypher (Neo4j), GQL (ISO), SPARQL 1.1 | Consultar e validar o grafo; Text-to-Cypher/SPARQL no chat |
| Extração de informação | NER, extração de relações, *entity linking*, resolução de entidades (deduplicação), *chunking* | Tirar regras de negócio e conceitos de PDFs, wikis e Confluence |
| LLMs para KG | Extração com schema, *structured output*, *prompting* com exemplos, custo e alucinação | Automatizar a parte textual |
| GraphRAG | *Lexical graph* (Documento→Chunk) + *entity graph*; *retrievers* híbridos (vetor + grafo); resumos de comunidades | Camada de perguntas e respostas sobre o grafo |
| Qualidade | SHACL (validação de shapes), restrições de unicidade no Neo4j, métricas de precisão e cobertura | Evitar um grafo "bonito mas errado" |
| Catálogos de metadados | DataHub (entidades/aspects/relationships, linhagem), OpenMetadata, Amundsen | Reaproveitar modelo e conectores em vez de reinventar |

### 2. Lista curada de recursos

**Artigos e papers fundamentais**
- Hogan et al., "Knowledge Graphs", *ACM Computing Surveys* 54(4), 2021. DOI 10.1145/3447772.\[7\] Versão arXiv (mais longa): https://arxiv.org/abs/2003.02320. \[8\] Este é o ponto de partida: modelos de dados, consulta, validação, raciocínio e extração.\[9\]
- Pan et al., "Unifying Large Language Models and Knowledge Graphs: A Roadmap", arXiv 2306.08302 (https://arxiv.org/abs/2306.08302), publicado na *IEEE TKDE* 36 (DOI 10.1109/TKDE.2024.3352100, online em 25/01/2024). Organiza a área em três frameworks: "KG-enhanced LLMs", "LLM-augmented KGs" (que incluem a construção de KGs, o seu caso) e "Synergized LLMs + KGs".
- Edge et al. (Microsoft), "From Local to Global: A Graph RAG Approach to Query-Focused Summarization", arXiv 2404.16130 (https://arxiv.org/abs/2404.16130). O paper do GraphRAG.\[4\]
- Sequeda, Allemang & Jacob, "A Benchmark to Understand the Role of Knowledge Graphs on LLM's Accuracy for Question Answering on Enterprise SQL Databases", arXiv 2311.07509 (https://arxiv.org/abs/2311.07509), GRADES-NDA 2024.\[10\]\[11\] **O paper mais relevante para o seu caso:** o benchmark reúne "an enterprise SQL schema in the insurance domain, a range of enterprise queries encompassing reporting to metrics, and a contextual layer incorporating an ontology and mappings that define a knowledge graph" (OMG P&C Data Model).
- Allemang & Sequeda, "Increasing the LLM Accuracy for Question Answering: Ontologies to the Rescue!", arXiv 2405.11706 (https://arxiv.org/html/2405.11706v1). Continuação do anterior, com verificação de consultas baseada na ontologia e reparo via LLM.\[12\]
- W3C, "R2RML: RDB to RDF Mapping Language" e "A Direct Mapping of Relational Data to RDF", Recommendations de 2012.\[13\] Visão geral em https://www.w3.org/2001/sw/wiki/RDB2RDF. \[1\]

**Livros**
- Hogan et al., *Knowledge Graphs* (Morgan & Claypool/Springer, 2021). **Gratuito em HTML: https://kgbook.org/**. \[14\]\[15\] Os exemplos em sintaxes concretas estão em https://github.com/Knowledge-Graphs-Book/examples. \[16\]
- Barrasa & Webber, *Building Knowledge Graphs: A Practitioner's Guide* (O'Reilly, 2023). Prático e orientado a Neo4j: importação de dados estruturados e não estruturados, *dependency graphs*, chatbots.\[17\] A Neo4j já distribuiu o livro de graça em https://neo4j.com/knowledge-graphs-practitioners-guide/ (hoje a página indica a compra via O'Reilly).\[18\]
- Kejriwal, Knoblock & Szekely, *Knowledge Graphs: Fundamentals, Techniques, and Applications* (MIT Press, 2021). Livro-texto rigoroso sobre construção (extração, resolução de entidades), *embeddings* e aplicações.\[19\]\[20\]
- Allemang, Hendler & Gandon, *Semantic Web for the Working Ontologist*, 3ª ed. (ACM Books, 2020). O melhor livro para aprender a **modelar** com RDFS/OWL. Os datasets e queries do livro estão no data.world.\[21\]\[22\]
- Em português: Isotani & Bittencourt, *Dados Abertos Conectados* (Novatec/Ceweb.br, 2015, CC BY-SA 4.0), gratuito em https://ceweb.br/publicacao/livro-dados-abertos/. \[23\]\[24\] Cobre Linked Data, RDF, ontologias/OWL 2 e aplicações semânticas.\[25\]

**Cursos**
- DeepLearning.AI, "Knowledge Graphs for RAG" (com Neo4j, instrutor Andreas Kollegger): https://www.deeplearning.ai/courses/knowledge-graphs-rag. Curso curto e prático de Cypher, construção de KG a partir de documentos da SEC e QA com LangChain.\[26\]\[27\]
- DeepLearning.AI, "Agentic Knowledge Graph Construction" (Neo4j + Google ADK): https://www.deeplearning.ai/courses/agentic-knowledge-graph-construction. Agentes que propõem o schema e constroem o grafo a partir de dados estruturados e não estruturados.\[28\]
- Neo4j GraphAcademy, "Building Knowledge Graphs with LLMs": https://graphacademy.neo4j.com/courses/llm-knowledge-graph-construction. Gratuito, com instância Aura já provisionada. O próximo passo sugerido pela própria GraphAcademy é o curso de neo4j-graphrag para Python.\[29\]
- openHPI, "Knowledge Graphs – Foundations and Applications" (Prof. Harald Sack): https://open.hpi.de/courses/knowledgegraphs2023. Gratuito e autodirigido. Cobre RDF, OWL, SPARQL, *embeddings* e aplicações; é a melhor base "semantic web" em formato MOOC.\[30\]
- Stanford CS520, *Knowledge Graphs* (Vinay Chaudhri): https://web.stanford.edu/class/cs520 (edição 2021) e playlist de 2020 no YouTube. Seminário com palestras de indústria e academia; bom para visão de casos de uso.\[31\]\[32\]
- Em português: Guia de Web Semântica do Ceweb.br (https://ceweb.br/guias/web-semantica/capitulo-1/), sobre RDF, RDFS, OWL, SPARQL, SKOS, Linked Data e o exemplo do Orçamento Federal como Linked Data.\[33\]

**Documentação oficial e tutoriais**
- W3C: SHACL (https://www.w3.org/TR/shacl/, Recommendation de 2017); DCAT 3 (https://www.w3.org/TR/vocab-dcat-3/, W3C Recommendation de 22 de agosto de 2024, editada por Riccardo Albertoni, Simon J D Cox, Andrea Perego e outros, sucessora do DCAT 2 de 04/02/2020, que introduz `dcat:DatasetSeries` e versionamento); RDB2RDF (link acima).
- Neo4j: LLM Knowledge Graph Builder (https://neo4j.com/labs/genai-ecosystem/llm-graph-builder/ e página de features); guia "Creating Knowledge Graphs from Unstructured Data" (https://neo4j.com/developer/genai-ecosystem/importing-graph-from-unstructured-data/); neo4j-graphrag-python, User Guide do KG Builder (https://neo4j.com/docs/neo4j-graphrag-python/current/user_guide_kg_builder.html), que traz o pipeline completo com loader, splitter, schema, extrator, *entity resolver*, *pruner* e *writer*; neosemantics/n10s para importar RDF e ontologias no Neo4j (https://neo4j.com/labs/neosemantics/, só em Neo4j self-hosted, não no Aura).\[34\]\[35\]\[36\]\[37\]
- LangChain: `LLMGraphTransformer` no pacote `langchain-neo4j` (https://reference.langchain.com/python/langchain-neo4j/graph_transformers/llm/LLMGraphTransformer). \[2\]\[38\]
- LlamaIndex: guia do Property Graph Index (https://developers.llamaindex.ai/python/framework/module_guides/indexing/lpg_index_guide/) e exemplo com schema predefinido (https://developers.llamaindex.ai/python/examples/property_graph/property_graph_advanced/). \[3\]\[39\]
- Microsoft GraphRAG: implementação open source em https://aka.ms/graphrag. \[40\]
- pySHACL (validador SHACL em Python, projeto RDFLib): https://github.com/RDFLib/pySHACL. \[41\]\[42\]
- DataHub: modelo de metadados (https://docs.datahub.com/docs/metadata-modeling/metadata-model) e linhagem (https://docs.datahub.com/docs/features/feature-guides/lineage). \[43\]\[44\]
- GQL: ISO/IEC 39075:2024 (https://www.iso.org/standard/76120.html) e resumo gratuito do JTC 1.\[45\]\[46\]
- Ferramentas de apoio (sites oficiais conhecidos): Protégé (editor de ontologias, Stanford), rdflib (Python), Apache Jena/Fuseki (triplestore + SPARQL), GraphDB e Oxigraph.

### 3. Roadmap em etapas

**Etapa A: Fundamentos teóricos (2–3 semanas)**
- *Objetivo:* entender triplas, grafos de propriedades vs. RDF, ontologia vs. dados e o que é "conhecimento" num KG.
- *Recursos:* kgbook.org, capítulos 1–3 (modelos de dados, schema, identidade, contexto); aulas iniciais do openHPI; Guia de Web Semântica do Ceweb.br.
- *Entregável:* desenhar à mão (ou no arrows.app/draw.io) um grafo de 20 nós do seu próprio sistema: 2 bases, 5 tabelas, colunas e 3 conceitos de negócio.

**Etapa B: Modelagem e ontologias (3–4 semanas)**
- *Objetivo:* escrever uma ontologia mínima em Turtle e entender RDFS/OWL/SKOS/DCAT.
- *Recursos:* *Semantic Web for the Working Ontologist* (capítulos de RDFS e OWL); Protégé; especificação DCAT 3; Direct Mapping e R2RML.
- *Prática:* modelar classes como `:Sistema`, `:BaseDeDados`, `:Schema`, `:Tabela`, `:Coluna`, `:ConceitoDeNegocio` (use `skos:Concept`), `:RegraDeNegocio`, `:Documento` e `:Processo/ETL`, e propriedades como `:pertenceA`, `:temColuna`, `:referencia` (FK), `:derivaDe` (linhagem, alinhável a `prov:wasDerivedFrom`), `:descreve`, `:representaConceito` e `:governadaPor`. Reutilize `dcat:Dataset` e `dct:description` sempre que der; não reinvente.
- *Entregável:* `ontologia.ttl` com cerca de 10 classes e 15 propriedades, aberta no Protégé sem erros, e 5 *competency questions* escritas, isto é, as perguntas que o grafo precisa responder. Exemplo: "Quais colunas representam o conceito 'Cliente' em todas as bases?"

**Etapa C: Ferramentas e stack (2–3 semanas)**
- *Objetivo:* dominar o básico de Cypher e de SPARQL e escolher a stack.
- *Recursos:* Neo4j GraphAcademy, curso DeepLearning.AI "Knowledge Graphs for RAG", tutoriais de rdflib/Jena.

| Critério | RDF / triplestore (rdflib, Jena/Fuseki, GraphDB) | Property graph (Neo4j) |
|---|---|---|
| Padrões e interoperabilidade | Forte: IRIs globais, DCAT/SKOS/PROV prontos, R2RML nativo | Proprietário (Cypher), convergindo para o GQL ISO |
| Validação formal | SHACL nativo, raciocínio OWL/RDFS | Constraints de unicidade/existência; SHACL só via n10s |
| Curva de aprendizado | Mais íngreme (IRIs, namespaces, OWL) | Mais suave para desenvolvedores; Cypher é intuitivo |
| Ecossistema LLM/GraphRAG | Menor (Text-to-SPARQL existe, mas é menos maduro) | Muito maduro: LangChain, LlamaIndex, neo4j-graphrag, LLM Graph Builder |
| Propriedades em arestas | Exige reificação ou RDF-star | Nativo (ex.: `confidence`, `fonte` na aresta) |
| Visualização/exploração | Ferramentas variadas | Neo4j Browser/Bloom prontos |
| Melhor quando… | Integração entre organizações, dados abertos, governança formal | Produto interno, chat/GraphRAG, time de engenharia |

- *Recomendação:* para um desenvolvedor iniciante com meta de chat e exploração, use **Neo4j como banco operacional e a ontologia em Turtle como contrato**, versionada no Git e importável via n10s se precisar. Adote a abordagem RDF pura se o KG tiver de ser publicado ou integrado a catálogos de dados abertos (DCAT) ou se validação formal for requisito de governança.

**Etapa D: Extração de conhecimento de documentos (3–4 semanas)**
- *Objetivo:* comparar as três abordagens e saber quando usar cada uma.

| Abordagem | Quando usar | Exemplos no seu caso | Riscos |
|---|---|---|---|
| Regras/parsing estruturado | Fonte tem estrutura (DDL, information_schema, XLSX de dicionário, YAML do dbt) | Tabelas, colunas, tipos, PK/FK, *nullability*, descrições por coluna | Baixo; é determinístico e auditável |
| NLP clássico (spaCy, regex, *matching* por dicionário) | Menções a nomes técnicos conhecidos em texto | Achar "TB_CLIENTE.CPF" citado num PDF de regras | Não entende paráfrases |
| LLM com schema | Texto livre com semântica | "O status 3 indica contrato cancelado por inadimplência" → `(:RegraDeNegocio)-[:GOVERNA]->(:Coluna {nome:'status'})` | Alucinação, custo, inconsistência de rótulos |

- *Prática:* rodar o mesmo documento no Neo4j LLM Graph Builder (visual), depois no `LLMGraphTransformer` com `allowed_nodes`/`allowed_relationships`, depois no `SchemaLLMPathExtractor` com `strict=True`, e comparar os resultados.
- *Recursos:* guia Neo4j "Creating Knowledge Graphs from Unstructured Data"; docs do LlamaIndex; curso "Agentic Knowledge Graph Construction"; capítulos de extração do livro de Kejriwal et al.

**Etapa E: Projeto menor para consolidar (3–4 semanas)**

Três opções, em ordem crescente de dificuldade:

1. **"Catálogo em grafo" do Chinook ou Northwind** (recomendado para começar).
   - Fontes: Chinook em https://github.com/lerocha/chinook-database (scripts para SQLite, PostgreSQL, MySQL e outros); Northwind no repositório oficial da Microsoft em https://github.com/microsoft/sql-server-samples/tree/master/samples/databases/northwind-pubs. Sakila tem documentação oficial detalhada em https://dev.mysql.com/doc/sakila/en/, útil como "documentação textual" das tabelas.\[47\]\[48\]\[49\]
   - Passos: (i) script Python que lê o `information_schema` e cria `(:Tabela)-[:TEM_COLUNA]->(:Coluna)` e `(:Coluna)-[:REFERENCIA]->(:Coluna)`; (ii) escrever à mão um "documento de regras de negócio" de 2 páginas (ex.: "uma fatura só é emitida se o cliente tiver e-mail") e extrair com LLM restrito ao schema; (iii) ligar as regras às colunas; (iv) responder às 5 *competency questions* em Cypher.
   - Variante RDF: gerar o Direct Mapping do mesmo banco e validar com pySHACL.
2. **KG de um dicionário de dados público brasileiro.** Os microdados do Censo Escolar e do ENEM (INEP) trazem dicionário de dados em XLSX junto com os CSVs; o DATASUS publica documentação em PDF; o Portal da Transparência tem dicionários por tema; a Base dos Dados expõe descrições de colunas no BigQuery.\[50\]\[51\]\[52\]\[53\]\[54\] É um bom exercício de "planilha → grafo" e de resolução de entidades: a mesma variável (ex.: código de município IBGE) aparece em bases diferentes.
3. **Juntar os dois:** ligar o conceito `:Municipio` entre o Censo Escolar e o SIH/DATASUS via SKOS (`skos:exactMatch`), simulando o problema real de integração entre bases.

- *Entregável:* repositório com ontologia, ETL, 10 consultas documentadas e um relatório curto de qualidade (seção 3G).

**Etapa F: Projeto final: arquitetura sugerida (8–12 semanas)**

```
[Fontes]
 ├─ Catálogo dos bancos (information_schema, DDL, dbt manifest, DataHub/OpenMetadata API)
 ├─ Dicionários de dados (XLSX/CSV)
 └─ Documentos (PDF, Confluence, Word, wikis, READMEs)
        │
[1. Ingestão]  loaders + normalização + hash/versão de cada documento
        │
[2. Extração]
 ├─ 2a Determinística: parser de schema/dicionário → Sistema, Base, Schema, Tabela, Coluna, PK/FK
 └─ 2b LLM com schema fixo: RegraDeNegocio, ConceitoDeNegocio, sinônimos, DESCREVE, GOVERNA
        │   (cada fato guarda: fonte, chunk, trecho, modelo, confiança, data)
[3. Resolução de entidades]
     chaves canônicas (sistema.base.schema.tabela.coluna) + fuzzy/embeddings p/ texto
     + fila de revisão humana p/ casos ambíguos
        │
[4. Ontologia/contrato]  ontologia.ttl versionada + constraints Neo4j (ou shapes SHACL)
        │
[5. Carga]  MERGE idempotente no Neo4j (ou triplestore); lexical graph Documento→Chunk
        │
[6. Validação]  SHACL/queries de teste: toda Coluna pertence a 1 Tabela; toda FK aponta p/ coluna existente;
                toda Regra tem fonte; órfãos, duplicatas, ciclos de linhagem indevidos
        │
[7. Consumo]
 ├─ Cypher/SPARQL + visualização (Bloom/Browser)
 ├─ API (impacto de mudança: "se eu alterar esta coluna, o que quebra?")
 └─ Chat/GraphRAG: Text-to-Cypher + retriever híbrido (vetor nos chunks + expansão no grafo)
```

- *Principais relações:* `PERTENCE_A` (Coluna→Tabela→Schema→Base→Sistema), `REFERENCIA` (FK), `DERIVA_DE` (linhagem de ETL/views), `DESCREVE` (Documento/Chunk→qualquer entidade), `REPRESENTA` (Coluna→ConceitoDeNegocio), `GOVERNA` (Regra→Coluna/Tabela), `SINONIMO_DE`, `MESMO_QUE` (entre bases).
- *Decisões-chave:* (i) a ID canônica vem do catálogo, nunca do LLM; (ii) toda aresta extraída por LLM leva `fonte` e `confianca`; (iii) a linhagem vem de parsing de SQL ou do DataHub, não de texto; (iv) o GraphRAG estilo Microsoft (resumos de comunidades) só se justifica se houver perguntas globais sobre um corpus grande de documentos.
- *Alternativa "comprar vs. construir":* se a organização já usa DataHub ou OpenMetadata, ingira o grafo de metadados deles (entidades, linhagem, glossário) e acrescente só a camada de regras de negócio extraídas de documentos. Isso economiza meses.

**Etapa G: Boas práticas, armadilhas e avaliação de qualidade (contínua)**

Boas práticas:
- Comece pelas *competency questions*; o schema existe para respondê-las.
- Use uma ontologia pequena e estável. Evolua por versão, sem "rótulos livres" do LLM.
- Garanta proveniência em tudo: sem fonte, não entra.
- Faça cargas idempotentes (`MERGE` por chave canônica) e reprocessamento incremental por hash de documento.
- Deixe um humano no circuito para a resolução de entidades e para regras de baixa confiança.

Armadilhas comuns:
- Deixar o LLM inventar o schema, o que gera explosão de rótulos e duplicatas.
- Usar LLM para extrair o que já está estruturado (FKs, tipos): fica mais caro e menos confiável.
- Confundir "grafo de documentos" (chunks) com "grafo de conhecimento" (entidades do domínio).
- Modelar tudo como nó, ou tudo como propriedade. Regra prática: se você vai navegar ou consultar pela coisa, ela é nó.
- Documentação desatualizada: o KG herda os erros. Marque `data_documento` e compare com o catálogo real para achar divergências. Isso por si só já é um produto valioso.

Como avaliar:
- *Precisão da extração:* amostre de 50 a 100 triplas extraídas por LLM e rotule manualmente como corretas ou incorretas; meça precisão por tipo de relação.
- *Cobertura:* percentual de tabelas e colunas do catálogo real presentes no KG e percentual de colunas com descrição ou conceito ligado.
- *Consistência:* número de violações SHACL ou de constraints, nós órfãos, entidades duplicadas pós-resolução.
- *Utilidade:* um conjunto fixo de 20 a 30 perguntas reais com resposta esperada (como no benchmark de Sequeda et al.) e acurácia do chat/Text-to-Cypher medida a cada versão.

### 4. Cronograma consolidado (tempo parcial, cerca de 8–10 h/semana)

| Etapa | Duração | Marco |
|---|---|---|
| A. Fundamentos | 2–3 sem. | Grafo desenhado do seu sistema |
| B. Modelagem/ontologias | 3–4 sem. | `ontologia.ttl` + competency questions |
| C. Stack | 2–3 sem. | Cypher/SPARQL básicos; decisão de stack |
| D. Extração | 3–4 sem. | Comparativo regras vs. NLP vs. LLM |
| E. Projeto menor | 3–4 sem. | KG do Chinook/Northwind ou do dicionário do INEP |
| F. Projeto final | 8–12 sem. | MVP com 1 sistema real + chat |
| G. Qualidade | contínua | Relatório de métricas por versão |
| **Total** | **~21–30 semanas** | |

## Recommendations

1. **Esta semana:** leia kgbook.org, capítulos 1–2, e faça o curso "Knowledge Graphs for RAG" (poucas horas). Escreva as 5–10 perguntas que o seu KG deve responder.
2. **Não comece por LLM.** O primeiro grafo deve sair 100% do catálogo do banco. Isso já entrega valor (navegação, análise de impacto) e cria a espinha dorsal para ancorar o que o LLM extrair.
3. **Stack padrão:** Python + Neo4j (Docker local) + `neo4j-graphrag` ou `LLMGraphTransformer` com schema restrito + ontologia em Turtle no Git. Reavalie RDF se aparecer requisito de interoperabilidade (DCAT) ou de validação formal.
4. **Faça o projeto Chinook/Northwind antes de tocar nos dados reais**, e depois repita com um dicionário do INEP para treinar resolução de entidades.
5. **Verifique se sua empresa já tem DataHub ou OpenMetadata.** Se tiver, o KG deve estender esse grafo, não competir com ele.
6. **Meça desde o dia 1**, com um conjunto fixo de perguntas e amostragem de triplas. Sem isso, não dá para saber se uma mudança de prompt ou de modelo melhorou ou piorou o grafo.

## Caveats

- Os números de 16% → 54% (e cerca de 72% no trabalho seguinte: o resumo diz 72%, o corpo do artigo 72,55%, e o valor inclui 8% de respostas "I don't know") de Sequeda et al. vêm de **um único benchmark** (domínio de seguros, GPT-4, *zero-shot*), produzido por autores ligados à data.world, empresa que vende soluções de KG.\[22\] São evidência forte de direção, não uma garantia de ganho no seu sistema.
- As ferramentas LLM (LangChain, LlamaIndex, LLM Graph Builder, GraphRAG) mudam rápido. O `LLMGraphTransformer`, por exemplo, migrou de `langchain_experimental` para o pacote `langchain-neo4j`.\[2\]\[38\] Confira sempre a versão da documentação.
- O neosemantics (n10s) é um projeto Neo4j Labs, sem o suporte oficial do produto, e não roda no Neo4j Aura. Há relatos de incompatibilidade entre versões; use a release correspondente à sua versão do Neo4j.\[34\]\[55\]
- Os sites oficiais de OpenMetadata, Amundsen, Protégé, rdflib e Apache Jena são amplamente conhecidos, mas não foram verificados individualmente nesta pesquisa. Os links de dicionários do DATASUS e do Portal da Transparência também foram confirmados apenas parcialmente (páginas dinâmicas); o formato dos dicionários do DATASUS (PDF) vem de fontes secundárias.
- As durações do roadmap são estimativas para dedicação parcial de um engenheiro com experiência em SQL e Python. Quem já conhece grafos pode comprimir as etapas A–C pela metade.

## Fontes

1. [RDB2RDF - Semantic Web Standards](https://www.w3.org/2001/sw/wiki/RDB2RDF)
2. [LLMGraphTransformer | langchain\_neo4j | LangChain Reference](https://reference.langchain.com/python/langchain-neo4j/graph_transformers/llm/LLMGraphTransformer)
3. [Property Graph Construction with Predefined Schemas | LlamaIndex OSS Documentation](https://developers.llamaindex.ai/python/examples/property_graph/property_graph_advanced/)
4. [\[2404.16130\] From Local to Global: A Graph RAG Approach to Query-Focused Summarization](https://arxiv.org/abs/2404.16130)
5. [Datahub — An introduction. Most trusted open-source data catalog | by Amit Singh Rathore | Dev Genius](https://blog.devgenius.io/datahub-an-introduction-a418d442383c?gi=cb0846ee61e2)
6. [DataHub for Data Lineage - Features, Limitations, & Alternatives | Collate Learning Center](https://www.getcollate.io/learning-center/datahub-lineage-overview)
7. [(PDF) Knowledge Graphs - ResearchGate](https://www.researchgate.net/publication/352956862_Knowledge_Graphs)
8. [\- From: Antoine Zimmermann \<antoine.zimmermann@emse.fr\>](https://lists.w3.org/Archives/Public/semantic-web/2021Nov/0039.html)
9. [Knowledge graphs - Rutgers, The State University of New Jersey](https://www.researchwithrutgers.com/en/publications/knowledge-graphs/)
10. [\[2311.07509\] A Benchmark to Understand the Role of Knowledge Graphs on Large Language Model's Accuracy for Question Answering on Enterprise SQL Databases](https://arxiv.org/abs/2311.07509)
11. [A Benchmark to Understand the Role of Knowledge Graphs on Large Language Model's Accuracy for Question Answering on Enterprise SQL Databases | Proceedings of the 7th Joint Workshop on Graph Data Management Experiences & Systems (GRADES) and Network Data Analytics (NDA)](https://dl.acm.org/doi/10.1145/3661304.3661901)
12. [arxiv.org](https://arxiv.org/html/2405.11706v1)
13. [RDB to RDF Mapping Language (R2RML) and A Direct Mapping of Relational Data to RDF are W3C Recommendations](https://www.w3.org/blog/2012/rdb-to-rdf-mapping-language-r2rml-and-a-direct-mapping-of-relational-data-to-rdf-are-w3c-recommendations)
14. [New M&C Book: "Knowledge Graphs" (free HTML version at kgbook.org)](https://groups.google.com/g/ml-news/c/q2RF6ojXFos)
15. [Knowledge Graphs](https://kgbook.org/)
16. [GitHub - Knowledge-Graphs-Book/examples: Examples from knowledge graphs tutorial paper · GitHub](https://github.com/Knowledge-Graphs-Book/examples)
17. [Building Knowledge Graphs: A Practitioner's Guide: Barrasa, Jesús, Webber, Jim: 9781098127107: Amazon.com: Books](https://www.amazon.com/Building-Knowledge-Graphs-Practitioners-Guide/dp/1098127102)
18. [Free book: Building knowledge graphs: A practitioner's guide](https://neo4j.com/knowledge-graphs-practitioners-guide/)
19. [Knowledge Graphs: Fundamentals, Techniques, and Applications: Kejriwal, Mayank, Knoblock, Craig A., Szekely, Pedro: 9780262045094: Books - Amazon.ca](https://www.amazon.ca/Knowledge-Graphs-Fundamentals-Techniques-Applications/dp/0262045095)
20. [Knowledge Graphs: Fundamentals, Techniques, and Applications](https://bibbase.org/network/publication/kejriwal-knoblock-szekely-knowledgegraphsfundamentalstechniquesandapplications-2021)
21. [Semantic Web for the Working Ontologist: Effective Modeling for Linked Data, Rdfs, and Owl (ACM Books) - Allemang, Dean; Hendler, Jim; Gandon, Fabien: 9781450376143 - AbeBooks](https://www.abebooks.com/9781450376143/Semantic-Web-Working-Ontologist-Effective-1450376142/plp)
22. [Dean Allemang](https://en.wikipedia.org/wiki/Dean_Allemang)
23. [Dados abertos conectados](https://ceweb.br/publicacao/livro-dados-abertos/)
24. [Prefácio | Dados Abertos Conectados](https://ceweb.br/livros/dados-abertos-conectados//prefacio/)
25. [Capítulo 6 – Conclusão | Dados Abertos Conectados](https://ceweb.br/livros/dados-abertos-conectados//capitulo-6/)
26. [Knowledge Graphs for RAG - AI Courses - DeepLearning.AI](https://learn.deeplearning.ai/courses/knowledge-graphs-rag/lesson/mltr8/introduction)
27. [Knowledge Graphs for RAG - DeepLearning.AI](https://www.deeplearning.ai/courses/knowledge-graphs-rag)
28. [Agentic Knowledge Graph Construction - DeepLearning.AI](https://www.deeplearning.ai/courses/agentic-knowledge-graph-construction)
29. [Building Knowledge Graphs with LLMs | GraphAcademy](https://graphacademy.neo4j.com/courses/llm-knowledge-graph-construction)
30. [Knowledge Graphs - Foundations and Applications](https://open.hpi.de/courses/knowledgegraphs2023)
31. [Free Video: Knowledge Graphs Seminar - Spring 2020 from Stanford University | Class Central](https://www.classcentral.com/course/youtube-cs520-knowledge-graphs-seminar-spring-2020-107770)
32. [web.stanford.edu](https://web.stanford.edu/class/cs520)
33. [1 1. Introdução | Guia de Web Semântica](https://ceweb.br/guias/web-semantica/capitulo-1/)
34. [neosemantics (n10s): Neo4j RDF & Semantics toolkit - Neo4j Labs](https://neo4j.com/labs/neosemantics/)
35. [User Guide: Knowledge Graph Builder — neo4j-graphrag-python documentation](https://neo4j.com/docs/neo4j-graphrag-python/current/user_guide_kg_builder.html)
36. [Neo4j LLM Knowledge Graph Builder - Extract Nodes and Relationships from Unstructured Text - Neo4j Labs](https://neo4j.com/labs/genai-ecosystem/llm-graph-builder/)
37. [Creating Knowledge Graphs from Unstructured Data - Developer Guides](https://neo4j.com/developer/genai-ecosystem/importing-graph-from-unstructured-data/)
38. [langchain-neo4j · PyPI](https://pypi.org/project/langchain-neo4j/)
39. [Using a Property Graph Index | Developer Documentation](https://developers.llamaindex.ai/python/framework/module_guides/indexing/lpg_index_guide/)
40. [PreScience: A Dataset and Benchmark for Scientific Forecasting](https://arxiv.org/pdf/2602.20459)
41. [GitHub - RDFLib/pySHACL: A Python validator for SHACL · GitHub](https://github.com/rdflib/pyshacl)
42. [From RDF Graph Validation to RDF Dataset Validation with SHACL-DS | Springer Nature Link](https://link.springer.com/chapter/10.1007/978-3-032-25156-5_12)
43. [The Metadata Model | DataHub](https://docs.datahub.com/docs/metadata-modeling/metadata-model)
44. [About DataHub Lineage | DataHub](https://docs.datahub.com/docs/features/feature-guides/lineage)
45. [ISO/IEC 39075 Database Language GQL 1 What is the database language GQL?](https://www.jtc1info.org/wp-content/uploads/2024/04/2024-Article-39075-Database-Language-GQL.docx.pdf)
46. [ISO/IEC 39075:2024 - Information technology — Database languages — GQL](https://www.iso.org/standard/76120.html)
47. [chinook-database/ at master · lerocha/chinook-database](https://github.com/lerocha/chinook-database?search=1)
48. [sql-server-samples/samples/databases/northwind-pubs at master · microsoft/sql-server-samples](https://github.com/microsoft/sql-server-samples/tree/master/samples/databases/northwind-pubs)
49. [MySQL :: Sakila Sample Database](https://dev.mysql.com/doc/sakila/en/)
50. [Inep: Microdados do Censo Escolar da Educação Básica - Conjuntos de dados - Portal Brasileiro de Dados Abertos](https://dados.gov.br/dataset/inep-microdados-do-censo-escolar-da-educacao-basica)
51. [Como usar as bases de dados do DATASUS – Mobilidade Ativa](https://mobilidadeativa.org.br/como-usar-as-bases-do-datasus/)
52. [Google BigQuery (SQL) 101. Acesse diversas bases de dados públicas… | by Base dos Dados | basedosdados | Medium](https://medium.com/basedosdados/bigquery-101-8b39da1ce52b)
53. [Servidores | Portal da Transparência](https://portaldatransparencia.gov.br/download-de-dados/servidores)
54. [ENEM (Microdados) — INEP / MEC | Brazil Visible](https://brazilvisible.org/docs/apis/educacao/enem/)
55. [ERROR: No compatible "n10s" plugin found for Neo4j 5.17.0. · Issue #7 · jbarrasa/goingmeta](https://github.com/jbarrasa/goingmeta/issues/7)
