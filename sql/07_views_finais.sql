-- 07_views_finais.sql
-- Views finais para consumo comercial e benchmark analitico.

DROP VIEW IF EXISTS vw_clientes_prioridade_comercial;
DROP VIEW IF EXISTS vw_distribuicao_segmentos_finais;
DROP VIEW IF EXISTS vw_benchmark_segmentacao;

CREATE VIEW vw_clientes_prioridade_comercial AS
SELECT
    id_cliente,
    nome_cliente,
    cidade,
    regiao,
    canal_preferencial,
    categoria_cartao,
    segmento_cliente_final,
    faixa_prioridade_comercial,
    recomendacao_acao,
    score_prioridade_geral,
    score_relacionamento_projeto,
    score_risco_evasao_projeto,
    score_oportunidade_comercial_projeto,
    valor_transacoes_12m,
    qtd_transacoes_12m,
    dias_desde_ultima_transacao,
    potencial_upgrade_flag,
    risco_evasao_sinal,
    segmento_base_simulado
FROM vw_clientes_score_segmentacao;

CREATE VIEW vw_distribuicao_segmentos_finais AS
SELECT
    segmento_cliente_final,
    faixa_prioridade_comercial,
    COUNT(*) AS total_clientes,
    ROUND(SUM(valor_transacoes_12m), 2) AS valor_total_12m,
    ROUND(AVG(score_relacionamento_projeto), 2) AS score_relacionamento_medio,
    ROUND(AVG(score_risco_evasao_projeto), 2) AS score_risco_medio,
    ROUND(AVG(score_oportunidade_comercial_projeto), 2) AS score_oportunidade_medio,
    ROUND(AVG(score_prioridade_geral), 2) AS score_prioridade_medio
FROM vw_clientes_score_segmentacao
GROUP BY segmento_cliente_final, faixa_prioridade_comercial;

CREATE VIEW vw_benchmark_segmentacao AS
WITH base AS (
    SELECT
        segmento_cliente_final,
        segmento_base_simulado,
        CASE
            WHEN segmento_cliente_final = 'Cliente estrategico' THEN 'estrategico'
            WHEN segmento_cliente_final = 'Cliente de alto potencial' THEN 'alto_potencial'
            WHEN segmento_cliente_final = 'Cliente estavel' THEN 'estavel'
            WHEN segmento_cliente_final = 'Cliente em atencao' THEN 'atencao'
            WHEN segmento_cliente_final = 'Cliente com risco de evasao' THEN 'risco_evasao'
            WHEN segmento_cliente_final = 'Cliente premium subutilizado' THEN 'premium_subutilizado'
            WHEN segmento_cliente_final = 'Cliente com potencial de upgrade' THEN 'potencial_upgrade'
        END AS segmento_projeto_normalizado
    FROM vw_clientes_score_segmentacao
)
SELECT
    segmento_cliente_final,
    segmento_base_simulado,
    COUNT(*) AS total_clientes,
    SUM(CASE WHEN segmento_base_simulado = segmento_projeto_normalizado THEN 1 ELSE 0 END) AS total_coerentes,
    ROUND(
        100.0 * SUM(CASE WHEN segmento_base_simulado = segmento_projeto_normalizado THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS coerencia_pct
FROM base
GROUP BY segmento_cliente_final, segmento_base_simulado;
