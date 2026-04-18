-- 02_carga_ou_insercao.sql
-- Carga da base oficial para SQLite.
--
-- Este script foi pensado para execução no shell sqlite3.
-- O projeto mantém o CSV oficial como ativo central, em vez de replicar
-- manualmente 1000 linhas em INSERT.

DELETE FROM clientes;

.mode csv
.import --skip 1 dados/base_inteligencia_clientes_empresarial_1000.csv clientes

-- Validações básicas após a carga.
SELECT COUNT(*) AS total_registros FROM clientes;

SELECT
    COUNT(DISTINCT id_cliente) AS total_ids_distintos,
    COUNT(*) - COUNT(DISTINCT id_cliente) AS ids_duplicados
FROM clientes;

SELECT
    MIN(data_ultima_transacao) AS menor_data_ultima_transacao,
    MAX(data_ultima_transacao) AS maior_data_ultima_transacao
FROM clientes;
