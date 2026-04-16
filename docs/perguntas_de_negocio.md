# Perguntas de Negócio

## Perguntas centrais que o projeto responde

### 1. Quais são os clientes com maior prioridade geral?

Por que importa:

Ajuda a gestão de carteira a saber quem merece atenção imediata por relevância combinada de valor, oportunidade e baixo risco.

Onde responder:

- `sql/06_consultas_estrategicas.sql`

### 2. Quem apresenta maior risco de evasão?

Por que importa:

Permite ação preventiva antes da perda de receita ou do esfriamento completo da relação.

Onde responder:

- `sql/06_consultas_estrategicas.sql`
- `sql/07_relatorio_final.sql`

### 3. Quais clientes deveriam receber oferta de upgrade?

Por que importa:

Identifica clientes cujo comportamento já superou o padrão da categoria atual.

Onde responder:

- `sql/06_consultas_estrategicas.sql`

### 4. Quais clientes premium estão subutilizando o produto?

Por que importa:

Mostra onde existe espaço para ativação de valor sem depender de aquisição de novos clientes.

Onde responder:

- `sql/06_consultas_estrategicas.sql`

### 5. Quais categorias de cartão concentram mais valor?

Por que importa:

Ajuda a entender em quais categorias a carteira está mais concentrada e qual o retorno médio por grupo.

Onde responder:

- `sql/03_consultas_exploratorias.sql`
- `sql/06_consultas_estrategicas.sql`

### 6. Quais perfis merecem contato prioritário?

Por que importa:

A operação comercial não consegue agir sobre toda a base ao mesmo tempo. Essa leitura ajuda a ordenar esforço.

Onde responder:

- `sql/06_consultas_estrategicas.sql`
- `sql/07_relatorio_final.sql`

### 7. Como a carteira se distribui entre valor, risco e oportunidade?

Por que importa:

Oferece visão executiva da base e mostra se a carteira está saudável ou pressionada.

Onde responder:

- `sql/07_relatorio_final.sql`

### 8. Quais padrões comportamentais sugerem oportunidade comercial?

Por que importa:

Traduz dados transacionais em hipóteses acionáveis para CRM e inteligência comercial.

Onde responder:

- `sql/06_consultas_estrategicas.sql`

## Leituras complementares

- clientes com muito valor e baixa fricção tendem a exigir gestão relacional, não apenas campanha
- clientes premium subutilizados pedem ativação, não necessariamente aumento de limite
- clientes em risco devem ser lidos antes de qualquer tentativa de upsell
