# Logica do Score

## Principio de desenho

O score final foi redesenhado para a base oficial de 1000 clientes. A logica evita dois erros comuns:

- confiar demais em colunas derivadas que ja chegam prontas no CSV
- reaproveitar thresholds de um dataset pequeno que nao representa mais a distribuicao atual

Por isso o projeto usa os sinais nativos como suporte e recalcula o score principal a partir de comportamento, recencia, maturidade e uso do produto.

## Eixo 1. `score_relacionamento_projeto`

Faixa: `0` a `100`

Objetivo: medir a qualidade atual do relacionamento com base em valor, frequencia, estabilidade e profundidade.

Componentes:

| Componente | Peso maximo | Racional |
| --- | ---: | --- |
| score de relacionamento da base | 25 | aproveita o sinal original sem transformar esse campo em verdade final |
| valor transacionado | 20 | separa clientes pelo impacto economico |
| recorrencia transacional | 15 | diferencia habito de uso de movimentacao esporadica |
| maturidade do relacionamento | 10 | reconhece historico consolidado |
| recencia e atividade recente | 10 | valoriza clientes ativos e proximos |
| qualidade de uso do limite | 10 | considera intensidade saudavel de uso |
| profundidade de relacionamento | 10 | observa emprestimo, investimento e prioridade comercial |

Leitura:

- score alto sugere base ativa, madura e economicamente relevante
- score baixo sugere relacionamento fragil ou pouco desenvolvido

## Eixo 2. `score_risco_evasao_projeto`

Faixa: `0` a `100`

Objetivo: medir risco de perda. Quanto maior, pior.

Componentes:

| Componente | Peso maximo | Racional |
| --- | ---: | --- |
| dias desde a ultima transacao | 25 | principal sinal de esfriamento recente |
| inatividade em 12 meses | 20 | reforca desengajamento estrutural |
| baixa atividade transacional | 15 | captura deterioracao de uso |
| pressao de contato | 10 | muitos contatos podem indicar friccao |
| baixa utilizacao do limite | 10 | ajuda a identificar clientes que quase nao usam o produto |
| risco nativo da base | 15 | usa o sinal `risco_evasao_sinal` como reforco auxiliar |
| score relacional muito baixo | 5 | corrige casos de vinculo claramente fragil |

Leitura:

- score alto pede acao de retencao e reativacao
- score baixo indica carteira mais saudavel

## Eixo 3. `score_oportunidade_comercial_projeto`

Faixa: `0` a `100`

Objetivo: medir espaco comercial defensavel, sem recomendar oferta para clientes frios ou claramente em risco.

Componentes:

| Componente | Peso maximo | Racional |
| --- | ---: | --- |
| tracao comercial atual | 20 | valor e frequencia sustentam o potencial |
| prontidao relacional | 20 | evita ofertar em momento ruim |
| gap de categoria | 20 | identifica upgrade e uso acima do nivel atual |
| uso do limite e espaco de crescimento | 10 | considera headroom e intensidade de uso |
| maturidade do relacionamento | 10 | evita superestimar clientes muito recentes |
| abertura para relacionamento mais profundo | 5 | considera ausencia de investimento como espaco comercial |
| alinhamento com sinais de upgrade | 15 | usa a flag nativa e a flag do projeto como reforco |

Leitura:

- score alto sugere boa chance de retorno comercial
- score baixo sugere pouca aderencia a acao de crescimento

## Formula do score final

```text
score_prioridade_geral =
    40% de score_relacionamento_projeto
  + 35% de score_oportunidade_comercial_projeto
  + 25% de (100 - score_risco_evasao_projeto)
```

Racional:

- relacionamento tem o maior peso porque protege o valor ja existente
- oportunidade vem em seguida porque o projeto tambem precisa orientar crescimento
- risco entra como fator corretivo importante, sem dominar toda a leitura

## Segmentacao final

A segmentacao segue precedencia explicita:

1. `Cliente com risco de evasao`
2. `Cliente premium subutilizado`
3. `Cliente estrategico`
4. `Cliente com potencial de upgrade`
5. `Cliente de alto potencial`
6. `Cliente em atencao`
7. `Cliente estavel`

Essa ordem evita conflitos como:

- fazer upsell em cliente com forte risco de perda
- esconder premium subutilizado dentro de um grupo generico
- tratar clientes com upgrade claro apenas como oportunidade ampla

## Papel dos sinais nativos da base

- `score_relacionamento`: entra como um componente, nao como output final
- `potencial_upgrade_flag`: reforca a leitura de oportunidade quando coerente com o comportamento
- `risco_evasao_sinal`: reforca risco, mas nao substitui recencia e inatividade
- `segmento_base_simulado`: serve para benchmark de coerencia apos o calculo do projeto
