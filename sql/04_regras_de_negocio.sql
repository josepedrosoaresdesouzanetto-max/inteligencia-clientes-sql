-- 04_regras_de_negocio.sql
-- Camada derivada com metricas e flags de negocio.

DROP VIEW IF EXISTS vw_clientes_metricas;

CREATE VIEW vw_clientes_metricas AS
SELECT
    c.id_cliente,
    c.nome_cliente,
    c.idade,
    c.sexo,
    c.estado_civil,
    c.escolaridade,
    c.faixa_salarial,
    c.categoria_cartao,
    c.limite_credito,
    c.limite_consumido,
    c.valor_transacoes_12m,
    c.qtd_transacoes_12m,
    c.inatividade_12m,
    c.contatos_12m,
    c.meses_como_cliente,
    ROUND(100.0 * c.limite_consumido / NULLIF(c.limite_credito, 0), 2) AS percentual_utilizacao_limite,
    ROUND(c.limite_credito - c.limite_consumido, 2) AS limite_disponivel,
    ROUND(1.0 * c.valor_transacoes_12m / NULLIF(c.qtd_transacoes_12m, 0), 2) AS ticket_medio,
    ROUND(1.0 * c.valor_transacoes_12m / 12, 2) AS valor_medio_mensal_12m,
    ROUND(1.0 * c.qtd_transacoes_12m / NULLIF(12 - c.inatividade_12m, 0), 2) AS transacoes_por_mes_ativo,
    CASE
        WHEN c.categoria_cartao IN ('Platinum', 'Black') THEN 1
        ELSE 0
    END AS flag_cartao_premium,
    CASE
        WHEN c.categoria_cartao = 'Classic' THEN 1
        ELSE 0
    END AS flag_cartao_entrada,
    CASE
        WHEN c.categoria_cartao IN ('Platinum', 'Black')
             AND 100.0 * c.limite_consumido / NULLIF(c.limite_credito, 0) < 20
             AND c.valor_transacoes_12m < 45000
        THEN 1
        ELSE 0
    END AS flag_premium_subutilizado,
    CASE
        WHEN (
            c.categoria_cartao = 'Classic'
            AND (
                c.valor_transacoes_12m >= 45000
                OR c.qtd_transacoes_12m >= 75
                OR 100.0 * c.limite_consumido / NULLIF(c.limite_credito, 0) >= 75
            )
        ) THEN 1
        WHEN (
            c.categoria_cartao = 'Gold'
            AND 100.0 * c.limite_consumido / NULLIF(c.limite_credito, 0) >= 78
            AND (
                c.valor_transacoes_12m >= 60000
                OR c.qtd_transacoes_12m >= 90
            )
        ) THEN 1
        ELSE 0
    END AS flag_potencial_upgrade,
    CASE
        WHEN c.inatividade_12m <= 1 AND c.contatos_12m <= 2 THEN 'Engajamento forte'
        WHEN c.inatividade_12m <= 2 AND c.contatos_12m <= 3 THEN 'Engajamento saudavel'
        WHEN c.inatividade_12m <= 3 AND c.contatos_12m <= 4 THEN 'Engajamento moderado'
        ELSE 'Engajamento fragil'
    END AS status_engajamento,
    CASE
        WHEN c.meses_como_cliente >= 60 THEN 'Relacionamento consolidado'
        WHEN c.meses_como_cliente >= 36 THEN 'Relacionamento maduro'
        WHEN c.meses_como_cliente >= 18 THEN 'Relacionamento em desenvolvimento'
        ELSE 'Relacionamento recente'
    END AS faixa_relacionamento
FROM clientes AS c;
