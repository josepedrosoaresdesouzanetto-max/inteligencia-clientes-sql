# Inteligência de Clientes em SQL

Projeto autoral de analytics engineering voltado à priorização comercial, à segmentação estratégica e à leitura de risco da carteira de clientes.

O repositório foi refatorado para usar como ativo central a base oficial `dados/base_inteligencia_clientes_empresarial_1000.csv`, com 1.000 clientes e sinais analíticos suficientes para sustentar um motor de score auditável, comparável e útil para o negócio.

## Problema de Negócio

Times comerciais e de CRM raramente precisam de um único ranking de clientes. Na prática, precisam distinguir:

- quem sustenta valor recorrente e merece gestão dedicada
- quem está esfriando e exige ação de retenção
- quem tem espaço real para upgrade ou ativação
- onde a carteira concentra oportunidade por região, canal e categoria

Este projeto trata esse problema com SQL legível, regras explícitas e segmentação com precedência definida.

## Base Oficial

O projeto usa exclusivamente:

- `dados/base_inteligencia_clientes_empresarial_1000.csv`

A base antiga `clientes.csv` foi removida do fluxo principal. Toda a modelagem, a documentação e as consultas agora assumem a estrutura e o vocabulário da base oficial, incluindo colunas como:

- `renda_mensal_estimada`
- `cidade`
- `regiao`
- `canal_preferencial`
- `dias_desde_ultima_transacao`
- `score_relacionamento`
- `potencial_upgrade_flag`
- `risco_evasao_sinal`
- `segmento_base_simulado`

## O Que o Projeto Entrega

- tabela base coerente com o CSV oficial
- camada semântica de regras de negócio e atributos derivados
- score proprietário separado em relacionamento, risco e oportunidade
- segmentação final com precedência explícita
- views de consumo para operação comercial e benchmark analítico
- consultas estratégicas para leitura da carteira
- documentação técnica orientada à decisão, e não apenas à descrição do projeto

## Estrutura do Repositório

```text
inteligencia-clientes-sql/
|-- README.md
|-- AGENTS.md
|-- run_project.py
|-- dados/
|   `-- base_inteligencia_clientes_empresarial_1000.csv
|-- docs/
|   |-- arquitetura_do_projeto.md
|   |-- dicionario_de_dados.md
|   |-- logica_do_score.md
|   |-- perguntas_de_negocio.md
|   `-- validacoes_e_assuncoes.md
|-- resultados/
|   `-- exemplos_de_saida.md
`-- sql/
    |-- 01_criacao_tabelas.sql
    |-- 02_carga_ou_insercao.sql
    |-- 03_consultas_exploratorias.sql
    |-- 04_regras_de_negocio.sql
    |-- 05_score_e_segmentacao.sql
    |-- 06_consultas_estrategicas.sql
    |-- 07_views_finais.sql
    `-- 08_relatorio_final.sql
```

## Arquitetura Analítica

O projeto foi organizado em cinco camadas:

1. Base: tabela `clientes` aderente ao schema do CSV oficial.
2. Carga: importação do CSV oficial para SQLite.
3. Regras de negócio: view `vw_clientes_regras_negocio` com atributos derivados, validações de coerência e flags auxiliares.
4. Score e segmentação: view `vw_clientes_score_segmentacao` com scores proprietários, segmento final e recomendação de ação.
5. Consumo: views finais, consultas estratégicas e relatório executivo.

## Lógica Analítica

O desenho evita confiar cegamente em colunas derivadas da própria base. Por isso:

- `score_relacionamento` da base entra como sinal auxiliar, e não como score final do projeto
- `potencial_upgrade_flag` entra como reforço de oportunidade, e não como classificação final automática
- `risco_evasao_sinal` entra como fator de risco, mas não substitui recência, inatividade e queda de atividade
- `segmento_base_simulado` é usado como benchmark de coerência, e não como rótulo definitivo

Scores finais calculados:

- `score_relacionamento_projeto`
- `score_risco_evasao_projeto`
- `score_oportunidade_comercial_projeto`
- `score_prioridade_geral`

Segmentos finais produzidos:

- `Cliente estratégico`
- `Cliente de alto potencial`
- `Cliente estável`
- `Cliente em atenção`
- `Cliente com risco de evasão`
- `Cliente premium subutilizado`
- `Cliente com potencial de upgrade`

O projeto também cria uma leitura operacional adicional de prioridade:

- `Alta prioridade comercial`
- `Média prioridade comercial`
- `Baixa prioridade comercial`

## Perguntas de Negócio Respondidas

- Quais clientes têm maior score geral?
- Quais clientes devem ser priorizados pela equipe comercial?
- Quais clientes combinam alto valor e baixo risco?
- Quais clientes concentram maior risco de evasão?
- Quais clientes premium estão subutilizando o limite?
- Quais clientes têm potencial de upgrade?
- Quais regiões concentram mais clientes estratégicos?
- Quais perfis combinam alto limite e baixa utilização?
- Como a carteira se distribui por segmento final?
- Quão coerente está a segmentação final em relação ao `segmento_base_simulado`?

## Como Executar

Forma mais simples:

```bash
python run_project.py
```

Esse comando:

- cria o banco local `inteligencia_clientes.db`
- carrega `dados/base_inteligencia_clientes_empresarial_1000.csv`
- monta as views analíticas finais
- imprime um resumo curto de validação no terminal

Se quiser gerar o banco em outro local:

```bash
python run_project.py --db-path resultados/inteligencia_clientes.db
```

Alternativa manual com `sqlite3` CLI:

```bash
sqlite3 inteligencia_clientes.db ".read sql/01_criacao_tabelas.sql"
sqlite3 inteligencia_clientes.db ".read sql/02_carga_ou_insercao.sql"
sqlite3 inteligencia_clientes.db ".read sql/04_regras_de_negocio.sql"
sqlite3 inteligencia_clientes.db ".read sql/05_score_e_segmentacao.sql"
sqlite3 inteligencia_clientes.db ".read sql/07_views_finais.sql"
sqlite3 inteligencia_clientes.db ".read sql/08_relatorio_final.sql"
```

Ordem analítica do projeto:

1. `sql/01_criacao_tabelas.sql`
2. `sql/02_carga_ou_insercao.sql`
3. `sql/03_consultas_exploratorias.sql`
4. `sql/04_regras_de_negocio.sql`
5. `sql/05_score_e_segmentacao.sql`
6. `sql/06_consultas_estrategicas.sql`
7. `sql/07_views_finais.sql`
8. `sql/08_relatorio_final.sql`

## Diferenciais Técnicos

- refatoração orientada pela base oficial, e não por um dataset pequeno de exemplo
- score proprietário com pesos e precedência explícitos
- uso crítico dos sinais nativos do CSV, em vez de reprodução automática dos rótulos de origem
- comparação entre o segmento calculado e o segmento base simulado
- queries com foco em uso por Comercial, CRM e inteligência de carteira
- documentação que explica decisões, premissas e riscos interpretativos

## Leitura Recomendada

- [Arquitetura do Projeto](docs/arquitetura_do_projeto.md)
- [Lógica do Score](docs/logica_do_score.md)
- [Perguntas de Negócio](docs/perguntas_de_negocio.md)
- [Dicionário de Dados](docs/dicionario_de_dados.md)
- [Validações e Assunções](docs/validacoes_e_assuncoes.md)
- [Exemplos de Saída](resultados/exemplos_de_saida.md)
