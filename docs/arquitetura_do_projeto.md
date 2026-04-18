# Arquitetura do Projeto

## Visao geral

O repositorio foi reorganizado para funcionar como um pequeno sistema analitico de inteligencia de clientes, com separacao clara entre dado bruto, feature derivation, score, segmentacao e consumo por negocio.

O objetivo nao e apenas classificar clientes. O objetivo e manter uma arquitetura em que seja possivel explicar:

- qual dado entra em cada regra
- qual parte e sinal de origem e qual parte e decisao do projeto
- como a segmentacao final foi formada
- onde existem riscos de interpretacao

## Camadas

### 1. Dado de origem

Arquivo: `dados/base_inteligencia_clientes_empresarial_1000.csv`

Essa e a base oficial do projeto. Ela combina:

- atributos cadastrais
- perfil geografico
- comportamento transacional
- sinais de relacionamento
- flags auxiliares de negocio
- um segmento base simulado para benchmark

### 2. Tabela base

Arquivo: `sql/01_criacao_tabelas.sql`

Cria a tabela `clientes` aderente ao schema do CSV oficial, com restricoes basicas de integridade para:

- chaves
- faixas numericas
- coerencia de limite
- presenca de colunas centrais para score e segmentacao

### 3. Carga

Arquivo: `sql/02_carga_ou_insercao.sql`

Mantem o CSV como ativo principal e documenta a importacao para SQLite via `.import`. A carga nao replica 1000 linhas em `INSERT` manual porque o valor do projeto esta na base oficial e na modelagem, nao em duplicar o dataset dentro do SQL.

### 4. Regras de negocio

Arquivo: `sql/04_regras_de_negocio.sql`

Cria a view `vw_clientes_regras_negocio`, que concentra:

- metricas recalculadas para auditoria de coerencia
- flags binarios para investimento, emprestimo, uso de limite e maturidade
- buckets de recencia, utilizacao e relacionamento
- sinais auxiliares do projeto para premium subutilizado e potencial de upgrade

Essa camada reduz duplicacao e torna a etapa de score mais auditavel.

### 5. Score e segmentacao

Arquivo: `sql/05_score_e_segmentacao.sql`

Cria a view `vw_clientes_score_segmentacao` com quatro blocos:

- componentes de score de relacionamento
- componentes de risco de evasao
- componentes de oportunidade comercial
- consolidacao final de segmento, prioridade comercial e recomendacao

O desenho evita sobrepor os sinais da base ao score do projeto. Os campos nativos `score_relacionamento`, `potencial_upgrade_flag`, `risco_evasao_sinal` e `segmento_base_simulado` entram como referencia ou reforco, nao como verdade final.

### 6. Views finais

Arquivo: `sql/07_views_finais.sql`

Expande a camada final em produtos de consumo:

- `vw_clientes_prioridade_comercial`
- `vw_distribuicao_segmentos_finais`
- `vw_benchmark_segmentacao`

Essas views facilitam o uso por comercial, CRM e revisao analitica.

### 7. Consumo e relatorio

Arquivos:

- `sql/06_consultas_estrategicas.sql`
- `sql/08_relatorio_final.sql`

As consultas foram organizadas para responder perguntas de negocio reais, com foco em:

- priorizacao de carteira
- risco
- upgrade
- ativacao premium
- distribuicao regional
- coerencia entre segmento calculado e benchmark

## Decisoes de modelagem

### Manter a base denormalizada

Para este escopo, a base denormalizada e adequada. O foco do projeto esta em analytics engineering e leitura de negocio, nao em reproduzir um modelo transacional altamente normalizado sem ganho analitico real.

### Separar score base de score do projeto

Como o CSV ja traz `score_relacionamento`, a arquitetura distingue:

- score nativo da base
- score relacional recalculado pelo projeto

Isso evita misturar fonte e output na mesma semantica.

### Segmentar por precedencia

A ordem de decisao foi desenhada para evitar conflitos logicos, por exemplo:

- um cliente em risco nao deve ser priorizado automaticamente para upsell
- um cliente premium subutilizado nao deve desaparecer dentro do grupo estavel
- um cliente com forte potencial de upgrade nao deve ser tratado como apenas "alto potencial"

## Fluxo recomendado

1. criar tabela base
2. importar o CSV oficial
3. executar consultas exploratorias
4. criar a camada de regras de negocio
5. calcular score e segmento final
6. criar views finais
7. executar consultas estrategicas e relatorio consolidado
