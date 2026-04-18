# Inteligencia de Clientes em SQL

Projeto autoral de analytics engineering para priorizacao comercial, segmentacao estrategica e leitura de risco em carteira de clientes.

O repositorio foi refatorado para usar como ativo central a base oficial `dados/base_inteligencia_clientes_empresarial_1000.csv`, com 1000 clientes e sinais analiticos suficientes para construir um motor de score auditavel, comparavel e util para negocio.

## Problema de negocio

Times comerciais e de CRM raramente precisam de "um ranking unico de clientes". Eles precisam separar:

- quem sustenta valor recorrente e merece gestao dedicada
- quem esta esfriando e exige acao de retencao
- quem tem espaco real para upgrade ou ativacao
- onde a carteira concentra oportunidade por regiao, canal e categoria

Este projeto trata esse problema com SQL legivel, regras explicitas e segmentacao com precedencia definida.

## Base oficial

O projeto usa exclusivamente:

- `dados/base_inteligencia_clientes_empresarial_1000.csv`

A base antiga `clientes.csv` foi removida do fluxo principal. Toda a modelagem, documentacao e consultas agora assumem a estrutura e o vocabulario da base oficial, incluindo colunas como:

- `renda_mensal_estimada`
- `cidade`
- `regiao`
- `canal_preferencial`
- `dias_desde_ultima_transacao`
- `score_relacionamento`
- `potencial_upgrade_flag`
- `risco_evasao_sinal`
- `segmento_base_simulado`

## O que o projeto entrega

- tabela base coerente com o CSV oficial
- camada semantica de regras de negocio e features derivadas
- score proprietario separado em relacionamento, risco e oportunidade
- segmentacao final com precedencia explicita
- views de consumo para operacao comercial e benchmark analitico
- consultas estrategicas para leitura de carteira
- documentacao tecnica orientada a decisao, nao apenas descritiva

## Estrutura do repositorio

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

## Arquitetura analitica

O projeto foi organizado em cinco camadas:

1. Base: tabela `clientes` aderente ao schema do CSV oficial.
2. Carga: importacao do CSV oficial para SQLite.
3. Regras de negocio: view `vw_clientes_regras_negocio` com features derivadas, validacoes de coerencia e flags auxiliares.
4. Score e segmentacao: view `vw_clientes_score_segmentacao` com scores proprietarios, segmento final e recomendacao.
5. Consumo: views finais, consultas estrategicas e relatorio executivo.

## Logica analitica

O desenho evita confiar cegamente em colunas derivadas da propria base. Por isso:

- `score_relacionamento` da base entra como sinal auxiliar, nao como score final do projeto
- `potencial_upgrade_flag` entra como reforco de oportunidade, nao como classificacao final automatica
- `risco_evasao_sinal` entra como fator de risco, mas nao substitui recencia, inatividade e queda de atividade
- `segmento_base_simulado` e usado como benchmark de coerencia, nao como rotulo definitivo

Scores finais calculados:

- `score_relacionamento_projeto`
- `score_risco_evasao_projeto`
- `score_oportunidade_comercial_projeto`
- `score_prioridade_geral`

Segmentos finais produzidos:

- `Cliente estrategico`
- `Cliente de alto potencial`
- `Cliente estavel`
- `Cliente em atencao`
- `Cliente com risco de evasao`
- `Cliente premium subutilizado`
- `Cliente com potencial de upgrade`

O projeto tambem cria uma leitura operacional adicional de prioridade:

- `Alta prioridade comercial`
- `Media prioridade comercial`
- `Baixa prioridade comercial`

## Perguntas de negocio respondidas

- Quais clientes tem maior score geral?
- Quais clientes devem ser priorizados pela equipe comercial?
- Quais clientes combinam alto valor e baixo risco?
- Quais clientes concentram maior risco de evasao?
- Quais clientes premium estao subutilizando o limite?
- Quais clientes tem potencial de upgrade?
- Quais regioes concentram mais clientes estrategicos?
- Quais perfis combinam alto limite e baixa utilizacao?
- Como a carteira se distribui por segmento final?
- Quao coerente esta a segmentacao final versus o `segmento_base_simulado`?

## Como executar

Forma mais simples:

```bash
python run_project.py
```

Esse comando:

- cria o banco local `inteligencia_clientes.db`
- carrega `dados/base_inteligencia_clientes_empresarial_1000.csv`
- monta as views analiticas finais
- imprime um resumo curto de validacao no terminal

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

Ordem analitica do projeto:

1. `sql/01_criacao_tabelas.sql`
2. `sql/02_carga_ou_insercao.sql`
3. `sql/03_consultas_exploratorias.sql`
4. `sql/04_regras_de_negocio.sql`
5. `sql/05_score_e_segmentacao.sql`
6. `sql/06_consultas_estrategicas.sql`
7. `sql/07_views_finais.sql`
8. `sql/08_relatorio_final.sql`

## Diferenciais tecnicos

- refatoracao orientada por base oficial, nao por dataset de exemplo pequeno
- score proprietario com pesos e precedencia explicitos
- uso critico dos sinais nativos do CSV em vez de reproducao automatica dos rotulos de origem
- comparacao entre segmento calculado e segmento base simulado
- queries com foco em uso por comercial, CRM e inteligencia de carteira
- documentacao que explica decisoes, assuncoes e riscos interpretativos

## Leitura recomendada

- [Arquitetura](docs/arquitetura_do_projeto.md)
- [Logica do Score](docs/logica_do_score.md)
- [Perguntas de Negocio](docs/perguntas_de_negocio.md)
- [Dicionario de Dados](docs/dicionario_de_dados.md)
- [Validacoes e Assuncoes](docs/validacoes_e_assuncoes.md)
- [Exemplos de Saida](resultados/exemplos_de_saida.md)
