# Lógica do Score

## Princípio de desenho

O score foi construído para parecer um modelo de negócio plausível, não um exercício de soma arbitrária. Por isso ele separa o problema em três perguntas:

1. quanto valor e consistência este cliente já entrega
2. quão forte é o sinal de perda ou esfriamento
3. quanta oportunidade comercial existe sem forçar leitura artificial

## Eixo 1: `score_relacionamento`

Mede qualidade atual da relação e vai de 0 a 100.

Componentes:

| Componente | Peso máximo | Intenção |
| --- | --- | --- |
| valor transacionado | 30 | diferenciar clientes pelo impacto econômico |
| recorrência | 20 | separar pico isolado de hábito de uso |
| maturidade | 15 | reconhecer relações mais consolidadas |
| uso do limite | 15 | capturar intensidade saudável de uso |
| engajamento | 20 | valorizar atividade recente e baixo atrito |

Leitura:

- score alto sugere cliente com valor, frequência e boa saúde relacional
- score baixo sugere baixa relevância atual ou vínculo frágil

## Eixo 2: `score_risco_evasao`

Mede risco de perda e vai de 0 a 100. Quanto maior, pior.

Componentes:

| Componente | Peso máximo | Intenção |
| --- | --- | --- |
| inatividade | 40 | principal sinal de esfriamento |
| baixo valor | 20 | clientes com pouco movimento tendem a ser mais voláteis |
| baixa recorrência | 20 | reforça risco comportamental |
| pressão de contato | 10 | muitos contatos podem sinalizar fricção |
| anomalia de utilização | 10 | uso muito baixo ou excessivo pede atenção |

Leitura:

- score alto concentra clientes que exigem ação preventiva
- score baixo indica base ativa e com menor urgência de retenção

## Eixo 3: `score_oportunidade_comercial`

Mede potencial comercial e vai de 0 a 100.

Componentes:

| Componente | Peso máximo | Intenção |
| --- | --- | --- |
| fit entre valor e frequência | 25 | priorizar quem já mostra tração |
| abertura relacional | 25 | evitar ofertar em momento ruim |
| gap de categoria | 25 | capturar upgrade e subutilização premium |
| maturidade mínima | 10 | considerar o histórico da relação |
| espaço de limite | 15 | avaliar margem de expansão de uso |

Leitura:

- score alto sugere boa chance de resposta comercial
- score baixo sugere pouca aderência a uma ação de expansão

## Score final de prioridade

Fórmula:

```text
score_prioridade_geral =
    45% de score_relacionamento
  + 35% de score_oportunidade_comercial
  + 20% de (100 - score_risco_evasao)
```

Racional:

- relacionamento pesa mais porque a carteira deve proteger valor real
- oportunidade vem em seguida, para orientar crescimento
- risco entra como fator corretivo, sem dominar toda a leitura

## Segmentação final

A classificação segue precedência. Isso significa que nem todo cliente com bom score entra no grupo de maior valor; primeiro o modelo verifica se existe um sinal mais importante.

Ordem de decisão:

1. `Cliente com risco de evasão`
2. `Cliente premium subutilizado`
3. `Cliente estratégico`
4. `Cliente com potencial de upgrade`
5. `Cliente de alto potencial`
6. `Cliente em atenção`
7. `Cliente estável`

## Por que essa lógica é defensável

- separa retenção de expansão, evitando recomendações contraditórias
- mostra os componentes do score, em vez de esconder tudo em uma regra única
- usa thresholds interpretáveis por negócio
- permite revisão futura sem desmontar a arquitetura
