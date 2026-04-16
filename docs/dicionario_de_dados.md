# Dicionário de Dados

## Tabela base: `clientes`

| Coluna | Tipo lógico | Descrição |
| --- | --- | --- |
| `id_cliente` | inteiro | identificador único do cliente |
| `nome_cliente` | texto | nome sintético do cliente |
| `idade` | inteiro | idade declarada do cliente |
| `sexo` | texto | sexo informado no cadastro |
| `estado_civil` | texto | estado civil do cliente |
| `escolaridade` | texto | nível de escolaridade |
| `faixa_salarial` | texto | faixa de renda mensal aproximada |
| `categoria_cartao` | texto | categoria do cartão: `Classic`, `Gold`, `Platinum` ou `Black` |
| `limite_credito` | numérico | limite total disponível |
| `limite_consumido` | numérico | saldo atualmente utilizado |
| `valor_transacoes_12m` | numérico | valor total transacionado nos últimos 12 meses |
| `qtd_transacoes_12m` | inteiro | quantidade de transações no período |
| `inatividade_12m` | inteiro | quantidade de meses sem uso relevante no período |
| `contatos_12m` | inteiro | contatos realizados com a empresa em 12 meses |
| `meses_como_cliente` | inteiro | tempo de relacionamento em meses |

## Métricas derivadas: `vw_clientes_metricas`

| Campo | Descrição |
| --- | --- |
| `percentual_utilizacao_limite` | percentual do limite já consumido |
| `limite_disponivel` | diferença entre limite total e consumido |
| `ticket_medio` | valor médio por transação |
| `valor_medio_mensal_12m` | média mensal do valor transacionado |
| `transacoes_por_mes_ativo` | frequência ajustada aos meses ativos |
| `flag_cartao_premium` | marca cartões `Platinum` e `Black` |
| `flag_cartao_entrada` | marca cartões `Classic` |
| `flag_premium_subutilizado` | identifica cliente premium com baixa ativação |
| `flag_potencial_upgrade` | identifica cliente com comportamento acima do padrão da categoria atual |
| `status_engajamento` | leitura qualitativa do vínculo recente |
| `faixa_relacionamento` | estágio de maturidade do cliente |

## Scores finais: `vw_clientes_score_segmentacao`

| Campo | Faixa | Leitura |
| --- | --- | --- |
| `score_relacionamento` | 0 a 100 | força do relacionamento atual |
| `score_risco_evasao` | 0 a 100 | intensidade do risco de perda |
| `score_oportunidade_comercial` | 0 a 100 | potencial para ação comercial relevante |
| `score_prioridade_geral` | 0 a 100 | prioridade final de gestão da carteira |

## Campos interpretativos

| Campo | Descrição |
| --- | --- |
| `segmento_cliente` | classificação final do cliente |
| `recomendacao_acao` | próxima ação sugerida para o negócio |

## Observações importantes

- `contatos_12m` não representa apenas contato receptivo. No contexto do projeto, muitos contatos combinados com baixa atividade podem sugerir atrito, dúvida ou necessidade de suporte.
- `percentual_utilizacao_limite` não é interpretado de forma linear. Uso muito baixo e uso excessivamente alto podem sinalizar situações diferentes, mas igualmente relevantes.
- a base é sintética, porém desenhada para manter coerência entre renda, categoria, limite e comportamento.
