# ADR-002 — Monorepo único

Status: Accepted (decisão explícita de produto)
Data: 2026-10-23
Fonte: Produto §4

## Contexto

O principal implementador precisa do contexto completo de produto, frontend e backend.

## Decisão

Manter apps/web, packages/domain, contracts, database-types e supabase no mesmo repositório.

## Consequências

Sem packages especulativos ou backend separado; uma branch/PR por capacidade vertical.

## Limites

Registro do contexto fornecido, sem justificativa experimental inventada. Alterações exigem RQ e nova ADR quando mudarem a decisão; não editar retrospectivamente como se a escolha original fosse outra. Consulte [decisões pendentes](../OPEN_DECISIONS.md).
