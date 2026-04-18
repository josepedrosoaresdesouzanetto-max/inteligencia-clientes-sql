# AGENTS.md

## Base oficial

- toda nova logica deve assumir `dados/base_inteligencia_clientes_empresarial_1000.csv` como fonte oficial
- referencias antigas a `clientes.csv` nao devem voltar para o projeto

## Padrao de SQL

- usar SQL legivel, com CTEs nomeadas pelo papel analitico
- manter alias curtos e semanticos
- separar base, regras, score, views finais e consultas em arquivos distintos
- explicitar precedencia de segmentos e thresholds de negocio

## Nomeacao

- nomes de arquivos numerados devem refletir a ordem de execucao
- tabelas e views devem usar nomes descritivos e consistentes
- colunas derivadas do projeto devem se distinguir de sinais nativos da base quando houver ambiguidade

## Documentacao

- README e docs devem refletir a logica vigente
- qualquer mudanca de score, regra ou segmento precisa atualizar a explicacao tecnica correspondente
- documentar quando uma coluna for usada como benchmark, feature auxiliar ou output final

## Validacao antes de concluir

- revisar coerencia entre CSV, tabela base, views e consultas
- validar se score e segmento continuam defensaveis
- procurar referencias antigas a categorias, colunas ou arquivos obsoletos
- checar se a documentacao explica a intencao analitica sem inflar a complexidade
