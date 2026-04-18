-- 05_score_e_segmentacao.sql
-- Score proprietario e segmentacao final alinhados a base oficial.

DROP VIEW IF EXISTS vw_clientes_score_segmentacao;

CREATE VIEW vw_clientes_score_segmentacao AS
WITH componentes AS (
    SELECT
        r.*,
        CASE
            WHEN r.score_relacionamento_base >= 80 THEN 25
            WHEN r.score_relacionamento_base >= 65 THEN 20
            WHEN r.score_relacionamento_base >= 50 THEN 15
            WHEN r.score_relacionamento_base >= 35 THEN 10
            ELSE 5
        END AS comp_rel_base,
        CASE
            WHEN r.valor_transacoes_12m >= 60000 THEN 20
            WHEN r.valor_transacoes_12m >= 35000 THEN 16
            WHEN r.valor_transacoes_12m >= 20000 THEN 12
            WHEN r.valor_transacoes_12m >= 10000 THEN 8
            ELSE 4
        END AS comp_rel_valor,
        CASE
            WHEN r.qtd_transacoes_12m >= 70 THEN 15
            WHEN r.qtd_transacoes_12m >= 50 THEN 12
            WHEN r.qtd_transacoes_12m >= 30 THEN 9
            WHEN r.qtd_transacoes_12m >= 15 THEN 6
            ELSE 3
        END AS comp_rel_frequencia,
        CASE
            WHEN r.meses_como_cliente >= 120 THEN 10
            WHEN r.meses_como_cliente >= 84 THEN 8
            WHEN r.meses_como_cliente >= 48 THEN 6
            WHEN r.meses_como_cliente >= 24 THEN 4
            ELSE 2
        END AS comp_rel_maturidade,
        CASE
            WHEN r.dias_desde_ultima_transacao <= 15 AND r.inatividade_12m <= 1 THEN 10
            WHEN r.dias_desde_ultima_transacao <= 30 AND r.inatividade_12m <= 2 THEN 8
            WHEN r.dias_desde_ultima_transacao <= 60 AND r.inatividade_12m <= 3 THEN 6
            WHEN r.dias_desde_ultima_transacao <= 90 THEN 3
            ELSE 1
        END AS comp_rel_recencia,
        CASE
            WHEN r.percentual_utilizacao_limite BETWEEN 20 AND 55 THEN 10
            WHEN r.percentual_utilizacao_limite BETWEEN 55.01 AND 70.79 THEN 8
            WHEN r.percentual_utilizacao_limite BETWEEN 10 AND 19.99 THEN 6
            ELSE 3
        END AS comp_rel_utilizacao,
        CASE
            WHEN r.flag_possui_investimento = 1 AND r.flag_possui_emprestimo = 1 THEN 10
            WHEN r.flag_possui_investimento = 1 OR r.flag_possui_emprestimo = 1 THEN 7
            WHEN r.flag_prioridade_comercial = 1 THEN 5
            ELSE 2
        END AS comp_rel_profundidade,
        CASE
            WHEN r.dias_desde_ultima_transacao >= 120 THEN 25
            WHEN r.dias_desde_ultima_transacao >= 90 THEN 18
            WHEN r.dias_desde_ultima_transacao >= 60 THEN 12
            WHEN r.dias_desde_ultima_transacao >= 30 THEN 6
            ELSE 2
        END AS comp_risco_recencia,
        CASE
            WHEN r.inatividade_12m >= 5 THEN 20
            WHEN r.inatividade_12m = 4 THEN 16
            WHEN r.inatividade_12m = 3 THEN 11
            WHEN r.inatividade_12m = 2 THEN 6
            WHEN r.inatividade_12m = 1 THEN 3
            ELSE 0
        END AS comp_risco_inatividade,
        CASE
            WHEN r.valor_transacoes_12m < 8000 OR r.qtd_transacoes_12m < 12 THEN 15
            WHEN r.valor_transacoes_12m < 15000 OR r.qtd_transacoes_12m < 20 THEN 10
            WHEN r.valor_transacoes_12m < 25000 OR r.qtd_transacoes_12m < 30 THEN 6
            ELSE 2
        END AS comp_risco_baixa_atividade,
        CASE
            WHEN r.contatos_12m >= 5 THEN 10
            WHEN r.contatos_12m = 4 THEN 8
            WHEN r.contatos_12m = 3 THEN 5
            WHEN r.contatos_12m = 2 THEN 2
            ELSE 0
        END AS comp_risco_contato,
        CASE
            WHEN r.percentual_utilizacao_limite < 8 THEN 10
            WHEN r.percentual_utilizacao_limite < 15 THEN 7
            WHEN r.percentual_utilizacao_limite < 25 THEN 4
            ELSE 1
        END AS comp_risco_utilizacao,
        CASE
            WHEN r.nivel_risco_evasao_base = 'alto' THEN 15
            WHEN r.nivel_risco_evasao_base = 'medio' THEN 8
            ELSE 2
        END AS comp_risco_base,
        CASE
            WHEN r.score_relacionamento_base < 20 THEN 5
            WHEN r.score_relacionamento_base < 35 THEN 3
            ELSE 0
        END AS comp_risco_relacionamento,
        CASE
            WHEN r.valor_transacoes_12m >= 50000 AND r.qtd_transacoes_12m >= 60 THEN 20
            WHEN r.valor_transacoes_12m >= 30000 AND r.qtd_transacoes_12m >= 40 THEN 16
            WHEN r.valor_transacoes_12m >= 18000 AND r.qtd_transacoes_12m >= 25 THEN 12
            WHEN r.valor_transacoes_12m >= 10000 AND r.qtd_transacoes_12m >= 15 THEN 8
            ELSE 4
        END AS comp_opp_tracao,
        CASE
            WHEN r.dias_desde_ultima_transacao <= 20
                 AND r.inatividade_12m <= 1
                 AND r.nivel_risco_evasao_base = 'baixo'
            THEN 20
            WHEN r.dias_desde_ultima_transacao <= 35
                 AND r.inatividade_12m <= 2
                 AND r.nivel_risco_evasao_base <> 'alto'
            THEN 16
            WHEN r.dias_desde_ultima_transacao <= 50
                 AND r.inatividade_12m <= 3
            THEN 12
            ELSE 6
        END AS comp_opp_prontidao,
        CASE
            WHEN r.flag_potencial_upgrade_projeto = 1 THEN 20
            WHEN r.categoria_cartao IN ('Gold', 'Platinum')
                 AND r.flag_premium_subutilizado_projeto = 1
            THEN 14
            WHEN r.categoria_cartao = 'Silver'
                 AND r.valor_transacoes_12m >= 25000
            THEN 12
            ELSE 5
        END AS comp_opp_gap_categoria,
        CASE
            WHEN r.percentual_utilizacao_limite BETWEEN 25 AND 60 THEN 10
            WHEN r.percentual_utilizacao_limite BETWEEN 15 AND 24.99 THEN 8
            WHEN r.percentual_utilizacao_limite < 15 AND r.flag_cartao_premium = 1 THEN 7
            ELSE 4
        END AS comp_opp_limite,
        CASE
            WHEN r.meses_como_cliente >= 72 THEN 10
            WHEN r.meses_como_cliente >= 36 THEN 8
            WHEN r.meses_como_cliente >= 18 THEN 6
            ELSE 3
        END AS comp_opp_maturidade,
        CASE
            WHEN r.flag_possui_investimento = 0 AND r.score_relacionamento_base >= 60 THEN 5
            WHEN r.flag_possui_investimento = 0 AND r.score_relacionamento_base >= 45 THEN 3
            ELSE 1
        END AS comp_opp_cross_sell,
        CASE
            WHEN r.flag_potencial_upgrade_base = 1 AND r.flag_potencial_upgrade_projeto = 1 THEN 15
            WHEN r.flag_potencial_upgrade_base = 1 THEN 10
            WHEN r.flag_potencial_upgrade_projeto = 1 THEN 8
            ELSE 3
        END AS comp_opp_sinal_base
    FROM vw_clientes_regras_negocio AS r
),
scores AS (
    SELECT
        c.*,
        ROUND(
            c.comp_rel_base
            + c.comp_rel_valor
            + c.comp_rel_frequencia
            + c.comp_rel_maturidade
            + c.comp_rel_recencia
            + c.comp_rel_utilizacao
            + c.comp_rel_profundidade,
            2
        ) AS score_relacionamento_projeto,
        ROUND(
            c.comp_risco_recencia
            + c.comp_risco_inatividade
            + c.comp_risco_baixa_atividade
            + c.comp_risco_contato
            + c.comp_risco_utilizacao
            + c.comp_risco_base
            + c.comp_risco_relacionamento,
            2
        ) AS score_risco_evasao_projeto,
        ROUND(
            c.comp_opp_tracao
            + c.comp_opp_prontidao
            + c.comp_opp_gap_categoria
            + c.comp_opp_limite
            + c.comp_opp_maturidade
            + c.comp_opp_cross_sell
            + c.comp_opp_sinal_base,
            2
        ) AS score_oportunidade_comercial_projeto
    FROM componentes AS c
)
SELECT
    s.*,
    ROUND(
        (s.score_relacionamento_projeto * 0.40)
        + (s.score_oportunidade_comercial_projeto * 0.35)
        + ((100 - s.score_risco_evasao_projeto) * 0.25),
        2
    ) AS score_prioridade_geral,
    CASE
        WHEN (
            (s.score_relacionamento_projeto * 0.40)
            + (s.score_oportunidade_comercial_projeto * 0.35)
            + ((100 - s.score_risco_evasao_projeto) * 0.25)
        ) >= 78 THEN 'Alta prioridade comercial'
        WHEN (
            (s.score_relacionamento_projeto * 0.40)
            + (s.score_oportunidade_comercial_projeto * 0.35)
            + ((100 - s.score_risco_evasao_projeto) * 0.25)
        ) >= 60 THEN 'Media prioridade comercial'
        ELSE 'Baixa prioridade comercial'
    END AS faixa_prioridade_comercial,
    CASE
        WHEN s.score_risco_evasao_projeto >= 70
             OR s.flag_risco_reativacao_urgente = 1
        THEN 'Cliente com risco de evasao'
        WHEN s.flag_premium_subutilizado_projeto = 1
             AND s.score_risco_evasao_projeto < 70
        THEN 'Cliente premium subutilizado'
        WHEN s.score_relacionamento_projeto >= 82
             AND s.score_oportunidade_comercial_projeto >= 70
             AND s.score_risco_evasao_projeto <= 30
             AND s.valor_transacoes_12m >= 55000
             AND s.qtd_transacoes_12m >= 60
        THEN 'Cliente estrategico'
        WHEN s.flag_potencial_upgrade_projeto = 1
             AND s.score_oportunidade_comercial_projeto >= 65
             AND s.score_risco_evasao_projeto < 50
        THEN 'Cliente com potencial de upgrade'
        WHEN s.score_relacionamento_projeto >= 68
             AND s.score_oportunidade_comercial_projeto >= 68
             AND s.score_risco_evasao_projeto < 45
        THEN 'Cliente de alto potencial'
        WHEN s.score_risco_evasao_projeto >= 45
             OR (s.dias_desde_ultima_transacao >= 60 AND s.score_relacionamento_base < 45)
        THEN 'Cliente em atencao'
        ELSE 'Cliente estavel'
    END AS segmento_cliente_final,
    CASE
        WHEN s.score_risco_evasao_projeto >= 70
             OR s.flag_risco_reativacao_urgente = 1
        THEN 'Plano de retencao e reativacao'
        WHEN s.flag_premium_subutilizado_projeto = 1
             AND s.score_risco_evasao_projeto < 70
        THEN 'Acao de ativacao premium'
        WHEN s.flag_potencial_upgrade_projeto = 1
             AND s.score_oportunidade_comercial_projeto >= 65
        THEN 'Oferta de upgrade consultivo'
        WHEN s.score_relacionamento_projeto >= 82
             AND s.score_risco_evasao_projeto <= 30
        THEN 'Gestao prioritaria de carteira'
        WHEN s.score_oportunidade_comercial_projeto >= 68
             AND s.score_risco_evasao_projeto < 45
        THEN 'Campanha consultiva de crescimento'
        WHEN s.score_risco_evasao_projeto >= 45
        THEN 'Monitoramento comercial assistido'
        ELSE 'Relacionamento de manutencao'
    END AS recomendacao_acao,
    CASE
        WHEN s.segmento_base_simulado = (
            CASE
                WHEN s.score_risco_evasao_projeto >= 70
                     OR s.flag_risco_reativacao_urgente = 1
                THEN 'risco_evasao'
                WHEN s.flag_premium_subutilizado_projeto = 1
                     AND s.score_risco_evasao_projeto < 70
                THEN 'premium_subutilizado'
                WHEN s.score_relacionamento_projeto >= 82
                     AND s.score_oportunidade_comercial_projeto >= 70
                     AND s.score_risco_evasao_projeto <= 30
                     AND s.valor_transacoes_12m >= 55000
                     AND s.qtd_transacoes_12m >= 60
                THEN 'estrategico'
                WHEN s.flag_potencial_upgrade_projeto = 1
                     AND s.score_oportunidade_comercial_projeto >= 65
                     AND s.score_risco_evasao_projeto < 50
                THEN 'potencial_upgrade'
                WHEN s.score_relacionamento_projeto >= 68
                     AND s.score_oportunidade_comercial_projeto >= 68
                     AND s.score_risco_evasao_projeto < 45
                THEN 'alto_potencial'
                WHEN s.score_risco_evasao_projeto >= 45
                     OR (s.dias_desde_ultima_transacao >= 60 AND s.score_relacionamento_base < 45)
                THEN 'atencao'
                ELSE 'estavel'
            END
        ) THEN 'coerente'
        ELSE 'divergente'
    END AS status_coerencia_segmentacao
FROM scores AS s;
