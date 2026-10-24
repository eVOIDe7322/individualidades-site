# ADR-008 — Contratos compartilhados Zod

Status: Accepted (decisão explícita de produto)
Data: 2026-10-23
Fonte: Produto §7

## Contexto

Frontend e operações server-side não devem duplicar payloads.

## Decisão

packages/contracts centraliza comandos/respostas/DTOs e validações compartilhadas em Zod.

## Consequências

Verificar compatibilidade com runtime Edge; não confundir contratos com autorização.

## Limites

Registro do contexto fornecido, sem justificativa experimental inventada. Alterações exigem RQ e nova ADR quando mudarem a decisão; não editar retrospectivamente como se a escolha original fosse outra. Consulte [decisões pendentes](../OPEN_DECISIONS.md).
