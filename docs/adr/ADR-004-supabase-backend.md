# ADR-004 — Supabase como backend

Status: Accepted (decisão explícita de produto)
Data: 2026-10-23
Fonte: Produto §3

## Contexto

Banco, autenticação e operações server-side pertencem ao Supabase.

## Decisão

PostgreSQL/Auth/Data API/RLS; RPC quando apropriado; Edge para secrets; Realtime quando necessário.

## Consequências

Sem apps/api Node/FastAPI. Configuração e enforcement dependem de SPECs e provas locais.

## Limites

Registro do contexto fornecido, sem justificativa experimental inventada. Alterações exigem RQ e nova ADR quando mudarem a decisão; não editar retrospectivamente como se a escolha original fosse outra. Consulte [decisões pendentes](../OPEN_DECISIONS.md).
