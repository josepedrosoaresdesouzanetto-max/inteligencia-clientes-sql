# Lógica do Score

## Princípio de Desenho

O score final foi redesenhado para a base oficial de 1.000 clientes. A lógica evita dois erros comuns:

- confiar demais em colunas derivadas que já chegam prontas no CSV
- reaproveitar limiares de um dataset pequeno, que não representa a distribuição atual

Por isso, o projeto usa os sinais nativos como suporte e recalcula o score principal a partir de comportamento, recência, maturidade e uso do produto.

## Eixo 1. `score_relacionamento_projeto`

Faixa: `0` a `100`

Objetivo: medir a qualidade atual do relacionamento com base em valor, frequência, estabilidade e profundidade.

Componentes:

| Componente | Peso máximo | Racional |
| --- | ---: | --- |
| score de relacionamento da base | 25 | aproveita o sinal original sem transformar esse campo em verdade final |
| valor transacionado | 20 | separa clientes pelo impacto econômico |
| recorrência transacional | 15 | diferencia hábito de uso de movimentação esporádica |
| maturidade do relacionamento | 10 | reconhece histórico consolidado |
| recência e atividade recente | 10 | valoriza clientes ativos e próximos |
| qualidade de uso do limite | 10 | considera intensidade saudável de uso |
| profundidade de relacionamento | 10 | observa empréstimo, investimento e prioridade comercial |

Leitura:

- score alto sugere uma base ativa, madura e economicamente relevante
- score baixo sugere relacionamento frágil ou pouco desenvolvido

## Eixo 2. `score_risco_evasao_projeto`

Faixa: `0` a `100`

Objetivo: medir o risco de perda. Quanto maior, pior.

Componentes:

| Componente | Peso máximo | Racional |
| --- | ---: | --- |
| dias desde a última transação | 25 | principal sinal de esfriamento recente |
| inatividade em 12 meses | 20 | reforça o desengajamento estrutural |
| baixa atividade transacional | 15 | captura a deterioração de uso |
| pressão de contato | 10 | muitos contatos podem indicar fricção |
| baixa utilização do limite | 10 | ajuda a identificar clientes que quase não usam o produto |
| risco nativo da base | 15 | usa o sinal `risco_evasao_sinal` como reforço auxiliar |
| score relacional muito baixo | 5 | corrige casos de vínculo claramente frágil |

Leitura:

- score alto pede ação de retenção e reativação
- score baixo indica carteira mais saudável

## Eixo 3. `score_oportunidade_comercial_projeto`

Faixa: `0` a `100`

Objetivo: medir espaço comercial defensável, sem recomendar oferta para clientes frios ou claramente em risco.

Componentes:

| Componente | Peso máximo | Racional |
| --- | ---: | --- |
| tração comercial atual | 20 | valor e frequência sustentam o potencial |
| prontidão relacional | 20 | evita ofertar em momento inadequado |
| gap de categoria | 20 | identifica upgrade e uso acima do nível atual |
| uso do limite e espaço de crescimento | 10 | considera headroom e intensidade de uso |
| maturidade do relacionamento | 10 | evita superestimar clientes muito recentes |
| abertura para relacionamento mais profundo | 5 | considera a ausência de investimento como espaço comercial |
| alinhamento com sinais de upgrade | 15 | usa a flag nativa e a flag do projeto como reforço |

Leitura:

- score alto sugere boa chance de retorno comercial
- score baixo sugere baixa aderência a ações de crescimento

## Fórmula do Score Final

```text
score_prioridade_geral =
    40% de score_relacionamento_projeto
  + 35% de score_oportunidade_comercial_projeto
  + 25% de (100 - score_risco_evasao_projeto)
```

Racional:

- relacionamento tem o maior peso porque protege o valor já existente
- oportunidade vem em seguida porque o projeto também precisa orientar crescimento
- risco entra como fator corretivo importante, sem dominar toda a leitura

## Segmentação Final

A segmentação segue precedência explícita:

1. `Cliente com risco de evasão`
2. `Cliente premium subutilizado`
3. `Cliente estratégico`
4. `Cliente com potencial de upgrade`
5. `Cliente de alto potencial`
6. `Cliente em atenção`
7. `Cliente estável`

Essa ordem evita conflitos como:

- fazer upsell para um cliente com forte risco de perda
- esconder um cliente premium subutilizado dentro de um grupo genérico
- tratar um cliente com upgrade claro apenas como oportunidade ampla

## Papel dos Sinais Nativos da Base

- `score_relacionamento`: entra como componente, e não como saída final
- `potencial_upgrade_flag`: reforça a leitura de oportunidade quando coerente com o comportamento
- `risco_evasao_sinal`: reforça a leitura de risco, mas não substitui recência e inatividade
- `segmento_base_simulado`: serve como benchmark de coerência após o cálculo do projeto
