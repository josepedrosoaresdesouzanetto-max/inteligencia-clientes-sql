# Arquitetura do Projeto

## Visão Geral

O repositório foi reorganizado para funcionar como um pequeno sistema analítico de inteligência de clientes, com separação clara entre dado bruto, derivação de atributos, score, segmentação e consumo por negócio.

O objetivo não é apenas classificar clientes. A proposta é manter uma arquitetura em que seja possível explicar:

- qual dado entra em cada regra
- qual parte é sinal de origem e qual parte é decisão do projeto
- como a segmentação final foi formada
- onde existem riscos de interpretação

## Camadas

### 1. Dado de Origem

Arquivo: `dados/base_inteligencia_clientes_empresarial_1000.csv`

Essa é a base oficial do projeto. Ela combina:

- atributos cadastrais
- perfil geográfico
- comportamento transacional
- sinais de relacionamento
- flags auxiliares de negócio
- um segmento base simulado para benchmark

### 2. Tabela Base

Arquivo: `sql/01_criacao_tabelas.sql`

Cria a tabela `clientes`, aderente ao schema do CSV oficial, com restrições básicas de integridade para:

- chaves
- faixas numéricas
- coerência de limite
- presença de colunas centrais para score e segmentação

### 3. Carga

Arquivo: `sql/02_carga_ou_insercao.sql`

Mantém o CSV como ativo principal e documenta a importação para SQLite via `.import`. A carga não replica 1.000 linhas em `INSERT` manual porque o valor do projeto está na base oficial e na modelagem, e não em duplicar o dataset dentro do SQL.

### 4. Regras de Negócio

Arquivo: `sql/04_regras_de_negocio.sql`

Cria a view `vw_clientes_regras_negocio`, que concentra:

- métricas recalculadas para auditoria de coerência
- flags binários para investimento, empréstimo, uso do limite e maturidade
- faixas de recência, utilização e relacionamento
- sinais auxiliares do projeto para cliente premium subutilizado e potencial de upgrade

Essa camada reduz duplicação e torna a etapa de score mais auditável.

### 5. Score e Segmentação

Arquivo: `sql/05_score_e_segmentacao.sql`

Cria a view `vw_clientes_score_segmentacao` com quatro blocos:

- componentes do score de relacionamento
- componentes do score de risco de evasão
- componentes do score de oportunidade comercial
- consolidação final de segmento, prioridade comercial e recomendação de ação

O desenho evita sobrepor os sinais da base ao score do projeto. Os campos nativos `score_relacionamento`, `potencial_upgrade_flag`, `risco_evasao_sinal` e `segmento_base_simulado` entram como referência ou reforço, e não como verdade final.

### 6. Views Finais

Arquivo: `sql/07_views_finais.sql`

Expande a camada final em produtos de consumo:

- `vw_clientes_prioridade_comercial`
- `vw_distribuicao_segmentos_finais`
- `vw_benchmark_segmentacao`

Essas views facilitam o uso por Comercial, CRM e revisão analítica.

### 7. Consumo e Relatório

Arquivos:

- `sql/06_consultas_estrategicas.sql`
- `sql/08_relatorio_final.sql`

As consultas foram organizadas para responder perguntas de negócio reais, com foco em:

- priorização da carteira
- risco de evasão
- upgrade
- ativação premium
- distribuição regional
- coerência entre segmento calculado e benchmark

## Decisões de Modelagem

### Manter a Base Denormalizada

Para este escopo, a base denormalizada é adequada. O foco do projeto está em analytics engineering e leitura de negócio, e não em reproduzir um modelo transacional altamente normalizado sem ganho analítico real.

### Separar o Score da Base do Score do Projeto

Como o CSV já traz `score_relacionamento`, a arquitetura distingue:

- score nativo da base
- score relacional recalculado pelo projeto

Isso evita misturar fonte e saída na mesma semântica.

### Segmentar por Precedência

A ordem de decisão foi desenhada para evitar conflitos lógicos, por exemplo:

- um cliente em risco não deve ser priorizado automaticamente para upsell
- um cliente premium subutilizado não deve desaparecer dentro do grupo estável
- um cliente com forte potencial de upgrade não deve ser tratado apenas como alto potencial

## Fluxo Recomendado

1. criar a tabela base
2. importar o CSV oficial
3. executar as consultas exploratórias
4. criar a camada de regras de negócio
5. calcular score e segmento final
6. criar as views finais
7. executar as consultas estratégicas e o relatório consolidado
