# Dicionário de Dados

## Tabela Base `clientes`

| Coluna | Tipo lógico | Papel no projeto |
| --- | --- | --- |
| `id_cliente` | texto | identificador único do cliente |
| `nome_cliente` | texto | nome sintético do cliente |
| `sexo` | texto | atributo cadastral auxiliar |
| `idade` | inteiro | contexto demográfico auxiliar |
| `estado_civil` | texto | contexto cadastral auxiliar |
| `escolaridade` | texto | contexto socioeconômico auxiliar |
| `faixa_salarial` | texto | faixa de renda informada na base |
| `renda_mensal_estimada` | numérico | medida contínua de renda, usada para leitura de potencial |
| `categoria_cartao` | texto | categoria atual do produto: `Blue`, `Silver`, `Gold`, `Platinum` |
| `meses_como_cliente` | inteiro | maturidade do relacionamento |
| `cidade` | texto | granularidade geográfica para cortes analíticos |
| `regiao` | texto | agrupamento geográfico para análise executiva |
| `canal_preferencial` | texto | canal com potencial de ação comercial |
| `possui_emprestimo` | texto | indicador auxiliar de profundidade de relacionamento |
| `possui_investimento` | texto | indicador auxiliar de profundidade de relacionamento |
| `qtd_transacoes_12m` | inteiro | intensidade de uso no período |
| `valor_transacoes_12m` | numérico | valor total movimentado em 12 meses |
| `inatividade_12m` | inteiro | meses com baixa ou nenhuma atividade |
| `contatos_12m` | inteiro | sinais de contato com a instituição |
| `dias_desde_ultima_transacao` | inteiro | principal medida de recência usada no risco |
| `data_ultima_transacao` | data em texto | data da última transação registrada |
| `limite_credito` | numérico | capacidade total de crédito |
| `limite_consumido` | numérico | montante atualmente utilizado |
| `limite_disponivel` | numérico | campo de origem usado para validação contra o recálculo |
| `percentual_utilizacao_limite` | numérico | campo de origem usado como referência e validação |
| `score_relacionamento` | numérico | score nativo da base, tratado como sinal auxiliar |
| `potencial_upgrade_flag` | texto | flag nativa da base, tratada como sinal auxiliar |
| `risco_evasao_sinal` | texto | sinal nativo de risco, usado como reforço no score |
| `segmento_base_simulado` | texto | benchmark para comparar a coerência do segmento calculado |

## Campos Derivados em `vw_clientes_regras_negocio`

| Campo | Papel |
| --- | --- |
| `score_relacionamento_base` | renomeia o score nativo para diferenciá-lo da versão do projeto |
| `flag_possui_emprestimo` | binariza a posse de empréstimo |
| `flag_possui_investimento` | binariza a posse de investimento |
| `flag_potencial_upgrade_base` | transforma a flag nativa em sinal binário |
| `nivel_risco_evasao_base` | normaliza o sinal de risco em `baixo`, `médio` e `alto` |
| `limite_disponivel_calculado` | recalcula o limite disponível para auditoria |
| `percentual_utilizacao_limite_calculado` | recalcula a utilização para auditoria |
| `delta_limite_disponivel` | mede a divergência entre o dado informado e o recalculado |
| `delta_percentual_utilizacao_limite` | mede a divergência percentual entre o dado informado e o recalculado |
| `ticket_medio_12m` | valor médio por transação |
| `valor_medio_mensal_12m` | valor médio por mês no período |
| `transacoes_por_mes_ativo` | frequência ajustada aos meses ativos |
| `valor_por_mes_ativo` | valor ajustado aos meses ativos |
| `faixa_maturidade_relacionamento` | faixa de tempo de relacionamento |
| `faixa_recencia_transacional` | faixa de recência para leitura de risco |
| `faixa_utilizacao_limite` | faixa de utilização para leitura de uso do produto |
| `flag_cartao_premium` | identifica `Gold` e `Platinum` |
| `flag_uso_intenso_limite` | identifica clientes com uso mais forte do limite |
| `flag_baixa_ativacao_limite` | identifica a ociosidade do limite |
| `flag_risco_reativacao_urgente` | sinal forte para retenção imediata |
| `flag_premium_subutilizado_projeto` | identifica cliente premium com baixa ativação e baixa tração |
| `flag_potencial_upgrade_projeto` | identifica clientes abaixo da categoria potencial |
| `flag_prioridade_comercial` | indica clientes com leitura forte de prioridade comercial |

## Campos Finais em `vw_clientes_score_segmentacao`

| Campo | Faixa | Papel |
| --- | --- | --- |
| `score_relacionamento_projeto` | 0 a 100 | mede a força relacional recalculada |
| `score_risco_evasao_projeto` | 0 a 100 | mede o risco de perda; quanto maior, pior |
| `score_oportunidade_comercial_projeto` | 0 a 100 | mede a oportunidade comercial defensável |
| `score_prioridade_geral` | 0 a 100 | combina relacionamento, oportunidade e ajuste de risco |
| `faixa_prioridade_comercial` | categórico | traduz a prioridade em alta, média ou baixa |
| `segmento_cliente_final` | categórico | segmento final exclusivo do projeto |
| `recomendacao_acao` | categórico | ação sugerida para o negócio |

## Observações de Governança

- `score_relacionamento`, `potencial_upgrade_flag`, `risco_evasao_sinal` e `segmento_base_simulado` não devem ser tratados como saída final automática.
- `limite_disponivel` e `percentual_utilizacao_limite` existem como colunas de origem e também são recalculados para verificação de coerência.
- `segmento_base_simulado` é útil como benchmark, e não para substituir a segmentação do projeto.
