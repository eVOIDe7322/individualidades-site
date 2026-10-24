# SPEC-015 — Data Model

Status: DRAFT — não aprovado para implementação integral.

## Objetivo

Traduzir domínio fechado em modelo persistido.

## Entradas

DOMAIN_MODEL, CONTENT_MODEL, PERMISSIONS, VERSIONING. Fontes são datadas em [SOURCES](../SOURCES.md).

## Saídas

Dicionário, constraints, políticas, índices e transações.

## Dependências

SPEC-003/006/012/014.

## Critério de conclusão

Cada campo/constraint justificado; nenhuma tabela por inferência de formulário.
Registrar evidências, decisões encerradas e testes/casos de aceite. Pendência não relacionada pode continuar aberta; pendência que muda comportamento desta capacidade bloqueia seu RQ.

## Base conhecida e trabalho restante

Decisões explícitas estão em [BUSINESS_RULES](../BUSINESS_RULES.md), com limites em [OPEN_DECISIONS](../OPEN_DECISIONS.md). Este documento define o trabalho de especificação, não inventa a resposta final. Próxima revisão deve anexar saídas concretas, fonte/regra e decisão de aceite por capacidade.
