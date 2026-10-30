# Estado declarativo

`access.sql` contém apenas o subconjunto Core do RQ-003: allowlist, estado/capacidades de acesso, auditoria, hooks, RPCs e retenção. As tabelas permanecem no schema privado `app_private`; nenhuma tabela Sheet ou mecânica de RPG está implementada.

Para mudanças, edite o estado atual em `schemas/`, gere e revise migrations pelo fluxo pg-delta, faça reset somente LOCAL, compare novamente o estado declarativo e execute pgTAP. O histórico fica em `migrations/`; não altere migrations antigas para esconder uma evolução.

Organização física Core/sistemas de ficha e estratégia dos dados específicos aguardam DATA_MODEL/DECISION-057 e RQs de dados. Não criar schema SQL por RPG nem colunas/tabelas universais por inferência da árvore de domínio.

## RQ-005

O estado atual inclui sheets_core.sql (metadados/permissões), sheets_individualidades.sql (estado inicial tipado) e sheets_operations.sql (composição/fluxo atômico). O registro anterior de ausência de tabelas refere-se ao RQ-003. Papel global sheet_api definido em ../roles.sql e migration bootstrap; nenhuma capacidade CREATE permanece no runtime. `pnpm test:rq005` recria somente a fixture rq005-sheet-test, valida 93 asserções e remove seus volumes ao terminar.
