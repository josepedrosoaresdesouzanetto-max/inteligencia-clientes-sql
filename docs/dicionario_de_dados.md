# Dicionario de Dados

## Tabela base `clientes`

| Coluna | Tipo logico | Papel no projeto |
| --- | --- | --- |
| `id_cliente` | texto | identificador unico do cliente |
| `nome_cliente` | texto | nome sintetico do cliente |
| `sexo` | texto | atributo cadastral auxiliar |
| `idade` | inteiro | contexto demografico auxiliar |
| `estado_civil` | texto | contexto cadastral auxiliar |
| `escolaridade` | texto | contexto socioeconomico auxiliar |
| `faixa_salarial` | texto | bucket de renda informado na base |
| `renda_mensal_estimada` | numerico | medida continua de renda, usada para leitura de potencial |
| `categoria_cartao` | texto | categoria atual do produto: `Blue`, `Silver`, `Gold`, `Platinum` |
| `meses_como_cliente` | inteiro | maturidade do relacionamento |
| `cidade` | texto | granularidade geografica para cortes analiticos |
| `regiao` | texto | agrupamento geografico para analise executiva |
| `canal_preferencial` | texto | canal com potencial de acao comercial |
| `possui_emprestimo` | texto | indicador auxiliar de profundidade de relacionamento |
| `possui_investimento` | texto | indicador auxiliar de profundidade de relacionamento |
| `qtd_transacoes_12m` | inteiro | intensidade de uso no periodo |
| `valor_transacoes_12m` | numerico | valor total movimentado em 12 meses |
| `inatividade_12m` | inteiro | meses com baixa ou nenhuma atividade |
| `contatos_12m` | inteiro | sinais de contato com a instituicao |
| `dias_desde_ultima_transacao` | inteiro | principal medida de recencia usada no risco |
| `data_ultima_transacao` | data texto | data da ultima transacao registrada |
| `limite_credito` | numerico | capacidade total de credito |
| `limite_consumido` | numerico | montante atualmente utilizado |
| `limite_disponivel` | numerico | campo de origem usado para validacao contra recalculo |
| `percentual_utilizacao_limite` | numerico | campo de origem usado como referencia e validacao |
| `score_relacionamento` | numerico | score nativo da base, tratado como sinal auxiliar |
| `potencial_upgrade_flag` | texto | flag nativa da base, tratada como feature auxiliar |
| `risco_evasao_sinal` | texto | sinal nativo de risco, usado como reforco no score |
| `segmento_base_simulado` | texto | benchmark para comparar coerencia do segmento calculado |

## Campos derivados em `vw_clientes_regras_negocio`

| Campo | Papel |
| --- | --- |
| `score_relacionamento_base` | renomeia o score nativo para diferenciar da versao do projeto |
| `flag_possui_emprestimo` | binariza a posse de emprestimo |
| `flag_possui_investimento` | binariza a posse de investimento |
| `flag_potencial_upgrade_base` | transforma a flag nativa em sinal binario |
| `nivel_risco_evasao_base` | normaliza o sinal de risco em `baixo`, `medio`, `alto` |
| `limite_disponivel_calculado` | recalcula o limite disponivel para auditoria |
| `percentual_utilizacao_limite_calculado` | recalcula a utilizacao para auditoria |
| `delta_limite_disponivel` | mede divergencia entre dado informado e recalculado |
| `delta_percentual_utilizacao_limite` | mede divergencia percentual entre dado informado e recalculado |
| `ticket_medio_12m` | valor medio por transacao |
| `valor_medio_mensal_12m` | valor medio por mes no periodo |
| `transacoes_por_mes_ativo` | frequencia ajustada aos meses ativos |
| `valor_por_mes_ativo` | valor ajustado aos meses ativos |
| `faixa_maturidade_relacionamento` | bucket de tempo de casa |
| `faixa_recencia_transacional` | bucket de recencia para risco |
| `faixa_utilizacao_limite` | bucket para leitura de uso do produto |
| `flag_cartao_premium` | identifica `Gold` e `Platinum` |
| `flag_uso_intenso_limite` | identifica clientes com uso mais forte de limite |
| `flag_baixa_ativacao_limite` | identifica ociosidade de limite |
| `flag_risco_reativacao_urgente` | sinal forte para retencao imediata |
| `flag_premium_subutilizado_projeto` | identifica premium com baixa ativacao e baixa tracao |
| `flag_potencial_upgrade_projeto` | identifica clientes abaixo da categoria potencial |
| `flag_prioridade_comercial` | indica clientes com leitura forte de prioridade de carteira |

## Campos finais em `vw_clientes_score_segmentacao`

| Campo | Faixa | Papel |
| --- | --- | --- |
| `score_relacionamento_projeto` | 0 a 100 | mede forca relacional recalculada |
| `score_risco_evasao_projeto` | 0 a 100 | mede risco de perda, quanto maior pior |
| `score_oportunidade_comercial_projeto` | 0 a 100 | mede oportunidade comercial defensavel |
| `score_prioridade_geral` | 0 a 100 | combina relacionamento, oportunidade e ajuste de risco |
| `faixa_prioridade_comercial` | categorico | traduz a prioridade em alta, media ou baixa |
| `segmento_cliente_final` | categorico | segmento exclusivo final do projeto |
| `recomendacao_acao` | categorico | acao sugerida para negocio |

## Observacoes de governanca

- `score_relacionamento`, `potencial_upgrade_flag`, `risco_evasao_sinal` e `segmento_base_simulado` nao devem ser tratados como output final automatico.
- `limite_disponivel` e `percentual_utilizacao_limite` existem como colunas de origem e tambem sao recalculados para verificacao de coerencia.
- `segmento_base_simulado` e util para benchmark, nao para substituir a segmentacao do projeto.
