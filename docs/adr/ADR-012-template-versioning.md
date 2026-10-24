# ADR-012 — Templates versionados

Status: Accepted (decisão explícita de produto)
Data: 2026-10-23
Fonte: Produto §§19–20

## Contexto

Novas fichas devem herdar uma versão conhecida e estável.

## Decisão

Somente templates geram fichas; preservar template_id e template_version.

## Consequências

Sem duplicação arbitrária e sem atualização silenciosa. Migração futura exige especificação.

## Limites

Registro do contexto fornecido, sem justificativa experimental inventada. Alterações exigem RQ e nova ADR quando mudarem a decisão; não editar retrospectivamente como se a escolha original fosse outra. Consulte [decisões pendentes](../OPEN_DECISIONS.md).
