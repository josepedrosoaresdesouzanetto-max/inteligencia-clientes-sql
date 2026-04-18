-- 06_consultas_estrategicas.sql
-- Consultas orientadas a negocio sobre a camada final.

-- 1. Clientes com maior score geral.
SELECT
    id_cliente,
    nome_cliente,
    regiao,
    categoria_cartao,
    segmento_cliente_final,
    faixa_prioridade_comercial,
    score_prioridade_geral,
    score_relacionamento_projeto,
    score_risco_evasao_projeto,
    score_oportunidade_comercial_projeto
FROM vw_clientes_score_segmentacao
ORDER BY score_prioridade_geral DESC, valor_transacoes_12m DESC
LIMIT 20;

-- 2. Clientes que devem ser priorizados pela equipe comercial.
SELECT
    id_cliente,
    nome_cliente,
    regiao,
    canal_preferencial,
    segmento_cliente_final,
    recomendacao_acao,
    score_prioridade_geral,
    score_oportunidade_comercial_projeto
FROM vw_clientes_score_segmentacao
WHERE faixa_prioridade_comercial = 'Alta prioridade comercial'
  AND segmento_cliente_final NOT IN ('Cliente com risco de evasao')
ORDER BY score_prioridade_geral DESC, score_oportunidade_comercial_projeto DESC
LIMIT 25;

-- 3. Clientes com alto valor e baixo risco.
SELECT
    id_cliente,
    nome_cliente,
    regiao,
    categoria_cartao,
    valor_transacoes_12m,
    score_relacionamento_projeto,
    score_risco_evasao_projeto,
    score_prioridade_geral
FROM vw_clientes_score_segmentacao
WHERE valor_transacoes_12m >= 40000
  AND score_risco_evasao_projeto <= 30
ORDER BY valor_transacoes_12m DESC, score_prioridade_geral DESC
LIMIT 20;

-- 4. Clientes com maior risco de evasao.
SELECT
    id_cliente,
    nome_cliente,
    regiao,
    categoria_cartao,
    dias_desde_ultima_transacao,
    inatividade_12m,
    contatos_12m,
    score_risco_evasao_projeto,
    recomendacao_acao
FROM vw_clientes_score_segmentacao
WHERE segmento_cliente_final = 'Cliente com risco de evasao'
ORDER BY score_risco_evasao_projeto DESC, dias_desde_ultima_transacao DESC
LIMIT 25;

-- 5. Clientes premium subutilizados.
SELECT
    id_cliente,
    nome_cliente,
    regiao,
    categoria_cartao,
    limite_credito,
    percentual_utilizacao_limite,
    valor_transacoes_12m,
    dias_desde_ultima_transacao,
    recomendacao_acao
FROM vw_clientes_score_segmentacao
WHERE segmento_cliente_final = 'Cliente premium subutilizado'
ORDER BY percentual_utilizacao_limite ASC, limite_credito DESC
LIMIT 25;

-- 6. Clientes com potencial de upgrade.
SELECT
    id_cliente,
    nome_cliente,
    regiao,
    categoria_cartao,
    valor_transacoes_12m,
    qtd_transacoes_12m,
    percentual_utilizacao_limite,
    score_oportunidade_comercial_projeto,
    recomendacao_acao
FROM vw_clientes_score_segmentacao
WHERE segmento_cliente_final = 'Cliente com potencial de upgrade'
ORDER BY score_oportunidade_comercial_projeto DESC, valor_transacoes_12m DESC
LIMIT 25;

-- 7. Regioes com maior concentracao de clientes estrategicos e de alto potencial.
SELECT
    regiao,
    COUNT(*) AS total_clientes,
    SUM(CASE WHEN segmento_cliente_final = 'Cliente estrategico' THEN 1 ELSE 0 END) AS clientes_estrategicos,
    SUM(CASE WHEN segmento_cliente_final = 'Cliente de alto potencial' THEN 1 ELSE 0 END) AS clientes_alto_potencial,
    ROUND(SUM(valor_transacoes_12m), 2) AS valor_total_12m,
    ROUND(AVG(score_prioridade_geral), 2) AS score_prioridade_medio
FROM vw_clientes_score_segmentacao
GROUP BY regiao
ORDER BY clientes_estrategicos DESC, clientes_alto_potencial DESC, valor_total_12m DESC;

-- 8. Perfis associados a alto limite e baixa utilizacao.
SELECT
    categoria_cartao,
    regiao,
    faixa_utilizacao_limite,
    COUNT(*) AS total_clientes,
    ROUND(AVG(limite_credito), 2) AS limite_medio,
    ROUND(AVG(percentual_utilizacao_limite), 2) AS utilizacao_media_pct,
    ROUND(AVG(valor_transacoes_12m), 2) AS valor_medio_12m
FROM vw_clientes_score_segmentacao
WHERE limite_credito >= 20000
  AND percentual_utilizacao_limite < 20
GROUP BY categoria_cartao, regiao, faixa_utilizacao_limite
ORDER BY limite_medio DESC, total_clientes DESC;

-- 9. Distribuicao final da carteira por segmento calculado.
SELECT
    segmento_cliente_final,
    COUNT(*) AS total_clientes,
    ROUND(SUM(valor_transacoes_12m), 2) AS valor_total_12m,
    ROUND(AVG(score_prioridade_geral), 2) AS score_prioridade_medio
FROM vw_clientes_score_segmentacao
GROUP BY segmento_cliente_final
ORDER BY score_prioridade_medio DESC;

-- 10. Coerencia entre segmento final e segmento base simulado.
SELECT
    segmento_cliente_final,
    segmento_base_simulado,
    COUNT(*) AS total_clientes,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS participacao_pct
FROM vw_clientes_score_segmentacao
GROUP BY segmento_cliente_final, segmento_base_simulado
ORDER BY total_clientes DESC, segmento_cliente_final, segmento_base_simulado;
