# AGENTS.md

## Objetivo do repositorio

Manter um projeto de SQL analitico com cara de caso real de negocio, priorizando clareza, consistencia e rigor logico.

## Padroes obrigatorios

- escrever SQL legivel, com quebra de linhas clara e alias consistentes
- nomear tabelas, views, colunas e arquivos de forma descritiva e padronizada
- separar base, regras de negocio, score e consultas em camadas distintas
- documentar qualquer ajuste de logica que altere a interpretacao de risco ou oportunidade
- preferir regras explicitas a atalhos pouco transparentes
- evitar inflar a complexidade sem ganho analitico real

## Qualidade esperada

- coerencia entre dados, regra e output final
- comentarios curtos e uteis quando a leitura nao for obvia
- README e docs sempre atualizados com a logica vigente
- consultas pensadas para uso por negocio, nao apenas para demonstracao tecnica

## Antes de concluir mudancas

- revisar se a segmentacao continua defensavel
- revisar se os nomes dos arquivos ainda fazem sentido
- revisar se o SQL permanece consistente em estilo e indentacao
- revisar se a documentacao explica a intencao analitica sem exagero
