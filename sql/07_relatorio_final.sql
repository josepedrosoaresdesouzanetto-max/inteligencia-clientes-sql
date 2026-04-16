-- 07_relatorio_final.sql
-- Fechamento consolidado da carteira.

-- 1. Distribuicao final por segmento.
SELECT
    segmento_cliente,
    COUNT(*) AS total_clientes,
    ROUND(SUM(valor_transacoes_12m), 2) AS valor_total_12m,
    ROUND(AVG(score_relacionamento), 2) AS score_relacionamento_medio,
    ROUND(AVG(score_risco_evasao), 2) AS score_risco_medio,
    ROUND(AVG(score_oportunidade_comercial), 2) AS score_oportunidade_medio,
    ROUND(AVG(score_prioridade_geral), 2) AS score_prioridade_medio
FROM vw_clientes_score_segmentacao
GROUP BY segmento_cliente
ORDER BY score_prioridade_medio DESC;

-- 2. Matriz executiva de recomendacoes.
SELECT
    recomendacao_acao,
    COUNT(*) AS total_clientes,
    ROUND(SUM(valor_transacoes_12m), 2) AS valor_total_12m,
    ROUND(AVG(score_prioridade_geral), 2) AS score_prioridade_medio
FROM vw_clientes_score_segmentacao
GROUP BY recomendacao_acao
ORDER BY score_prioridade_medio DESC;

-- 3. Principais nomes por segmento.
WITH ranking AS (
    SELECT
        segmento_cliente,
        nome_cliente,
        categoria_cartao,
        valor_transacoes_12m,
        score_prioridade_geral,
        ROW_NUMBER() OVER (
            PARTITION BY segmento_cliente
            ORDER BY score_prioridade_geral DESC, valor_transacoes_12m DESC
        ) AS posicao_segmento
    FROM vw_clientes_score_segmentacao
)
SELECT
    segmento_cliente,
    posicao_segmento,
    nome_cliente,
    categoria_cartao,
    valor_transacoes_12m,
    score_prioridade_geral
FROM ranking
WHERE posicao_segmento <= 3
ORDER BY segmento_cliente, posicao_segmento;

-- 4. Indicadores executivos de carteira.
SELECT
    ROUND(SUM(CASE WHEN segmento_cliente = 'Cliente estratégico' THEN valor_transacoes_12m ELSE 0 END), 2) AS valor_estrategicos,
    ROUND(SUM(CASE WHEN segmento_cliente = 'Cliente de alto potencial' THEN valor_transacoes_12m ELSE 0 END), 2) AS valor_alto_potencial,
    ROUND(SUM(CASE WHEN segmento_cliente = 'Cliente com risco de evasão' THEN valor_transacoes_12m ELSE 0 END), 2) AS valor_em_risco,
    ROUND(AVG(score_prioridade_geral), 2) AS prioridade_media_carteira,
    ROUND(AVG(percentual_utilizacao_limite), 2) AS utilizacao_media_carteira_pct
FROM vw_clientes_score_segmentacao;
