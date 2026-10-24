# SPEC-019 — Deployment

Status: DRAFT — não aprovado para implementação integral.

## Objetivo

Fechar reprodução LOCAL e publicação PRODUCTION.

## Entradas

BOOTSTRAP_PLAN, ENV, segurança. Fontes são datadas em [SOURCES](../SOURCES.md).

## Saídas

Runbook/hosting/CI/secrets/rollback.

## Dependências

SPEC-014/018; decisão 010.

## Critério de conclusão

Checkout limpo reproduz checks; testes não alcançam produção; hosting por ADR.
Registrar evidências, decisões encerradas e testes/casos de aceite. Pendência não relacionada pode continuar aberta; pendência que muda comportamento desta capacidade bloqueia seu RQ.

## Base conhecida e trabalho restante

Decisões explícitas estão em [BUSINESS_RULES](../BUSINESS_RULES.md), com limites em [OPEN_DECISIONS](../OPEN_DECISIONS.md). Este documento define o trabalho de especificação, não inventa a resposta final. Próxima revisão deve anexar saídas concretas, fonte/regra e decisão de aceite por capacidade.
