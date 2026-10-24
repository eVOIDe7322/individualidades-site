# ADR-014 — Autosave com dirty e fila offline

Status: Accepted (decisão explícita de produto)
Data: 2026-10-23
Fonte: Produto §§30–34

## Contexto

Salvar sem mudanças é inútil; edições offline precisam sobreviver e conflitos devem ser detectados.

## Decisão

Tentar a cada 10 s enquanto dirty; preferir IndexedDB; detectar revisão antes de gravar.

## Consequências

Granularidade e resolução de conflito permanecem abertas. Proposta optimistic concurrency não está promovida a política final.

## Limites

Registro do contexto fornecido, sem justificativa experimental inventada. Alterações exigem RQ e nova ADR quando mudarem a decisão; não editar retrospectivamente como se a escolha original fosse outra. Consulte [decisões pendentes](../OPEN_DECISIONS.md).
