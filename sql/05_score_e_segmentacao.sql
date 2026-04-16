-- 05_score_e_segmentacao.sql
-- Score proprietario e segmentacao final da carteira.

DROP VIEW IF EXISTS vw_clientes_score_segmentacao;

CREATE VIEW vw_clientes_score_segmentacao AS
WITH base AS (
    SELECT
        m.*,
        CASE
            WHEN m.valor_transacoes_12m >= 120000 THEN 30
            WHEN m.valor_transacoes_12m >= 80000 THEN 26
            WHEN m.valor_transacoes_12m >= 50000 THEN 22
            WHEN m.valor_transacoes_12m >= 30000 THEN 16
            WHEN m.valor_transacoes_12m >= 15000 THEN 10
            ELSE 5
        END AS score_valor,
        CASE
            WHEN m.qtd_transacoes_12m >= 110 THEN 20
            WHEN m.qtd_transacoes_12m >= 85 THEN 16
            WHEN m.qtd_transacoes_12m >= 60 THEN 12
            WHEN m.qtd_transacoes_12m >= 40 THEN 8
            ELSE 4
        END AS score_recorrencia,
        CASE
            WHEN m.meses_como_cliente >= 60 THEN 15
            WHEN m.meses_como_cliente >= 36 THEN 12
            WHEN m.meses_como_cliente >= 24 THEN 9
            WHEN m.meses_como_cliente >= 12 THEN 6
            ELSE 3
        END AS score_maturidade,
        CASE
            WHEN m.percentual_utilizacao_limite BETWEEN 25 AND 69.99 THEN 15
            WHEN m.percentual_utilizacao_limite BETWEEN 70 AND 84.99 THEN 12
            WHEN m.percentual_utilizacao_limite BETWEEN 15 AND 24.99 THEN 9
            WHEN m.percentual_utilizacao_limite BETWEEN 85 AND 94.99 THEN 8
            WHEN m.percentual_utilizacao_limite < 15 THEN 5
            ELSE 4
        END AS score_uso_limite,
        CASE
            WHEN m.inatividade_12m <= 1 AND m.contatos_12m <= 2 THEN 20
            WHEN m.inatividade_12m <= 2 AND m.contatos_12m <= 3 THEN 16
            WHEN m.inatividade_12m <= 3 AND m.contatos_12m <= 4 THEN 12
            WHEN m.inatividade_12m <= 4 AND m.contatos_12m <= 5 THEN 8
            ELSE 4
        END AS score_engajamento,
        CASE
            WHEN m.inatividade_12m >= 5 THEN 40
            WHEN m.inatividade_12m = 4 THEN 32
            WHEN m.inatividade_12m = 3 THEN 24
            WHEN m.inatividade_12m = 2 THEN 16
            WHEN m.inatividade_12m = 1 THEN 8
            ELSE 0
        END AS score_inatividade_risco,
        CASE
            WHEN m.valor_transacoes_12m < 10000 THEN 20
            WHEN m.valor_transacoes_12m < 20000 THEN 14
            WHEN m.valor_transacoes_12m < 35000 THEN 8
            ELSE 2
        END AS score_baixo_valor_risco,
        CASE
            WHEN m.qtd_transacoes_12m < 25 THEN 20
            WHEN m.qtd_transacoes_12m < 40 THEN 14
            WHEN m.qtd_transacoes_12m < 60 THEN 8
            ELSE 2
        END AS score_baixa_recorrencia_risco,
        CASE
            WHEN m.contatos_12m >= 6 THEN 10
            WHEN m.contatos_12m >= 4 THEN 6
            WHEN m.contatos_12m = 3 THEN 4
            ELSE 1
        END AS score_pressao_contato_risco,
        CASE
            WHEN m.percentual_utilizacao_limite < 10 OR m.percentual_utilizacao_limite > 90 THEN 10
            WHEN m.percentual_utilizacao_limite BETWEEN 10 AND 19.99 THEN 6
            WHEN m.percentual_utilizacao_limite BETWEEN 80 AND 90 THEN 6
            ELSE 2
        END AS score_anomalia_utilizacao_risco,
        CASE
            WHEN m.valor_transacoes_12m >= 80000 AND m.qtd_transacoes_12m >= 85 THEN 25
            WHEN m.valor_transacoes_12m >= 50000 AND m.qtd_transacoes_12m >= 70 THEN 20
            WHEN m.valor_transacoes_12m >= 30000 AND m.qtd_transacoes_12m >= 45 THEN 14
            ELSE 8
        END AS score_fit_valor_oportunidade,
        CASE
            WHEN m.inatividade_12m <= 1 AND m.contatos_12m <= 2 THEN 25
            WHEN m.inatividade_12m <= 2 AND m.contatos_12m <= 3 THEN 20
            WHEN m.inatividade_12m <= 3 AND m.contatos_12m <= 4 THEN 14
            ELSE 8
        END AS score_abertura_relacao_oportunidade,
        CASE
            WHEN m.categoria_cartao = 'Classic'
                 AND (
                     m.valor_transacoes_12m >= 50000
                     OR m.qtd_transacoes_12m >= 80
                     OR m.percentual_utilizacao_limite >= 75
                 ) THEN 25
            WHEN m.categoria_cartao = 'Gold'
                 AND (
                     (m.valor_transacoes_12m >= 75000 AND m.qtd_transacoes_12m >= 85)
                     OR m.percentual_utilizacao_limite >= 82
                 ) THEN 16
            WHEN m.categoria_cartao IN ('Platinum', 'Black')
                 AND m.percentual_utilizacao_limite < 20
                 AND m.valor_transacoes_12m < 50000 THEN 18
            WHEN m.categoria_cartao IN ('Classic', 'Gold')
                 AND m.percentual_utilizacao_limite >= 70 THEN 14
            ELSE 8
        END AS score_gap_categoria_oportunidade,
        CASE
            WHEN m.meses_como_cliente >= 36 THEN 10
            WHEN m.meses_como_cliente >= 24 THEN 8
            WHEN m.meses_como_cliente >= 12 THEN 6
            ELSE 4
        END AS score_maturidade_oportunidade,
        CASE
            WHEN m.percentual_utilizacao_limite BETWEEN 20 AND 69.99 THEN 15
            WHEN m.percentual_utilizacao_limite BETWEEN 70 AND 84.99 THEN 12
            WHEN m.percentual_utilizacao_limite < 20 THEN 9
            ELSE 6
        END AS score_espaco_limite_oportunidade
    FROM vw_clientes_metricas AS m
),
scores AS (
    SELECT
        base.*,
        (
            base.score_valor
            + base.score_recorrencia
            + base.score_maturidade
            + base.score_uso_limite
            + base.score_engajamento
        ) AS score_relacionamento,
        (
            base.score_inatividade_risco
            + base.score_baixo_valor_risco
            + base.score_baixa_recorrencia_risco
            + base.score_pressao_contato_risco
            + base.score_anomalia_utilizacao_risco
        ) AS score_risco_evasao,
        (
            base.score_fit_valor_oportunidade
            + base.score_abertura_relacao_oportunidade
            + base.score_gap_categoria_oportunidade
            + base.score_maturidade_oportunidade
            + base.score_espaco_limite_oportunidade
        ) AS score_oportunidade_comercial
    FROM base
)
SELECT
    s.*,
    ROUND(
        (s.score_relacionamento * 0.45)
        + (s.score_oportunidade_comercial * 0.35)
        + ((100 - s.score_risco_evasao) * 0.20),
        1
    ) AS score_prioridade_geral,
    CASE
        WHEN s.score_risco_evasao >= 70 THEN 'Cliente com risco de evasão'
        WHEN s.categoria_cartao IN ('Platinum', 'Black')
             AND s.percentual_utilizacao_limite < 20
             AND s.valor_transacoes_12m < 45000
             AND s.qtd_transacoes_12m < 40
             AND s.score_risco_evasao < 70
        THEN 'Cliente premium subutilizado'
        WHEN s.score_relacionamento >= 85
             AND s.score_risco_evasao < 35
             AND s.valor_transacoes_12m >= 70000
             AND s.qtd_transacoes_12m >= 75
             AND s.meses_como_cliente >= 36
        THEN 'Cliente estratégico'
        WHEN (
            (
                s.categoria_cartao = 'Classic'
                AND (
                    s.valor_transacoes_12m >= 45000
                    OR s.qtd_transacoes_12m >= 75
                    OR s.percentual_utilizacao_limite >= 75
                )
            )
            OR (
                s.categoria_cartao = 'Gold'
                AND s.percentual_utilizacao_limite >= 78
                AND (
                    s.valor_transacoes_12m >= 60000
                    OR s.qtd_transacoes_12m >= 90
                )
            )
        ) AND s.score_risco_evasao < 55
        THEN 'Cliente com potencial de upgrade'
        WHEN s.score_oportunidade_comercial >= 72
             AND s.score_relacionamento >= 75
             AND s.score_risco_evasao < 35
        THEN 'Cliente de alto potencial'
        WHEN s.score_risco_evasao >= 45
             OR (s.inatividade_12m >= 3 AND s.qtd_transacoes_12m < 50)
        THEN 'Cliente em atenção'
        ELSE 'Cliente estável'
    END AS segmento_cliente,
    CASE
        WHEN s.score_risco_evasao >= 70 THEN 'Reativação imediata'
        WHEN s.categoria_cartao IN ('Platinum', 'Black')
             AND s.percentual_utilizacao_limite < 20
             AND s.valor_transacoes_12m < 45000
             AND s.qtd_transacoes_12m < 40
        THEN 'Ação de ativação premium'
        WHEN (
            (
                s.categoria_cartao = 'Classic'
                AND (
                    s.valor_transacoes_12m >= 45000
                    OR s.qtd_transacoes_12m >= 75
                    OR s.percentual_utilizacao_limite >= 75
                )
            )
            OR (
                s.categoria_cartao = 'Gold'
                AND s.percentual_utilizacao_limite >= 78
                AND (
                    s.valor_transacoes_12m >= 60000
                    OR s.qtd_transacoes_12m >= 90
                )
            )
        ) THEN 'Oferta de upgrade'
        WHEN s.score_relacionamento >= 85 AND s.score_risco_evasao < 35 THEN 'Gestão prioritária de carteira'
        WHEN s.score_oportunidade_comercial >= 72 THEN 'Oferta comercial consultiva'
        WHEN s.score_risco_evasao >= 45 THEN 'Monitoramento próximo'
        ELSE 'Relacionamento de manutenção'
    END AS recomendacao_acao
FROM scores AS s;
