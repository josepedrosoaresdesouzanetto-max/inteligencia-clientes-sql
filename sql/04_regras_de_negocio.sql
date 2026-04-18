-- 04_regras_de_negocio.sql
-- Camada semantica com metricas derivadas, validacoes e flags auxiliares.

DROP VIEW IF EXISTS vw_clientes_regras_negocio;

CREATE VIEW vw_clientes_regras_negocio AS
SELECT
    c.id_cliente,
    c.nome_cliente,
    c.sexo,
    c.idade,
    c.estado_civil,
    c.escolaridade,
    c.faixa_salarial,
    c.renda_mensal_estimada,
    c.categoria_cartao,
    c.meses_como_cliente,
    c.cidade,
    c.regiao,
    c.canal_preferencial,
    c.possui_emprestimo,
    c.possui_investimento,
    c.qtd_transacoes_12m,
    c.valor_transacoes_12m,
    c.inatividade_12m,
    c.contatos_12m,
    c.dias_desde_ultima_transacao,
    c.data_ultima_transacao,
    c.limite_credito,
    c.limite_consumido,
    c.limite_disponivel,
    c.percentual_utilizacao_limite,
    c.score_relacionamento AS score_relacionamento_base,
    c.potencial_upgrade_flag,
    c.risco_evasao_sinal,
    c.segmento_base_simulado,
    CASE
        WHEN UPPER(c.possui_emprestimo) = 'SIM' THEN 1
        ELSE 0
    END AS flag_possui_emprestimo,
    CASE
        WHEN UPPER(c.possui_investimento) = 'SIM' THEN 1
        ELSE 0
    END AS flag_possui_investimento,
    CASE
        WHEN UPPER(c.potencial_upgrade_flag) = 'SIM' THEN 1
        ELSE 0
    END AS flag_potencial_upgrade_base,
    CASE
        WHEN LOWER(c.risco_evasao_sinal) = 'alto' THEN 'alto'
        WHEN LOWER(c.risco_evasao_sinal) LIKE 'm%dio' THEN 'medio'
        ELSE 'baixo'
    END AS nivel_risco_evasao_base,
    ROUND(c.limite_credito - c.limite_consumido, 2) AS limite_disponivel_calculado,
    ROUND(100.0 * c.limite_consumido / NULLIF(c.limite_credito, 0), 2) AS percentual_utilizacao_limite_calculado,
    ROUND(ABS(c.limite_disponivel - (c.limite_credito - c.limite_consumido)), 2) AS delta_limite_disponivel,
    ROUND(
        ABS(
            c.percentual_utilizacao_limite
            - (100.0 * c.limite_consumido / NULLIF(c.limite_credito, 0))
        ),
        2
    ) AS delta_percentual_utilizacao_limite,
    ROUND(c.valor_transacoes_12m / NULLIF(c.qtd_transacoes_12m, 0), 2) AS ticket_medio_12m,
    ROUND(c.valor_transacoes_12m / 12.0, 2) AS valor_medio_mensal_12m,
    ROUND(c.qtd_transacoes_12m / NULLIF(12.0 - c.inatividade_12m, 0), 2) AS transacoes_por_mes_ativo,
    ROUND(c.valor_transacoes_12m / NULLIF(12.0 - c.inatividade_12m, 0), 2) AS valor_por_mes_ativo,
    CASE
        WHEN c.meses_como_cliente >= 120 THEN 'relacionamento consolidado'
        WHEN c.meses_como_cliente >= 72 THEN 'relacionamento maduro'
        WHEN c.meses_como_cliente >= 36 THEN 'relacionamento em desenvolvimento'
        ELSE 'relacionamento recente'
    END AS faixa_maturidade_relacionamento,
    CASE
        WHEN c.dias_desde_ultima_transacao <= 15 THEN 'muito recente'
        WHEN c.dias_desde_ultima_transacao <= 30 THEN 'recente'
        WHEN c.dias_desde_ultima_transacao <= 60 THEN 'monitorar'
        WHEN c.dias_desde_ultima_transacao <= 90 THEN 'frio'
        ELSE 'muito frio'
    END AS faixa_recencia_transacional,
    CASE
        WHEN c.percentual_utilizacao_limite < 10 THEN 'ociosidade critica'
        WHEN c.percentual_utilizacao_limite < 20 THEN 'baixa utilizacao'
        WHEN c.percentual_utilizacao_limite < 40 THEN 'utilizacao equilibrada'
        WHEN c.percentual_utilizacao_limite < 55 THEN 'uso relevante'
        ELSE 'uso intenso'
    END AS faixa_utilizacao_limite,
    CASE
        WHEN c.categoria_cartao IN ('Gold', 'Platinum') THEN 1
        ELSE 0
    END AS flag_cartao_premium,
    CASE
        WHEN c.percentual_utilizacao_limite >= 55 THEN 1
        ELSE 0
    END AS flag_uso_intenso_limite,
    CASE
        WHEN c.percentual_utilizacao_limite < 15 THEN 1
        ELSE 0
    END AS flag_baixa_ativacao_limite,
    CASE
        WHEN c.dias_desde_ultima_transacao >= 120
             OR c.inatividade_12m >= 5
             OR LOWER(c.risco_evasao_sinal) = 'alto'
        THEN 1
        ELSE 0
    END AS flag_risco_reativacao_urgente,
    CASE
        WHEN c.categoria_cartao IN ('Gold', 'Platinum')
             AND c.percentual_utilizacao_limite < 18
             AND c.valor_transacoes_12m < 15000
             AND c.qtd_transacoes_12m < 25
             AND c.dias_desde_ultima_transacao >= 20
        THEN 1
        ELSE 0
    END AS flag_premium_subutilizado_projeto,
    CASE
        WHEN c.categoria_cartao = 'Blue'
             AND (
                 CASE WHEN c.valor_transacoes_12m >= 24000 THEN 1 ELSE 0 END
                 + CASE WHEN c.qtd_transacoes_12m >= 50 THEN 1 ELSE 0 END
                 + CASE WHEN c.percentual_utilizacao_limite >= 38 THEN 1 ELSE 0 END
                 + CASE WHEN c.score_relacionamento >= 60 THEN 1 ELSE 0 END
                 + CASE WHEN UPPER(c.potencial_upgrade_flag) = 'SIM' THEN 1 ELSE 0 END
             ) >= 3
             AND c.dias_desde_ultima_transacao <= 30
             AND c.inatividade_12m <= 2
             AND LOWER(c.risco_evasao_sinal) <> 'alto'
        THEN 1
        WHEN c.categoria_cartao = 'Silver'
             AND (
                 CASE WHEN c.valor_transacoes_12m >= 26000 THEN 1 ELSE 0 END
                 + CASE WHEN c.qtd_transacoes_12m >= 45 THEN 1 ELSE 0 END
                 + CASE WHEN c.percentual_utilizacao_limite >= 38 THEN 1 ELSE 0 END
                 + CASE WHEN c.score_relacionamento >= 58 THEN 1 ELSE 0 END
                 + CASE WHEN UPPER(c.potencial_upgrade_flag) = 'SIM' THEN 1 ELSE 0 END
             ) >= 3
             AND c.dias_desde_ultima_transacao <= 30
             AND c.inatividade_12m <= 2
             AND LOWER(c.risco_evasao_sinal) <> 'alto'
        THEN 1
        ELSE 0
    END AS flag_potencial_upgrade_projeto,
    CASE
        WHEN c.valor_transacoes_12m >= 30000
             AND c.score_relacionamento >= 65
             AND c.dias_desde_ultima_transacao <= 30
             AND LOWER(c.risco_evasao_sinal) <> 'alto'
        THEN 1
        ELSE 0
    END AS flag_prioridade_comercial
FROM clientes AS c;
