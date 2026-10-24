# ADR-009 — Estado declarativo de banco

Status: Accepted (decisão explícita de produto)
Data: 2026-10-23
Fonte: Produto §§8–9,56

## Contexto

Ler centenas de migrations não deve ser necessário para saber o estado atual.

## Decisão

supabase/schemas guarda estado; migrations guarda evolução; tipos são gerados.

## Consequências

Engine/ordem e geração de migration serão definidos no bootstrap; nenhum SQL de produto agora.

## Limites

Registro do contexto fornecido, sem justificativa experimental inventada. Alterações exigem RQ e nova ADR quando mudarem a decisão; não editar retrospectivamente como se a escolha original fosse outra. Consulte [decisões pendentes](../OPEN_DECISIONS.md).
