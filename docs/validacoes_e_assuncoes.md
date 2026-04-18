# Validações e Assunções

## Validações Aplicadas

### 1. Coerência Estrutural da Base

O projeto assume que o CSV oficial:

- possui `id_cliente` único
- traz 1.000 registros válidos
- mantém consistência entre `limite_credito`, `limite_consumido` e `limite_disponivel`
- mantém coerência entre `limite_consumido` e `percentual_utilizacao_limite`

Na camada de regras, o projeto recalcula:

- `limite_disponivel`
- `percentual_utilizacao_limite`

e expõe os deltas para auditoria:

- `delta_limite_disponivel`
- `delta_percentual_utilizacao_limite`

### 2. Separação entre Sinal Nativo e Score do Projeto

As colunas abaixo não são tratadas como saída final automática:

- `score_relacionamento`
- `potencial_upgrade_flag`
- `risco_evasao_sinal`
- `segmento_base_simulado`

Elas entram apenas como:

- sinal auxiliar
- benchmark
- fator de reforço em regra de negócio

### 3. Precedência de Segmentos

Foi definida uma ordem explícita para evitar sobreposições incoerentes:

- risco vem antes de oportunidade
- cliente premium subutilizado vem antes de grupos genéricos
- potencial de upgrade vem antes de alto potencial

### 4. Benchmark entre Segmento Final e Segmento Base

O projeto cria `vw_benchmark_segmentacao` para medir:

- total por combinação de segmento final e segmento base
- percentual de coerência por combinação
- alinhamento geral do motor com o benchmark da base

## Assunções de Negócio

### 1. `segmento_base_simulado` não é verdade final

Esse campo ajuda a calibrar o projeto, mas não substitui a lógica proprietária. O repositório trata esse segmento como benchmark de plausibilidade.

### 2. `score_relacionamento` da base já carrega modelagem anterior

Por isso, ele não é reutilizado como score final. Entra apenas como componente parcial do eixo de relacionamento.

### 3. `potencial_upgrade_flag` é uma sugestão, e não uma decisão

O potencial de upgrade só é considerado quando a flag auxiliar também encontra suporte em:

- categoria atual
- valor e frequência
- recência
- risco controlado

### 4. `risco_evasao_sinal` deve ser lido em conjunto com o comportamento

Risco alto sem deterioração recente pode ser apenas um sinal exagerado da base. Da mesma forma, risco médio com muitos dias sem transação e inatividade elevada não deve ser subestimado.

### 5. Cliente premium subutilizado não significa cliente de alto valor

Na base oficial, esse grupo aparece mais como conta premium ociosa do que como cliente rentável. Por isso, o projeto trata esse segmento como oportunidade de ativação, e não como elite da carteira.

## Limites do Projeto

- a base é sintética, mesmo com desenho plausível
- não há série temporal mensal para medir tendência de queda ou recuperação
- não existe resposta histórica a campanhas para validar uplift comercial
- a calibragem usa limiares interpretáveis, e não um modelo estatístico supervisionado

## Pontos de Atenção para Evolução

- adicionar histórico mensal para score de tendência
- medir resposta por segmento a ações simuladas
- testar limiares por percentis, em vez de buckets fixos
- materializar as views finais em uma camada mart caso o projeto cresça
