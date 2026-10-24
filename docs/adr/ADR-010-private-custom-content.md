# ADR-010 — Biblioteca personalizada privada

Status: Accepted (decisão explícita de produto)
Data: 2026-10-23
Fonte: Produto §24

## Contexto

Conteúdo personalizado pertence exclusivamente ao criador.

## Decisão

owner_id = identidade validada pelo banco; RLS impede leitura/listagem alheia.

## Consequências

Admin não recebe exceção implícita. Testes negativos obrigatórios.

## Limites

Registro do contexto fornecido, sem justificativa experimental inventada. Alterações exigem RQ e nova ADR quando mudarem a decisão; não editar retrospectivamente como se a escolha original fosse outra. Consulte [decisões pendentes](../OPEN_DECISIONS.md).
