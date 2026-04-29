# Papers Club — IA Generativa para Engenharia de Dados de Crédito
### Plano Estruturado de Aulas (7 sessões × 45 min)

---

## Tabela Resumo

| Aula | Paper(s) Abordado(s) | Tema Central |
|------|----------------------|--------------|
| 1 | *Attention is All You Need* (Vaswani et al., 2017) + *Your Spending Needs Attention* (Nubank, 2022) | Abertura do Programa + Transformers e Mecanismo de Atenção |
| 2 | *Efficient Estimation of Word Representations in Vector Space* (Mikolov et al., 2013) + *Sentence-BERT* (Reimers & Gurevych, 2019) | Embeddings e Representação Semântica |
| 3 | *Language Models are Few-Shot Learners* (Brown et al., 2020) | LLMs em Escala e Aprendizado por Exemplos |
| 4 | *Chain-of-Thought Prompting Elicits Reasoning in LLMs* (Wei et al., 2022) + *Large Language Models are Zero-Shot Reasoners* (Kojima et al., 2022) | Engenharia de Prompts |
| 5 | *Survey of Hallucination in Natural Language Generation* (Ji et al., 2023) + *TruthfulQA* (Lin et al., 2022) | Alucinações em LLMs |
| 6 | *Retrieval-Augmented Generation for Knowledge-Intensive NLP Tasks* (Lewis et al., 2020) | RAG — Recuperação com Geração |
| 7 | *ReAct: Synergizing Reasoning and Acting in Language Models* (Yao et al., 2023) + *Toolformer* (Schick et al., 2023) | Agentes de IA — Síntese e Visão de Futuro |

---

## Justificativa da Ordem Escolhida

A progressão segue uma lógica de **camadas de abstração crescente**, do componente ao sistema:

1. **Transformer (Aula 1)** é o tijolo fundamental de tudo que vem depois — nenhum outro paper faz sentido sem ele.
2. **Embeddings (Aula 2)** explicam *como* modelos representam significado, conectando a arquitetura ao "o que entra" no modelo.
3. **LLMs em Escala (Aula 3)** mostram o salto qualitativo que acontece quando se aumenta Transformer + dados + parâmetros — o momento de surgimento dos modelos modernos.
4. **Prompt Engineering (Aula 4)** é o primeiro ponto de *controle prático* que o time pode exercer sobre LLMs — urgente e imediatamente aplicável.
5. **Alucinações (Aula 5)** tratam do maior risco de uso de LLMs em ambiente regulado bancário — deve vir antes de RAG para motivar a solução.
6. **RAG (Aula 6)** é apresentado como *resposta estrutural* ao problema de alucinação e ao desafio de conhecimento privado/atualizado.
7. **Agentes (Aula 7)** representam a fronteira atual: sistemas que combinam tudo o que foi visto e operam de forma autônoma — encerra o ciclo com uma visão de futuro.

---

## Detalhamento Completo Aula por Aula

---

### Aula 1 — Abertura do Papers Club + A Arquitetura que Mudou Tudo

**Papers abordados:**
- *Attention is All You Need* — Vaswani et al. (2017)
- *Your Spending Needs Attention: Modeling Financial Habits with Transformers* — Nubank (2022)

**Objetivo da Aula:**
Inaugurar o Papers Club estabelecendo sua proposta e dinâmica; capacitar o time a buscar e ler artigos científicos com eficiência; compreender o mecanismo de atenção e a arquitetura Transformer como base de todos os LLMs modernos; e ver como essa arquitetura já é usada em fintechs e bancos.

**Tópicos Abordados:**

*Bloco 1 — Apresentação do Papers Club (10 min)*
- O que é o Papers Club e por que foi criado
- Objetivo: construir o hábito de pesquisa aplicada no time de dados de crédito
- Dinâmica das aulas: leitura prévia individual → debate coletivo em aula
- Frequência, canais de comunicação e forma de sugestão de papers futuros

*Bloco 2 — Como Buscar e Ler Artigos Científicos (10 min)*
- Onde encontrar papers: arXiv, Google Scholar, Semantic Scholar, Papers With Code
- Método de leitura eficiente: abstract → conclusão → metodologia → detalhes
- Leitura guiada ao vivo: demonstração com *Attention is All You Need*

*Bloco 3 — Conteúdo do Paper: Attention is All You Need (15 min)*
- Contexto histórico: limitações de RNNs e LSTMs (sequencialidade, vanishing gradient)
- A proposta: arquitetura Transformer baseada inteiramente em self-attention
- Componentes centrais: encoder/decoder, multi-head attention, positional encoding
- Por que foi revolucionário: paralelização, escalabilidade, generalização
- Impacto direto: base de GPT, BERT, Gemini, Claude, Llama e todos os LLMs modernos

*Bloco 4 — Ponte com o Dia a Dia do Banco (10 min)*
- Apresentação do paper da Nubank: uso de Transformers para modelagem de hábitos de gastos
- Como a sequência de transações financeiras equivale a uma "frase" que o modelo aprende a interpretar
- Conexão com aplicações bancárias: scoring de crédito comportamental, detecção de anomalias, personalização

**Conexão com o Dia a Dia Bancário:**
Transações financeiras têm estrutura sequencial e contextual — exatamente o que Transformers foram desenhados para capturar. O histórico de pagamentos de um cliente é uma sequência que carrega padrões de comportamento tão ricos quanto uma frase em linguagem natural.

**Pergunta para Debate:**
> Se o Transformer consegue aprender padrões em sequências de palavras, que outros tipos de sequências no banco poderiam ser modeladas dessa forma? Quais dados transacionais do nosso contexto se beneficiariam mais dessa abordagem?

---

### Aula 2 — Embeddings: Como Máquinas Representam Significado

**Papers abordados:**
- *Efficient Estimation of Word Representations in Vector Space* — Mikolov et al. (2013) [Word2Vec]
- *Sentence-BERT: Sentence Embeddings using Siamese BERT-Networks* — Reimers & Gurevych (2019)

**Objetivo da Aula:**
Compreender o que são embeddings, como evoluíram de representações de palavras para representações contextuais de sentenças e documentos, e por que são o motor de busca semântica, similaridade e RAG.

**Tópicos Abordados:**
- O problema de representar texto como número: de one-hot vectors a espaços vetoriais densos
- Word2Vec: a ideia central — "você conhece uma palavra pela companhia que ela mantém" (CBOW e Skip-gram)
- Propriedades geométricas dos embeddings: analogias vetoriais e vizinhança semântica
- Limitação do Word2Vec: embeddings estáticos, sem contexto ("banco" financeiro vs. "banco" de praça)
- Sentence-BERT: embeddings de sentenças inteiras, contextuais e comparáveis por similaridade de cosseno
- Embeddings além do texto: embeddings de usuários, produtos, transações e grafos

**Conexão com o Dia a Dia Bancário:**
- Busca semântica em bases de normas e regulatórios internos (buscar "inadimplência" e encontrar documentos com "default" ou "atraso de pagamento")
- Embeddings de clientes para segmentação comportamental e detecção de perfis similares
- Fundação técnica para RAG (Aula 6): documentos precisam ser convertidos em embeddings para serem recuperados
- Detecção de duplicatas e fraudes documentais por similaridade vetorial

**Pergunta para Debate:**
> Se pudéssemos criar um embedding para cada cliente do banco — com base em comportamento transacional, não apenas texto — o que esse vetor deveria capturar? Quais dimensões seriam mais relevantes para a concessão de crédito?

---

### Aula 3 — LLMs em Escala: O Momento em que Tudo Mudou

**Paper abordado:**
- *Language Models are Few-Shot Learners* — Brown et al. (2020) [GPT-3]

**Objetivo da Aula:**
Entender o que acontece quando um Transformer é treinado em escala massiva de dados e parâmetros; compreender o conceito de emergência e capacidades não-treinadas explicitamente; e discutir as implicações para uso em contexto empresarial.

**Tópicos Abordados:**
- O salto de GPT-2 para GPT-3: de 1,5B para 175B parâmetros e o que muda qualitativamente
- Few-shot, one-shot e zero-shot learning: a capacidade de aprender tarefas apenas com exemplos no prompt
- Propriedades emergentes: por que modelos grandes "aparecem" com capacidades que modelos menores não têm
- In-context learning vs. fine-tuning: diferenças, trade-offs e quando usar cada abordagem
- Limitações estruturais: ausência de memória persistente, corte de conhecimento, custo computacional
- O modelo como "motor de completude de padrões" — implicações para confiabilidade e governança

**Conexão com o Dia a Dia Bancário:**
- Automatização de análise de documentos (contratos, relatórios, petições) sem treinamento específico
- Classificação de intenções em atendimento ao cliente com poucos exemplos rotulados
- Geração assistida de justificativas de decisões de crédito (explicabilidade regulatória)
- Risco: o modelo não sabe o que não sabe — introdução ao problema de alucinação (antecipa Aula 5)

**Pergunta para Debate:**
> Um modelo few-shot poderoso como o GPT-3 pode classificar propostas de crédito apenas com exemplos no prompt, sem treinamento específico. Quais seriam os riscos e os benefícios dessa abordagem no contexto do banco? O que a regulação (Resolução CMN 4.557, BACEN) diria sobre isso?

---

### Aula 4 — Engenharia de Prompts: Instruindo Modelos com Precisão

**Papers abordados:**
- *Chain-of-Thought Prompting Elicits Reasoning in Large Language Models* — Wei et al. (2022)
- *Large Language Models are Zero-Shot Reasoners* — Kojima et al. (2022)

**Objetivo da Aula:**
Dominar as principais técnicas de engenharia de prompts — especialmente Chain-of-Thought — e entender por que a *forma* como se instrui um LLM impacta dramaticamente a qualidade da resposta.

**Tópicos Abordados:**
- O que é engenharia de prompts e por que é uma habilidade de engenharia, não apenas de comunicação
- Zero-shot vs. few-shot prompting: quando e como usar exemplos no prompt
- Chain-of-Thought (CoT): fazer o modelo "mostrar o raciocínio" antes da resposta
- Zero-shot CoT: o efeito surpreendente de apenas adicionar "Let's think step by step"
- Técnicas complementares: role prompting, output formatting, delimitadores e instruções negativas
- Limitações: sensibilidade à formulação, inconsistência entre execuções, risco de over-fitting ao prompt

**Conexão com o Dia a Dia Bancário:**
- Prompts bem estruturados para extração de dados de contratos e documentos jurídicos
- CoT aplicado à geração de pareceres de crédito: o modelo explicita critérios antes de recomendar
- Padronização de prompts como artefato de engenharia: versionamento, testes A/B, documentação
- Prompts como camada de controle de comportamento do modelo — relevante para compliance e auditoria

**Pergunta para Debate:**
> Se você precisasse criar um prompt para que um LLM analisasse uma proposta de crédito e gerasse um parecer justificado, quais instruções incluiria? O que poderia dar errado e como você estruturaria o prompt para mitigar isso?

---

### Aula 5 — Alucinações: Quando o Modelo Inventa com Confiança

**Papers abordados:**
- *Survey of Hallucination in Natural Language Generation* — Ji et al. (2023)
- *TruthfulQA: Measuring How Models Mimic Human Falsehoods* — Lin et al. (2022)

**Objetivo da Aula:**
Compreender tecnicamente por que LLMs alucinam, como detectar e mensurar esse comportamento, e quais estratégias de mitigação são aplicáveis — especialmente em contextos de alto risco como o bancário.

**Tópicos Abordados:**
- Definição de alucinação: fidelidade ao contexto vs. fidelidade ao mundo real
- Taxonomia: intrínseca (contradiz a fonte) vs. extrínseca (adiciona informação não verificável)
- Causas técnicas: maximização de verossimilhança, viés de treinamento, ausência de mecanismo de incerteza
- TruthfulQA: como o benchmark revelou que modelos maiores podem ser *mais* convincentemente incorretos
- Métricas de detecção: FactScore, SelfCheckGPT, consistência entre múltiplas gerações
- Estratégias de mitigação: RAG (Aula 6), verificação externa, calibração de temperatura, human-in-the-loop

**Conexão com o Dia a Dia Bancário:**
- Risco crítico: um LLM que "cria" jurisprudência, taxas ou cláusulas contratuais inexistentes
- Implicações regulatórias: relatórios com dados alucinados podem gerar passivo legal e regulatório
- Pipeline de validação: toda saída de LLM em contexto produtivo precisa de camada de verificação
- Design de sistemas seguros: quando *não* usar LLMs generativos sem supervisão humana

**Pergunta para Debate:**
> Em quais processos do nosso banco o risco de alucinação seria inaceitável sem supervisão humana? Como desenharia um fluxo de aprovação ou validação que mantivesse a eficiência sem abrir mão da confiabilidade?

---

### Aula 6 — RAG: Conectando LLMs ao Conhecimento Privado e Atualizado

**Paper abordado:**
- *Retrieval-Augmented Generation for Knowledge-Intensive NLP Tasks* — Lewis et al. (2020)

**Objetivo da Aula:**
Entender a arquitetura RAG como solução para os dois principais problemas de LLMs em produção: conhecimento desatualizado e alucinação por falta de contexto; e ser capaz de projetar um pipeline RAG básico para casos de uso bancários.

**Tópicos Abordados:**
- O problema que RAG resolve: LLMs têm corte de conhecimento e não acessam dados privados
- Arquitetura RAG: retriever (busca vetorial) + reader (LLM gerador) — o paper original de Lewis et al.
- Pipeline passo a passo: ingestão de documentos → chunking → embedding → vector store → retrieval → geração
- Dense Passage Retrieval (DPR) vs. BM25: busca semântica vs. busca por palavras-chave
- Avaliação de RAG: fidelidade ao contexto recuperado, relevância da recuperação, qualidade da geração
- RAG vs. Fine-tuning: quando usar cada abordagem; RAG para conhecimento dinâmico, fine-tuning para estilo/comportamento

**Conexão com o Dia a Dia Bancário:**
- Assistente interno que responde perguntas com base em políticas de crédito, manuais e normativos internos
- Chatbot de compliance que cita literalmente o trecho relevante da regulação antes de responder
- RAG sobre base de clientes: recuperar histórico e gerar resumo contextualizado para analistas
- Ingestão de documentos jurídicos (contratos, escrituras, garantias) e consulta em linguagem natural

**Pergunta para Debate:**
> Se fôssemos construir um assistente RAG sobre a base de normativos do banco, quais seriam os principais desafios técnicos e de governança? Como garantiríamos que o modelo cite apenas o que está nos documentos oficiais?

---

### Aula 7 — Agentes de IA: LLMs que Planejam, Agem e Iterem

**Papers abordados:**
- *ReAct: Synergizing Reasoning and Acting in Language Models* — Yao et al. (2023)
- *Toolformer: Language Models Can Teach Themselves to Use Tools* — Schick et al. (2023)

**Objetivo da Aula:**
Compreender o que são agentes de IA baseados em LLMs, como o paradigma ReAct conecta raciocínio e ação em loops iterativos, e como agentes podem orquestrar ferramentas externas — fechando o ciclo conceitual do programa com uma visão da fronteira atual.

**Tópicos Abordados:**
- Limitações de LLMs passivos: geram texto, mas não agem no mundo
- O paradigma de agentes: observe → pense → aja → observe (loop ReAct)
- ReAct: intercalação de *Reasoning traces* e *Actions* — o modelo pensa em voz alta e age
- Toolformer: como treinar modelos para decidirem autonomamente quando e como usar APIs externas
- Componentes de um agente: memória (curto/longo prazo), planejamento, uso de ferramentas, reflexão
- Frameworks modernos: LangChain, LlamaIndex, CrewAI — o que constroem sobre esses papers
- Riscos e controles: agentes com acesso a sistemas reais exigem guardrails rígidos

**Conexão com o Dia a Dia Bancário:**
- Agente de análise de crédito: consulta bureau, recupera política interna via RAG, calcula score e gera parecer
- Agente de monitoramento de fraude: detecta padrão anômalo, consulta regras, aciona bloqueio e notifica
- Agente de onboarding: coleta documentos, valida via OCR/LLM, preenche sistemas e gera checklist de pendências
- Reflexão sobre governança: quem é responsável pela decisão de um agente autônomo em contexto regulado?

**Pergunta para Debate:**
> Imagine um agente de IA com acesso ao sistema de crédito do banco. Quais ações você permitiria que ele tomasse de forma autônoma, quais exigiriam aprovação humana, e quais seriam completamente vedadas? Como esse design reflete os princípios de IA responsável?

---

## Recursos Complementares para o Time

| Recurso | Link | Uso Recomendado |
|---------|------|-----------------|
| arXiv (cs.CL / cs.AI) | arxiv.org | Descoberta de papers novos |
| Papers With Code | paperswithcode.com | Papers + implementações abertas |
| Semantic Scholar | semanticscholar.org | Busca com grafo de citações |
| The Batch (DeepLearning.AI) | deeplearning.ai/the-batch | Newsletter semanal de IA |
| Hugging Face Blog | huggingface.co/blog | Posts técnicos aplicados |
