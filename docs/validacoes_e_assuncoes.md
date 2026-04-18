# Validacoes e Assuncoes

## Validacoes aplicadas

### 1. Coerencia estrutural da base

O projeto assume que o CSV oficial:

- possui `id_cliente` unico
- traz 1000 registros validos
- mantem consistencia entre `limite_credito`, `limite_consumido` e `limite_disponivel`
- mantem coerencia entre `limite_consumido` e `percentual_utilizacao_limite`

Na camada de regras, o projeto recalcula:

- `limite_disponivel`
- `percentual_utilizacao_limite`

e expoe os deltas para auditoria:

- `delta_limite_disponivel`
- `delta_percentual_utilizacao_limite`

### 2. Separacao entre sinal nativo e score do projeto

As colunas abaixo nao sao tratadas como output final automatico:

- `score_relacionamento`
- `potencial_upgrade_flag`
- `risco_evasao_sinal`
- `segmento_base_simulado`

Elas entram apenas como:

- sinal auxiliar
- benchmark
- fator de reforco em regra de negocio

### 3. Precedencia de segmentos

Foi definida uma ordem explicita para evitar sobreposicoes incoerentes:

- risco vem antes de oportunidade
- premium subutilizado vem antes de grupos genericos
- upgrade vem antes de alto potencial

### 4. Benchmark entre segmento final e segmento base

O projeto cria `vw_benchmark_segmentacao` para medir:

- total por combinacao de segmento final e segmento base
- percentual de coerencia por par
- alinhamento geral do motor com o benchmark da base

## Assuncoes de negocio

### 1. `segmento_base_simulado` nao e verdade final

Esse campo ajuda a calibrar o projeto, mas nao substitui a logica proprietaria. O repositorio trata esse segmento como benchmark de plausibilidade.

### 2. `score_relacionamento` da base ja carrega modelagem anterior

Por isso ele nao e reutilizado como score final. Ele entra apenas como componente parcial do eixo de relacionamento.

### 3. `potencial_upgrade_flag` e uma sugestao, nao uma decisao

Upgrade so e considerado quando a flag auxiliar tambem encontra suporte em:

- categoria atual
- valor e frequencia
- recencia
- risco controlado

### 4. `risco_evasao_sinal` deve ser lido em conjunto com comportamento

Risco alto sem deterioracao recente pode ser apenas um sinal exagerado da base. Da mesma forma, risco medio com muitos dias sem transacao e inatividade elevada nao deve ser subestimado.

### 5. Premium subutilizado nao significa cliente de alto valor

Na base oficial, esse grupo aparece mais como conta premium ociosa do que como cliente rentavel. Por isso o projeto trata esse segmento como oportunidade de ativacao, nao como elite de carteira.

## Limites do projeto

- a base e sintetica, mesmo com desenho plausivel
- nao ha serie temporal mensal para medir tendencia de queda ou recuperacao
- nao existe resposta historica a campanhas para validar uplift comercial
- a calibragem usa thresholds interpretaveis, nao um modelo estatistico supervisionado

## Pontos de atencao para evolucao

- adicionar historico mensal para score de tendencia
- medir resposta por segmento a acoes simuladas
- testar thresholds por percentis em vez de buckets fixos
- materializar as views finais em uma camada mart caso o projeto cresca
