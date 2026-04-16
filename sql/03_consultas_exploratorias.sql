-- 03_consultas_exploratorias.sql
-- Leitura inicial da base antes da camada de score.

-- 1. Panorama geral da carteira.
SELECT
    COUNT(*) AS total_clientes,
    ROUND(AVG(valor_transacoes_12m), 2) AS valor_medio_transacionado_12m,
    ROUND(AVG(qtd_transacoes_12m), 2) AS media_transacoes_12m,
    ROUND(AVG(100.0 * limite_consumido / NULLIF(limite_credito, 0)), 2) AS media_utilizacao_limite_pct,
    ROUND(AVG(inatividade_12m), 2) AS media_inatividade_12m
FROM clientes;

-- 2. Distribuicao por categoria de cartao.
SELECT
    categoria_cartao,
    COUNT(*) AS total_clientes,
    ROUND(SUM(valor_transacoes_12m), 2) AS valor_total_12m,
    ROUND(AVG(valor_transacoes_12m), 2) AS valor_medio_12m,
    ROUND(AVG(100.0 * limite_consumido / NULLIF(limite_credito, 0)), 2) AS utilizacao_media_pct
FROM clientes
GROUP BY categoria_cartao
ORDER BY valor_total_12m DESC;

-- 3. Faixas salariais com maior concentracao de valor.
SELECT
    faixa_salarial,
    COUNT(*) AS total_clientes,
    ROUND(SUM(valor_transacoes_12m), 2) AS valor_total_12m,
    ROUND(AVG(valor_transacoes_12m), 2) AS valor_medio_12m
FROM clientes
GROUP BY faixa_salarial
ORDER BY valor_total_12m DESC;

-- 4. Clientes de maior volume transacionado.
SELECT
    id_cliente,
    nome_cliente,
    categoria_cartao,
    valor_transacoes_12m,
    qtd_transacoes_12m,
    meses_como_cliente
FROM clientes
ORDER BY valor_transacoes_12m DESC
LIMIT 10;

-- 5. Perfis com mais contatos e menor movimento.
SELECT
    id_cliente,
    nome_cliente,
    categoria_cartao,
    valor_transacoes_12m,
    qtd_transacoes_12m,
    inatividade_12m,
    contatos_12m
FROM clientes
WHERE contatos_12m >= 4
ORDER BY inatividade_12m DESC, valor_transacoes_12m ASC;

-- 6. Utilizacao media do limite por categoria e maturidade.
SELECT
    categoria_cartao,
    CASE
        WHEN meses_como_cliente >= 60 THEN 'Relacionamento consolidado'
        WHEN meses_como_cliente >= 36 THEN 'Relacionamento maduro'
        WHEN meses_como_cliente >= 18 THEN 'Relacionamento em desenvolvimento'
        ELSE 'Relacionamento recente'
    END AS faixa_relacionamento,
    COUNT(*) AS total_clientes,
    ROUND(AVG(100.0 * limite_consumido / NULLIF(limite_credito, 0)), 2) AS utilizacao_media_pct
FROM clientes
GROUP BY
    categoria_cartao,
    CASE
        WHEN meses_como_cliente >= 60 THEN 'Relacionamento consolidado'
        WHEN meses_como_cliente >= 36 THEN 'Relacionamento maduro'
        WHEN meses_como_cliente >= 18 THEN 'Relacionamento em desenvolvimento'
        ELSE 'Relacionamento recente'
    END
ORDER BY categoria_cartao, utilizacao_media_pct DESC;
