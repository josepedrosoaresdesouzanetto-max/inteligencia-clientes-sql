-- 08_relatorio_final.sql
-- Fechamento consolidado da carteira.

-- 1. Resumo executivo da carteira.
SELECT
    COUNT(*) AS total_clientes,
    ROUND(SUM(valor_transacoes_12m), 2) AS valor_total_carteira_12m,
    ROUND(AVG(score_prioridade_geral), 2) AS score_prioridade_medio,
    ROUND(AVG(score_relacionamento_projeto), 2) AS score_relacionamento_medio,
    ROUND(AVG(score_risco_evasao_projeto), 2) AS score_risco_medio,
    ROUND(AVG(score_oportunidade_comercial_projeto), 2) AS score_oportunidade_media
FROM vw_clientes_score_segmentacao;

-- 2. Distribuição por segmento e prioridade.
SELECT
    segmento_cliente_final,
    faixa_prioridade_comercial,
    total_clientes,
    valor_total_12m,
    score_relacionamento_medio,
    score_risco_medio,
    score_oportunidade_medio,
    score_prioridade_medio
FROM vw_distribuicao_segmentos_finais
ORDER BY score_prioridade_medio DESC, total_clientes DESC;

-- 3. Resumo por recomendação de ação.
SELECT
    recomendacao_acao,
    COUNT(*) AS total_clientes,
    ROUND(SUM(valor_transacoes_12m), 2) AS valor_total_12m,
    ROUND(AVG(score_prioridade_geral), 2) AS score_prioridade_medio
FROM vw_clientes_score_segmentacao
GROUP BY recomendacao_acao
ORDER BY score_prioridade_medio DESC, total_clientes DESC;

-- 4. Benchmark entre segmento final e segmento base.
SELECT
    segmento_cliente_final,
    segmento_base_simulado,
    total_clientes,
    coerencia_pct
FROM vw_benchmark_segmentacao
ORDER BY total_clientes DESC, segmento_cliente_final, segmento_base_simulado;

-- 5. Regiões com maior valor em segmentos nobres.
SELECT
    regiao,
    SUM(CASE WHEN segmento_cliente_final = 'Cliente estratégico' THEN 1 ELSE 0 END) AS clientes_estrategicos,
    SUM(CASE WHEN segmento_cliente_final = 'Cliente de alto potencial' THEN 1 ELSE 0 END) AS clientes_alto_potencial,
    ROUND(SUM(CASE WHEN segmento_cliente_final IN ('Cliente estratégico', 'Cliente de alto potencial') THEN valor_transacoes_12m ELSE 0 END), 2) AS valor_segmentos_nobres,
    ROUND(AVG(score_prioridade_geral), 2) AS score_prioridade_medio
FROM vw_clientes_score_segmentacao
GROUP BY regiao
ORDER BY valor_segmentos_nobres DESC, clientes_estrategicos DESC;
