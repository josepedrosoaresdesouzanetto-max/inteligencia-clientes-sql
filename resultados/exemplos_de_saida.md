# Exemplos de Saida

Resultados obtidos a partir de execucao validada em `2026-04-18`, carregando `dados/base_inteligencia_clientes_empresarial_1000.csv` e executando as camadas de regras, score e views finais em SQLite via `python + sqlite3`.

## Distribuicao final por segmento

| Segmento | Total de clientes | Valor total 12m | Prioridade media |
| --- | ---: | ---: | ---: |
| Cliente estrategico | 35 | 3041359.56 | 86.93 |
| Cliente com potencial de upgrade | 127 | 3928234.67 | 81.92 |
| Cliente de alto potencial | 89 | 4025450.63 | 78.90 |
| Cliente estavel | 432 | 10454705.93 | 63.02 |
| Cliente premium subutilizado | 38 | 255802.36 | 43.22 |
| Cliente em atencao | 119 | 1158196.60 | 42.38 |
| Cliente com risco de evasao | 160 | 916320.50 | 28.93 |

## Top clientes por score geral

| Cliente | Segmento | Cartao | Score prioridade | Valor 12m |
| --- | --- | --- | ---: | ---: |
| Larissa Almeida | Cliente estrategico | Silver | 93.00 | 108308.99 |
| Thiago Silva | Cliente estrategico | Silver | 93.00 | 68507.51 |
| Karen Silva | Cliente estrategico | Silver | 92.60 | 63686.27 |
| Patricia Costa | Cliente estrategico | Silver | 92.25 | 107665.72 |
| William Barbosa | Cliente estrategico | Silver | 91.65 | 102512.09 |
| Lucas Barbosa | Cliente com potencial de upgrade | Silver | 91.30 | 77076.39 |
| William Monteiro | Cliente estrategico | Silver | 91.25 | 55878.65 |
| Karen Souza | Cliente com potencial de upgrade | Blue | 91.25 | 30902.07 |

## Maiores riscos de evasao

| Cliente | Score de risco | Dias sem transacao | Acao sugerida |
| --- | ---: | ---: | --- |
| Sabrina Carvalho | 100.00 | 172 | Plano de retencao e reativacao |
| Isabela Santos | 100.00 | 165 | Plano de retencao e reativacao |
| Aline Oliveira | 100.00 | 156 | Plano de retencao e reativacao |
| Debora Almeida | 100.00 | 144 | Plano de retencao e reativacao |
| Kaique Barbosa | 100.00 | 133 | Plano de retencao e reativacao |

## Clientes com maior potencial de upgrade

| Cliente | Cartao atual | Utilizacao do limite | Valor 12m | Score oportunidade |
| --- | --- | ---: | ---: | ---: |
| Andre Gomes | Silver | 53.09 | 39157.54 | 96.00 |
| Karen Souza | Blue | 27.84 | 30902.07 | 96.00 |
| Silvia Lima | Silver | 33.32 | 30579.70 | 96.00 |
| Marcelo Souza | Blue | 23.58 | 42459.91 | 94.00 |
| Silvia Pereira | Silver | 43.63 | 49711.03 | 92.00 |

## Premium subutilizado

| Cliente | Cartao | Utilizacao do limite | Valor 12m | Acao sugerida |
| --- | --- | ---: | ---: | --- |
| Flavia Alves | Gold | 1.83 | 11509.33 | Acao de ativacao premium |
| Igor Monteiro | Gold | 2.17 | 11667.32 | Acao de ativacao premium |
| Aline Alves | Gold | 3.15 | 1623.10 | Acao de ativacao premium |
| Karen Araujo | Platinum | 3.22 | 2487.65 | Acao de ativacao premium |
| Flavia Carvalho | Gold | 3.24 | 10603.50 | Acao de ativacao premium |

## Coerencia com o segmento base simulado

- Coerencia geral do motor contra `segmento_base_simulado`: `68.60%`
- A leitura deve ser tratada como benchmark de plausibilidade, nao como "acerto" absoluto, porque o projeto nao replica automaticamente o segmento base.

## Leituras executivas

- O projeto concentrou a maior prioridade media em `Cliente estrategico`, mas manteve `Cliente com potencial de upgrade` e `Cliente de alto potencial` como filas relevantes de crescimento.
- `Cliente premium subutilizado` apareceu como grupo pequeno, de baixa tracao atual e forte espaco para ativacao.
- `Cliente com risco de evasao` ficou com baixa prioridade geral por desenho, reforcando que o foco desse grupo e retencao, nao expansao comercial.
- A coerencia de `68.60%` contra o segmento base mostra alinhamento razoavel com a base oficial sem abrir mao de logica propria.
