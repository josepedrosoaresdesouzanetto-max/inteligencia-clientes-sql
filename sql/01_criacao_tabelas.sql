-- 01_criacao_tabelas.sql
-- Camada base do projeto.

DROP TABLE IF EXISTS clientes;

CREATE TABLE clientes (
    id_cliente INTEGER PRIMARY KEY,
    nome_cliente TEXT NOT NULL,
    idade INTEGER NOT NULL CHECK (idade BETWEEN 18 AND 99),
    sexo TEXT NOT NULL,
    estado_civil TEXT NOT NULL,
    escolaridade TEXT NOT NULL,
    faixa_salarial TEXT NOT NULL,
    categoria_cartao TEXT NOT NULL CHECK (categoria_cartao IN ('Classic', 'Gold', 'Platinum', 'Black')),
    limite_credito NUMERIC NOT NULL CHECK (limite_credito > 0),
    limite_consumido NUMERIC NOT NULL CHECK (limite_consumido >= 0 AND limite_consumido <= limite_credito),
    valor_transacoes_12m NUMERIC NOT NULL CHECK (valor_transacoes_12m >= 0),
    qtd_transacoes_12m INTEGER NOT NULL CHECK (qtd_transacoes_12m >= 0),
    inatividade_12m INTEGER NOT NULL CHECK (inatividade_12m BETWEEN 0 AND 12),
    contatos_12m INTEGER NOT NULL CHECK (contatos_12m >= 0),
    meses_como_cliente INTEGER NOT NULL CHECK (meses_como_cliente >= 1)
);

CREATE INDEX idx_clientes_categoria_cartao ON clientes (categoria_cartao);
CREATE INDEX idx_clientes_valor_transacoes ON clientes (valor_transacoes_12m);
CREATE INDEX idx_clientes_inatividade ON clientes (inatividade_12m);
CREATE INDEX idx_clientes_meses_relacionamento ON clientes (meses_como_cliente);
