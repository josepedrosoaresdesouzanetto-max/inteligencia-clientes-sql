# Motor Analítico de Priorização de Clientes em SQL

Projeto autoral de inteligência analítica para priorização de carteira, segmentação estratégica e identificação de risco de evasão e oportunidade comercial.

## Contexto

Uma empresa com carteira relevante de clientes não precisa apenas saber quem compra mais. Ela precisa distinguir quem sustenta valor recorrente, quem está esfriando, quem exige ação preventiva e quem pode responder bem a uma oferta comercial.

Este projeto simula esse cenário com um motor analítico construído em SQL, com regras de negócio explícitas, score próprio e consultas voltadas para tomada de decisão.

## Objetivo

Construir uma camada analítica clara e defensável para responder perguntas como:

- quais clientes merecem gestão prioritária
- quais clientes apresentam maior risco de evasão
- quais perfis combinam valor atual com potencial comercial
- quais cartões premium estão subutilizados
- quais clientes deveriam entrar em fila de upgrade

## O que este projeto entrega

- base plausível de clientes em `CSV`
- estrutura de repositório organizada por etapa analítica
- métricas derivadas de comportamento e relacionamento
- score separado em relacionamento, risco e oportunidade
- segmentação orientada por regra de negócio
- consultas estratégicas para CRM, carteira e inteligência comercial
- documentação que explica a lógica sem esconder premissas

## Estrutura do repositório

```text
inteligencia-clientes-sql/
├── README.md
├── AGENTS.md
├── dados/
│   └── clientes.csv
├── docs/
│   ├── arquitetura_do_projeto.md
│   ├── dicionario_de_dados.md
│   ├── logica_do_score.md
│   └── perguntas_de_negocio.md
├── resultados/
│   └── exemplos_de_saida.md
└── sql/
    ├── 01_criacao_tabelas.sql
    ├── 02_carga_ou_insercao.sql
    ├── 03_consultas_exploratorias.sql
    ├── 04_regras_de_negocio.sql
    ├── 05_score_e_segmentacao.sql
    ├── 06_consultas_estrategicas.sql
    └── 07_relatorio_final.sql
```

## Lógica analítica

O projeto foi desenhado em quatro camadas:

1. `clientes`: tabela base com atributos demográficos, nível de relacionamento e comportamento transacional.
2. `vw_clientes_metricas`: camada derivada com métricas como utilização do limite, ticket médio, intensidade transacional e flags de negócio.
3. `vw_clientes_score_segmentacao`: camada de decisão com três scores temáticos e um score final de prioridade.
4. consultas estratégicas e relatório final: camada consumível para times de negócio.

### Scores calculados

- `score_relacionamento`: mede valor, recorrência, maturidade e engajamento.
- `score_risco_evasao`: mede sinais de esfriamento, baixa movimentação, inatividade e pressão de contato.
- `score_oportunidade_comercial`: mede aderência a oferta, gap de categoria e espaço de expansão.
- `score_prioridade_geral`: combina os três eixos para priorização da carteira.

### Segmentos produzidos

| Segmento | Leitura de negócio |
| --- | --- |
| Cliente estratégico | alta movimentação, boa recorrência, baixo risco e relação madura |
| Cliente de alto potencial | bom engajamento, bom valor e espaço claro para crescimento |
| Cliente estável | base saudável, sem urgência comercial nem risco crítico |
| Cliente em atenção | sinais moderados de perda de ritmo ou fricção no relacionamento |
| Cliente com risco de evasão | combinação forte de inatividade, baixa movimentação e alta sensibilidade |
| Cliente premium subutilizado | cliente de alta categoria usando pouco o produto premium |
| Cliente com potencial de upgrade | cliente acima do padrão da sua categoria atual |

## Perguntas de negócio respondidas

- Quais são os clientes com maior score geral?
- Quem concentra o maior risco de evasão?
- Quem tem maior potencial de upgrade?
- Quais clientes premium estão subutilizando o limite?
- Quais categorias de cartão concentram maior valor transacionado?
- Quais perfis merecem contato prioritário?
- Quais combinações de comportamento sugerem oportunidade comercial?

## Tecnologias e abordagem

- SQL com foco em legibilidade e portabilidade
- SQLite como ambiente de execução simples para demonstração
- modelagem analítica orientada a regras
- documentação em português com lógica de negócio explícita

Os scripts foram escritos em SQL claro e modular, evitando dependência excessiva de recursos específicos de um único banco.

## Como executar

Você pode rodar o projeto em qualquer ferramenta compatível com SQLite, como `DB Browser for SQLite`, `SQLiteStudio`, `DBeaver` ou `sqlite3`.

Ordem de execução:

1. `sql/01_criacao_tabelas.sql`
2. `sql/02_carga_ou_insercao.sql`
3. `sql/04_regras_de_negocio.sql`
4. `sql/05_score_e_segmentacao.sql`
5. `sql/06_consultas_estrategicas.sql`
6. `sql/07_relatorio_final.sql`

As consultas exploratórias em `sql/03_consultas_exploratorias.sql` podem ser executadas antes da camada de score, logo após a carga.

## Diferenciais do projeto

- não depende de score aleatório nem de rótulos superficiais
- separa risco, valor e oportunidade em vez de misturar tudo em um único número opaco
- documenta a lógica de negócio e a precedência da segmentação
- usa consultas com cara de operação real de carteira, e não de exercício escolar
- foi pensado para portfólio técnico com boa leitura por recrutadores, professores e gestores

## Próximos passos

- incluir série temporal mensal para detectar queda recente de comportamento
- adicionar campanhas simuladas e medir resposta por segmento
- transformar as views em mart analítico com tabelas materializadas
- conectar o output a dashboard em Power BI ou Metabase

## Leitura recomendada dentro do projeto

- [arquitetura_do_projeto.md](docs/arquitetura_do_projeto.md)
- [logica_do_score.md](docs/logica_do_score.md)
- [perguntas_de_negocio.md](docs/perguntas_de_negocio.md)
- [dicionario_de_dados.md](docs/dicionario_de_dados.md)
- [exemplos_de_saida.md](resultados/exemplos_de_saida.md)
