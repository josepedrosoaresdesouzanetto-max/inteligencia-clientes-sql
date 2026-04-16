# Arquitetura do Projeto

## Visão geral

Este repositório foi estruturado como um pequeno motor analítico de carteira. A ideia não é apenas armazenar clientes, mas transformar uma base bruta em uma camada interpretável para priorização comercial.

## Camadas

### 1. Dados de origem

Arquivo: `dados/clientes.csv`

Contém a base sintética de clientes, com variáveis suficientes para avaliar:

- valor gerado
- frequência de uso
- maturidade do relacionamento
- risco de esfriamento
- aderência a ações comerciais

### 2. Camada transacional mínima

Arquivo: `sql/01_criacao_tabelas.sql`

Cria a tabela `clientes`, com tipos simples e restrições básicas para preservar coerência do dataset.

Arquivo: `sql/02_carga_ou_insercao.sql`

Carrega os registros na tabela principal. O CSV e o script de carga representam a mesma base, o que facilita inspeção manual e execução direta.

### 3. Camada exploratória

Arquivo: `sql/03_consultas_exploratorias.sql`

Ajuda a entender rapidamente a carteira antes da modelagem analítica:

- concentração de valor por categoria
- comportamento por faixa salarial
- clientes mais relevantes em volume
- perfis com mais sinais de fricção

### 4. Camada de regras de negócio

Arquivo: `sql/04_regras_de_negocio.sql`

Cria a view `vw_clientes_metricas`, que funciona como uma camada semântica intermediária. Nela ficam métricas derivadas e flags que tornam a próxima etapa mais legível.

Principais elementos dessa camada:

- percentual de utilização do limite
- limite disponível
- ticket médio
- transações por mês ativo
- flag de cartão premium
- flag de premium subutilizado
- flag de potencial de upgrade

### 5. Camada de score e segmentação

Arquivo: `sql/05_score_e_segmentacao.sql`

Cria a view `vw_clientes_score_segmentacao`, que concentra:

- componentes de score
- scores finais por eixo
- score geral de prioridade
- segmento do cliente
- recomendação de ação

Essa separação ajuda a manter o score auditável. Em vez de um número final opaco, o projeto mostra como cada decisão foi formada.

### 6. Camada de consumo analítico

Arquivos:

- `sql/06_consultas_estrategicas.sql`
- `sql/07_relatorio_final.sql`

São consultas já pensadas como produto analítico:

- listas priorizadas
- cortes por categoria
- leitura de oportunidade comercial
- resumo executivo por segmento e ação recomendada

## Decisões de modelagem

### Uma tabela base e duas views analíticas

Para este escopo, uma modelagem enxuta faz mais sentido do que criar várias tabelas artificiais. O foco está em mostrar pensamento analítico, clareza da regra e organização do raciocínio.

### Score separado por eixo

O projeto evita misturar tudo em um único score desde o início. Primeiro calcula:

- relacionamento
- risco de evasão
- oportunidade comercial

Depois combina esses eixos em um score geral de prioridade.

### Segmentação por precedência

Os segmentos seguem uma ordem intencional. Isso evita conflitos como:

- um cliente premium subutilizado ser tratado apenas como estável
- um cliente em risco ser mascarado por bom histórico passado
- um cliente elegível para upgrade cair em um grupo genérico

## Fluxo de execução

1. criar tabela
2. carregar base
3. explorar a carteira
4. gerar métricas derivadas
5. calcular score e segmento
6. executar consultas estratégicas e relatório final

## Qualidade buscada

- legibilidade antes de esperteza
- regras explícitas antes de abstrações frágeis
- reprodutibilidade simples
- consistência entre narrativa de negócio e resultado final
