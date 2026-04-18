-- 01_criacao_tabelas.sql
-- Camada base aderente ao CSV oficial do projeto.

DROP TABLE IF EXISTS clientes;

CREATE TABLE clientes (
    id_cliente TEXT PRIMARY KEY,
    nome_cliente TEXT NOT NULL,
    sexo TEXT NOT NULL CHECK (sexo IN ('F', 'M')),
    idade INTEGER NOT NULL CHECK (idade BETWEEN 18 AND 99),
    estado_civil TEXT NOT NULL,
    escolaridade TEXT NOT NULL,
    faixa_salarial TEXT NOT NULL,
    renda_mensal_estimada NUMERIC NOT NULL CHECK (renda_mensal_estimada >= 0),
    categoria_cartao TEXT NOT NULL CHECK (categoria_cartao IN ('Blue', 'Silver', 'Gold', 'Platinum')),
    meses_como_cliente INTEGER NOT NULL CHECK (meses_como_cliente >= 0),
    cidade TEXT NOT NULL,
    regiao TEXT NOT NULL CHECK (regiao IN ('Norte', 'Nordeste', 'Centro-Oeste', 'Sudeste', 'Sul')),
    canal_preferencial TEXT NOT NULL,
    possui_emprestimo TEXT NOT NULL,
    possui_investimento TEXT NOT NULL,
    qtd_transacoes_12m INTEGER NOT NULL CHECK (qtd_transacoes_12m >= 0),
    valor_transacoes_12m NUMERIC NOT NULL CHECK (valor_transacoes_12m >= 0),
    inatividade_12m INTEGER NOT NULL CHECK (inatividade_12m BETWEEN 0 AND 12),
    contatos_12m INTEGER NOT NULL CHECK (contatos_12m >= 0),
    dias_desde_ultima_transacao INTEGER NOT NULL CHECK (dias_desde_ultima_transacao >= 0),
    data_ultima_transacao TEXT NOT NULL,
    limite_credito NUMERIC NOT NULL CHECK (limite_credito > 0),
    limite_consumido NUMERIC NOT NULL CHECK (limite_consumido >= 0 AND limite_consumido <= limite_credito),
    limite_disponivel NUMERIC NOT NULL CHECK (limite_disponivel >= 0),
    percentual_utilizacao_limite NUMERIC NOT NULL CHECK (percentual_utilizacao_limite BETWEEN 0 AND 100),
    score_relacionamento NUMERIC NOT NULL CHECK (score_relacionamento BETWEEN 0 AND 100),
    potencial_upgrade_flag TEXT NOT NULL,
    risco_evasao_sinal TEXT NOT NULL,
    segmento_base_simulado TEXT NOT NULL
);

CREATE INDEX idx_clientes_categoria_cartao ON clientes (categoria_cartao);
CREATE INDEX idx_clientes_regiao ON clientes (regiao);
CREATE INDEX idx_clientes_score_relacionamento_base ON clientes (score_relacionamento);
CREATE INDEX idx_clientes_dias_ultima_transacao ON clientes (dias_desde_ultima_transacao);
CREATE INDEX idx_clientes_segmento_base ON clientes (segmento_base_simulado);
