# ADR-013 — Acesso por allowlist

Status: Accepted (decisão explícita de produto)
Data: 2026-10-23
Fonte: Produto §§10–14

## Contexto

Não há cadastro público; admin autoriza email previamente.

## Decisão

Enforcement server-side para app/contas; Google/email-senha; user_id identifica propriedade.

## Consequências

Auth Hook é candidato, não mecanismo único escolhido. App/IA/admin são permissões independentes.

## Limites

Registro do contexto fornecido, sem justificativa experimental inventada. Alterações exigem RQ e nova ADR quando mudarem a decisão; não editar retrospectivamente como se a escolha original fosse outra. Consulte [decisões pendentes](../OPEN_DECISIONS.md).
