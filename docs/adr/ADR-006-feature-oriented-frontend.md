# ADR-006 — Frontend vertical por feature

Status: Accepted (decisão explícita de produto)
Data: 2026-10-23
Fonte: Produto §5

## Contexto

Responsabilidades específicas devem ser localizáveis e não depósitos globais.

## Decisão

Organizar components/queries/mutations/model/tests por capacidade; shared/ui só genérico.

## Consequências

Importar APIs públicas e evitar ciclos. Não criar toda árvore de features antes de uso.

## Limites

Registro do contexto fornecido, sem justificativa experimental inventada. Alterações exigem RQ e nova ADR quando mudarem a decisão; não editar retrospectivamente como se a escolha original fosse outra. Consulte [decisões pendentes](../OPEN_DECISIONS.md).
