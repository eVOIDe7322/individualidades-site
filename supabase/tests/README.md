# PostgreSQL e RLS

`access.test.sql` valida o subconjunto Core de acesso do RQ-003 em uma transação revertida. Inclui grants privados/default, hooks, provisionamento, auditoria, role operator, acesso com JWT ativo e as quatro operações RLS antes/depois de revogação, além de DISABLED/refresh.

Execute somente contra o Supabase LOCAL: `pnpm exec supabase test db --local supabase/tests/access.test.sql`. A tabela `rq003_access_probe` existe apenas dentro da transação de teste e não aparece em migration/schema declarativo. Não testa tabelas de Sheet, porque nenhuma foi implementada. Futuras suítes devem cobrir cada entidade/ação/papel, incluindo owner_id forjado, revogação e isolamento privado.


RQ-005: sheets.test.sql acrescenta 46 asserções (total com acesso: 93). `pnpm test:rq005` também testa a Data API real, concorrência e Chromium em projeto descartável, sem resetar o projeto de uso local.
