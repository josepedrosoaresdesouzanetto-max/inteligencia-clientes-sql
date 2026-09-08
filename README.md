# Inteligência de Clientes com SQL

Case de análise de carteira que transforma uma base sintética de 1.000 clientes em scores auditáveis, segmentos exclusivos e filas de ação para retenção, relacionamento e oportunidade comercial.

## Visão geral

O projeto organiza um fluxo analítico completo: carga do CSV em SQLite, validação da base, criação de métricas derivadas, aplicação de regras de negócio e disponibilização de views para consulta. A execução é automatizada em Python e não depende de bibliotecas externas.

O foco não é prever comportamento futuro. O objetivo é demonstrar como traduzir sinais de uma base em critérios de priorização claros, reproduzíveis e sujeitos a revisão.

## Problema

Uma equipe comercial precisa distinguir clientes que pedem ações diferentes:

- retenção por risco de evasão;
- ativação de clientes premium com baixo uso;
- upgrade de produto quando há sinais compatíveis;
- gestão dedicada de clientes com alto valor e relacionamento forte;
- manutenção dos demais clientes da carteira.

Um ranking único esconderia essas diferenças. O projeto separa o problema em três eixos — relacionamento, risco e oportunidade — e aplica uma ordem de precedência para produzir um segmento final por cliente.

## Objetivos da análise

- Validar a coerência estrutural da base antes de pontuar clientes.
- Recalcular métricas de uso do limite para auditoria dos campos de origem.
- Construir scores explicáveis de relacionamento, risco de evasão e oportunidade.
- Segmentar a carteira sem sobreposição entre grupos de ação.
- Disponibilizar consultas para priorização comercial, retenção, upgrade e análise regional.
- Comparar o segmento calculado com um benchmark simulado sem tratá-lo como verdade final.

## Dataset

O arquivo [`dados/base_inteligencia_clientes_empresarial_1000.csv`](dados/base_inteligencia_clientes_empresarial_1000.csv) contém 1.000 registros e 29 campos cadastrais, geográficos, transacionais e de relacionamento.

Trata-se de uma **base sintética para demonstração**. Ela inclui nomes fictícios, sinais auxiliares e o campo `segmento_base_simulado`. O repositório não documenta uma fonte externa ou uma licença específica para o dataset; portanto, os resultados devem ser interpretados apenas no contexto deste case.

Os principais grupos de variáveis são:

- perfil: idade, escolaridade, renda estimada e localização;
- produto: categoria do cartão, limite e utilização;
- comportamento: quantidade e valor de transações, recência e inatividade;
- relacionamento: contatos, produtos contratados e score de origem;
- referências: sinais de risco, potencial de upgrade e segmento-base simulado.

Consulte o [dicionário de dados](docs/dicionario_de_dados.md) para a descrição dos campos.

## Tecnologias

- **SQL / SQLite:** modelagem, CTEs, views, regras, agregações e consultas analíticas.
- **Python:** carga do CSV, execução dos scripts e validação do resultado.
- **Biblioteca padrão:** `csv`, `sqlite3`, `argparse` e `pathlib`; não há dependências externas.

## Metodologia

1. **Tabela base:** cria o schema com restrições de integridade.
2. **Carga:** importa o CSV oficial do projeto para SQLite.
3. **Exploração:** verifica volume, duplicidade, nulos, faixas e distribuições.
4. **Regras de negócio:** recalcula métricas, normaliza sinais e cria flags auditáveis.
5. **Scores:** calcula os eixos de relacionamento, risco e oportunidade.
6. **Segmentação:** aplica precedência explícita para gerar um único segmento final.
7. **Consumo:** publica views e consultas orientadas a perguntas de negócio.

O score geral combina:

```text
40% relacionamento + 35% oportunidade + 25% (100 - risco)
```

Os pesos e limiares são regras heurísticas documentadas, não parâmetros treinados por um modelo estatístico. A explicação completa está em [Lógica do Score](docs/logica_do_score.md).

## Tratamento e validação dos dados

Antes da segmentação, o fluxo verifica ou recalcula:

- unicidade do identificador do cliente;
- quantidade de registros carregados;
- faixas de valores e percentuais;
- `limite_disponivel = limite_credito - limite_consumido`;
- percentual de utilização do limite;
- distinção entre sinais nativos da base e métricas criadas no projeto.

As premissas e riscos de interpretação estão documentados em [Validações e Assunções](docs/validacoes_e_assuncoes.md).

## Análises realizadas

As consultas respondem, entre outras, às seguintes perguntas:

- Quais clientes combinam maior prioridade geral e risco controlado?
- Quem deve entrar em uma fila de retenção?
- Quais clientes apresentam sinais compatíveis com upgrade?
- Onde há cartões premium com baixa utilização?
- Quais regiões concentram clientes estratégicos ou de alto potencial?
- Como a carteira se distribui entre os segmentos calculados?

As dez perguntas e seus respectivos arquivos SQL estão em [Perguntas de Negócio](docs/perguntas_de_negocio.md).

## Principais resultados

Resultados reproduzidos com a base versionada no repositório:

| Segmento calculado | Clientes | Prioridade média |
| --- | ---: | ---: |
| Cliente estratégico | 35 | 86,93 |
| Cliente com potencial de upgrade | 127 | 81,92 |
| Cliente de alto potencial | 89 | 78,90 |
| Cliente estável | 432 | 63,02 |
| Cliente premium subutilizado | 38 | 43,22 |
| Cliente em atenção | 119 | 42,38 |
| Cliente com risco de evasão | 160 | 28,93 |

O segmento final apresentou **68,6% de coerência** com `segmento_base_simulado`. Esse número é um benchmark de alinhamento entre duas regras sobre uma base sintética; não representa acurácia preditiva nem resultado de negócio.

Veja as tabelas detalhadas em [Exemplos de Saída](resultados/exemplos_de_saida.md).

## Visualizações

O projeto entrega resultados tabulares em SQL e Markdown. Ainda não há dashboard ou gráficos versionados; uma camada visual é um próximo passo possível, mas não é necessária para reproduzir a modelagem atual.

## Estrutura do projeto

```text
inteligencia-clientes-sql/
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
|-- sql/
|   |-- 01_criacao_tabelas.sql
|   |-- 02_carga_ou_insercao.sql
|   |-- 03_consultas_exploratorias.sql
|   |-- 04_regras_de_negocio.sql
|   |-- 05_score_e_segmentacao.sql
|   |-- 06_consultas_estrategicas.sql
|   |-- 07_views_finais.sql
|   `-- 08_relatorio_final.sql
|-- .gitignore
|-- README.md
`-- run_project.py
```

## Como executar

Pré-requisito: Python 3. O fluxo foi validado com Python 3.13 e usa somente a biblioteca padrão.

```bash
git clone https://github.com/josepedrosoaresdesouzanetto-max/inteligencia-clientes-sql.git
cd inteligencia-clientes-sql
python run_project.py
```

O comando cria `inteligencia_clientes.db`, carrega os 1.000 registros, monta as views e imprime uma validação resumida no terminal.

Para escolher outro destino para o banco:

```bash
python run_project.py --db-path resultados/inteligencia_clientes.db
```

Depois da execução, abra o banco em qualquer cliente compatível com SQLite e utilize as consultas de `sql/06_consultas_estrategicas.sql` ou `sql/08_relatorio_final.sql`.

## Limitações

- A base é sintética e não representa uma carteira real.
- Os pesos e limiares são heurísticos e exigiriam validação com especialistas e dados históricos antes de uso operacional.
- O benchmark de 68,6% compara regras; não mede previsão de churn, uplift ou retorno financeiro.
- Não há análise temporal de mudança de segmento, teste estatístico ou validação fora da amostra.
- Os resultados atuais são tabulares; não há dashboard publicado.

## Próximos passos

- Criar testes automatizados para as validações de carga e regras críticas.
- Parametrizar pesos e limiares para facilitar cenários comparativos.
- Adicionar uma camada visual com indicadores e filtros de segmento, região e ação recomendada.
- Substituir a base sintética por dados públicos adequadamente licenciados em uma evolução futura.

## Documentação técnica

- [Arquitetura do Projeto](docs/arquitetura_do_projeto.md)
- [Dicionário de Dados](docs/dicionario_de_dados.md)
- [Lógica do Score](docs/logica_do_score.md)
- [Perguntas de Negócio](docs/perguntas_de_negocio.md)
- [Validações e Assunções](docs/validacoes_e_assuncoes.md)
- [Exemplos de Saída](resultados/exemplos_de_saida.md)
