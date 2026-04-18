-- 03_consultas_exploratorias.sql
-- Leitura inicial da base oficial antes da modelagem de score.

-- 1. Panorama geral da carteira.
SELECT
    COUNT(*) AS total_clientes,
    ROUND(AVG(valor_transacoes_12m), 2) AS valor_medio_transacionado_12m,
    ROUND(AVG(qtd_transacoes_12m), 2) AS media_transacoes_12m,
    ROUND(AVG(percentual_utilizacao_limite), 2) AS media_utilizacao_limite_pct,
    ROUND(AVG(score_relacionamento), 2) AS score_relacionamento_base_medio,
    ROUND(AVG(dias_desde_ultima_transacao), 2) AS media_dias_desde_ultima_transacao
FROM clientes;

-- 2. Distribuição por categoria de cartão.
SELECT
    categoria_cartao,
    COUNT(*) AS total_clientes,
    ROUND(SUM(valor_transacoes_12m), 2) AS valor_total_12m,
    ROUND(AVG(valor_transacoes_12m), 2) AS valor_medio_12m,
    ROUND(AVG(percentual_utilizacao_limite), 2) AS utilizacao_media_pct,
    ROUND(AVG(score_relacionamento), 2) AS score_relacionamento_base_medio
FROM clientes
GROUP BY categoria_cartao
ORDER BY valor_total_12m DESC;

-- 3. Distribuição regional da carteira.
SELECT
    regiao,
    COUNT(*) AS total_clientes,
    ROUND(SUM(valor_transacoes_12m), 2) AS valor_total_12m,
    ROUND(AVG(score_relacionamento), 2) AS score_relacionamento_base_medio,
    ROUND(AVG(dias_desde_ultima_transacao), 2) AS media_dias_sem_transacao
FROM clientes
GROUP BY regiao
ORDER BY valor_total_12m DESC;

-- 4. Cruzamento entre risco nativo e segmento base simulado.
SELECT
    risco_evasao_sinal,
    segmento_base_simulado,
    COUNT(*) AS total_clientes,
    ROUND(AVG(valor_transacoes_12m), 2) AS valor_medio_12m
FROM clientes
GROUP BY risco_evasao_sinal, segmento_base_simulado
ORDER BY risco_evasao_sinal, total_clientes DESC;

-- 5. Maiores clientes por valor, com contexto de recência e risco.
SELECT
    id_cliente,
    nome_cliente,
    categoria_cartao,
    regiao,
    valor_transacoes_12m,
    qtd_transacoes_12m,
    dias_desde_ultima_transacao,
    score_relacionamento,
    risco_evasao_sinal,
    segmento_base_simulado
FROM clientes
ORDER BY valor_transacoes_12m DESC, qtd_transacoes_12m DESC
LIMIT 15;

-- 6. Contas com alto limite e baixa utilização.
SELECT
    id_cliente,
    nome_cliente,
    categoria_cartao,
    regiao,
    limite_credito,
    limite_consumido,
    limite_disponivel,
    percentual_utilizacao_limite,
    valor_transacoes_12m,
    score_relacionamento,
    segmento_base_simulado
FROM clientes
WHERE limite_credito >= 25000
  AND percentual_utilizacao_limite < 20
ORDER BY limite_credito DESC, percentual_utilizacao_limite ASC
LIMIT 20;
