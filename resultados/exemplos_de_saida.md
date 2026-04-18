# Exemplos de Saída

Resultados obtidos a partir de execução validada em `2026-04-18`, com a carga de `dados/base_inteligencia_clientes_empresarial_1000.csv` e a execução das camadas de regras, score e views finais em SQLite via `python + sqlite3`.

## Distribuição Final por Segmento

| Segmento | Total de clientes | Valor total em 12 meses | Prioridade média |
| --- | ---: | ---: | ---: |
| Cliente estratégico | 35 | 3041359.56 | 86.93 |
| Cliente com potencial de upgrade | 127 | 3928234.67 | 81.92 |
| Cliente de alto potencial | 89 | 4025450.63 | 78.90 |
| Cliente estável | 432 | 10454705.93 | 63.02 |
| Cliente premium subutilizado | 38 | 255802.36 | 43.22 |
| Cliente em atenção | 119 | 1158196.60 | 42.38 |
| Cliente com risco de evasão | 160 | 916320.50 | 28.93 |

## Principais Clientes por Score Geral

| Cliente | Segmento | Cartão | Score de prioridade | Valor em 12 meses |
| --- | --- | --- | ---: | ---: |
| Larissa Almeida | Cliente estratégico | Silver | 93.00 | 108308.99 |
| Thiago Silva | Cliente estratégico | Silver | 93.00 | 68507.51 |
| Karen Silva | Cliente estratégico | Silver | 92.60 | 63686.27 |
| Patrícia Costa | Cliente estratégico | Silver | 92.25 | 107665.72 |
| William Barbosa | Cliente estratégico | Silver | 91.65 | 102512.09 |
| Lucas Barbosa | Cliente com potencial de upgrade | Silver | 91.30 | 77076.39 |
| William Monteiro | Cliente estratégico | Silver | 91.25 | 55878.65 |
| Karen Souza | Cliente com potencial de upgrade | Blue | 91.25 | 30902.07 |

## Maiores Riscos de Evasão

| Cliente | Score de risco | Dias sem transação | Ação sugerida |
| --- | ---: | ---: | --- |
| Sabrina Carvalho | 100.00 | 172 | Plano de retenção e reativação |
| Isabela Santos | 100.00 | 165 | Plano de retenção e reativação |
| Aline Oliveira | 100.00 | 156 | Plano de retenção e reativação |
| Débora Almeida | 100.00 | 144 | Plano de retenção e reativação |
| Kaique Barbosa | 100.00 | 133 | Plano de retenção e reativação |

## Clientes com Maior Potencial de Upgrade

| Cliente | Cartão atual | Utilização do limite | Valor em 12 meses | Score de oportunidade |
| --- | --- | ---: | ---: | ---: |
| André Gomes | Silver | 53.09 | 39157.54 | 96.00 |
| Karen Souza | Blue | 27.84 | 30902.07 | 96.00 |
| Silvia Lima | Silver | 33.32 | 30579.70 | 96.00 |
| Marcelo Souza | Blue | 23.58 | 42459.91 | 94.00 |
| Silvia Pereira | Silver | 43.63 | 49711.03 | 92.00 |

## Clientes Premium Subutilizados

| Cliente | Cartão | Utilização do limite | Valor em 12 meses | Ação sugerida |
| --- | --- | ---: | ---: | --- |
| Flávia Alves | Gold | 1.83 | 11509.33 | Ação de ativação premium |
| Igor Monteiro | Gold | 2.17 | 11667.32 | Ação de ativação premium |
| Aline Alves | Gold | 3.15 | 1623.10 | Ação de ativação premium |
| Karen Araújo | Platinum | 3.22 | 2487.65 | Ação de ativação premium |
| Flávia Carvalho | Gold | 3.24 | 10603.50 | Ação de ativação premium |

## Coerência com o Segmento Base Simulado

- Coerência geral do motor em relação a `segmento_base_simulado`: `68.60%`
- Essa leitura deve ser tratada como benchmark de plausibilidade, e não como taxa absoluta de acerto, porque o projeto não replica automaticamente o segmento base

## Leituras Executivas

- O projeto concentrou a maior prioridade média em `Cliente estratégico`, mas manteve `Cliente com potencial de upgrade` e `Cliente de alto potencial` como filas relevantes de crescimento.
- `Cliente premium subutilizado` apareceu como um grupo pequeno, de baixa tração atual e forte espaço para ativação.
- `Cliente com risco de evasão` ficou com baixa prioridade geral por desenho, reforçando que o foco desse grupo é retenção, e não expansão comercial.
- A coerência de `68.60%` em relação ao segmento base mostra alinhamento razoável com a base oficial, sem abrir mão de lógica própria.
