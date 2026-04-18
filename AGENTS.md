# AGENTS.md

## Base Oficial

- toda nova lógica deve assumir `dados/base_inteligencia_clientes_empresarial_1000.csv` como fonte oficial
- referências antigas a `clientes.csv` não devem voltar ao projeto

## Padrão de SQL

- usar SQL legível, com CTEs nomeadas de acordo com o papel analítico
- manter aliases curtos, consistentes e semânticos
- separar base, regras, score, views finais e consultas em arquivos distintos
- explicitar a precedência dos segmentos e os limiares de negócio

## Nomeação

- nomes de arquivos numerados devem refletir a ordem de execução
- tabelas e views devem usar nomes descritivos e consistentes
- colunas derivadas do projeto devem se distinguir dos sinais nativos da base quando houver ambiguidade

## Documentação

- README e documentação devem refletir a lógica vigente
- qualquer mudança de score, regra ou segmento precisa atualizar a explicação técnica correspondente
- documentar quando uma coluna for usada como benchmark, sinal auxiliar ou saída final

## Validação Antes de Concluir

- revisar a coerência entre CSV, tabela base, views e consultas
- validar se score e segmentação continuam defensáveis
- procurar referências antigas a categorias, colunas ou arquivos obsoletos
- checar se a documentação explica a intenção analítica com clareza, sem inflar a complexidade
