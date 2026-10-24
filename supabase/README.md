# Supabase

Ambiente Supabase local reproduzível, sem schema de produto nem link remoto. `supabase/config.toml` fixa pg-delta e Auth local desabilitada; CLI 2.122.0 fica versionado como devDependency. Endpoints são loopback: API 54321, Postgres 54322, shadow Postgres 54320, Studio 54323 e Mailpit 54324. `schemas` guardará estado atual; `migrations`, evolução; `functions`, operações privilegiadas; `tests`, pgTAP/RLS. Consulte [AGENTS](AGENTS.md), [RQ-002](../docs/rq/RQ-002-technical-bootstrap.md) e [plano](../docs/BOOTSTRAP_PLAN.md).
