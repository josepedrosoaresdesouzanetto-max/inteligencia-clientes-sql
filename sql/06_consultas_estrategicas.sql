-- 06_consultas_estrategicas.sql
-- Consultas para uso de negocio sobre a camada final de score e segmentacao.

-- 1. Quais sao os clientes com maior score geral?
SELECT
    id_cliente,
    nome_cliente,
    categoria_cartao,
    segmento_cliente,
    score_prioridade_geral,
    score_relacionamento,
    score_risco_evasao,
    score_oportunidade_comercial
FROM vw_clientes_score_segmentacao
ORDER BY score_prioridade_geral DESC, valor_transacoes_12m DESC
LIMIT 10;

-- 2. Quais clientes concentram maior risco de evasao?
SELECT
    id_cliente,
    nome_cliente,
    categoria_cartao,
    score_risco_evasao,
    inatividade_12m,
    contatos_12m,
    valor_transacoes_12m,
    recomendacao_acao
FROM vw_clientes_score_segmentacao
ORDER BY score_risco_evasao DESC, valor_transacoes_12m ASC
LIMIT 10;

-- 3. Quais clientes apresentam maior potencial de upgrade?
SELECT
    id_cliente,
    nome_cliente,
    categoria_cartao,
    percentual_utilizacao_limite,
    valor_transacoes_12m,
    qtd_transacoes_12m,
    score_oportunidade_comercial,
    score_prioridade_geral
FROM vw_clientes_score_segmentacao
WHERE segmento_cliente = 'Cliente com potencial de upgrade'
ORDER BY score_oportunidade_comercial DESC, percentual_utilizacao_limite DESC;

-- 4. Quais clientes premium estao subutilizando o produto?
SELECT
    id_cliente,
    nome_cliente,
    categoria_cartao,
    percentual_utilizacao_limite,
    valor_transacoes_12m,
    qtd_transacoes_12m,
    score_oportunidade_comercial,
    recomendacao_acao
FROM vw_clientes_score_segmentacao
WHERE segmento_cliente = 'Cliente premium subutilizado'
ORDER BY percentual_utilizacao_limite ASC, valor_transacoes_12m DESC;

-- 5. Quais categorias concentram mais valor e prioridade?
SELECT
    categoria_cartao,
    COUNT(*) AS total_clientes,
    ROUND(SUM(valor_transacoes_12m), 2) AS valor_total_12m,
    ROUND(AVG(score_prioridade_geral), 2) AS score_prioridade_medio,
    ROUND(AVG(score_risco_evasao), 2) AS score_risco_medio
FROM vw_clientes_score_segmentacao
GROUP BY categoria_cartao
ORDER BY valor_total_12m DESC;

-- 6. Quais perfis merecem contato prioritario imediato?
SELECT
    id_cliente,
    nome_cliente,
    segmento_cliente,
    recomendacao_acao,
    score_prioridade_geral,
    score_risco_evasao,
    score_oportunidade_comercial
FROM vw_clientes_score_segmentacao
WHERE recomendacao_acao IN (
    'Reativação imediata',
    'Gestão prioritária de carteira',
    'Oferta de upgrade',
    'Ação de ativação premium'
)
ORDER BY
    CASE recomendacao_acao
        WHEN 'Reativação imediata' THEN 1
        WHEN 'Gestão prioritária de carteira' THEN 2
        WHEN 'Oferta de upgrade' THEN 3
        ELSE 4
    END,
    score_prioridade_geral DESC;

-- 7. Quais combinacoes de comportamento sugerem oportunidade comercial?
SELECT
    CASE
        WHEN categoria_cartao = 'Classic' AND percentual_utilizacao_limite >= 75 THEN 'Classic pressionado: forte sinal de upgrade'
        WHEN categoria_cartao = 'Gold' AND percentual_utilizacao_limite >= 78 THEN 'Gold pressionado: elegivel para oferta premium'
        WHEN categoria_cartao IN ('Platinum', 'Black') AND percentual_utilizacao_limite < 20 THEN 'Premium ocioso: demanda acao de ativacao'
        WHEN score_relacionamento >= 75 AND score_oportunidade_comercial >= 72 THEN 'Cliente engajado com boa resposta potencial'
        ELSE 'Demais padroes'
    END AS leitura_comercial,
    COUNT(*) AS total_clientes,
    ROUND(AVG(valor_transacoes_12m), 2) AS valor_medio_12m,
    ROUND(AVG(score_prioridade_geral), 2) AS prioridade_media
FROM vw_clientes_score_segmentacao
GROUP BY
    CASE
        WHEN categoria_cartao = 'Classic' AND percentual_utilizacao_limite >= 75 THEN 'Classic pressionado: forte sinal de upgrade'
        WHEN categoria_cartao = 'Gold' AND percentual_utilizacao_limite >= 78 THEN 'Gold pressionado: elegivel para oferta premium'
        WHEN categoria_cartao IN ('Platinum', 'Black') AND percentual_utilizacao_limite < 20 THEN 'Premium ocioso: demanda acao de ativacao'
        WHEN score_relacionamento >= 75 AND score_oportunidade_comercial >= 72 THEN 'Cliente engajado com boa resposta potencial'
        ELSE 'Demais padroes'
    END
ORDER BY prioridade_media DESC;
