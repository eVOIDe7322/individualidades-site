# Backend Supabase — instruções

Leia ../AGENTS.md, PERMISSIONS, SECURITY, VERSIONING e DATA_MODEL antes de implementar. A branch de RQ-003 possui schema Core de acesso no estado declarativo e migrations; não há tabelas de Sheet/mecânicas RPG nem project-ref remoto vinculado. Não conectar produção por conveniência.

## Histórico do bootstrap técnico e workflow atual

1. No bootstrap técnico, manter apenas config/serviços locais vazios; sem SQL de produto, Auth, policies, link ou secret.
2. Para qualquer RQ de banco posterior, fechar domínio, regras, matriz de permissões e versão do RQ afetado.
3. Carregar skills Supabase e Postgres aplicáveis e consultar docs atuais.
4. Fixar CLI e consultar `--help`. O bootstrap usa Supabase CLI 2.122.0 e pg-delta; comandos variam por versão.
5. Editar estado desejado em schemas por domínio; com pg-delta a ordenação é resolvida pelo engine. Não adicionar `schema_paths` legado.
6. Gerar migration com `supabase db schema declarative sync`, revisar SQL/dados/grants/RLS e validar com `pnpm db:reset` (LOCAL).
7. Recriar LOCAL por migrations+seed e validar equivalência declarativa e pgTAP.
8. Gerar tipos locais em packages/database-types com `pnpm db:types`; cabeçalho GENERATED FILE — DO NOT EDIT MANUALLY. Revisar diff gerado.
9. Rodar integrações de Edge Functions e suíte pertinente.

Schema atual vive em schemas; história em migrations. Não reconstruir intenção lendo centenas de migrations.
Não escrever SQL agora para preencher diretórios. Escolha de tabela/tipo/constraint/política também exige skill de boas práticas Postgres antes de autoria.
Documentação técnica: [schema declarativo](https://supabase.com/docs/guides/local-development/declarative-database-schemas). Verificar diferenças de engine na CLI instalada antes de copiar comandos.

## Segurança

RLS em tabelas expostas e privadas conforme matriz. Grants não substituem RLS. UPDATE exige visibilidade e checks de linha nova. Validar auth.uid/owner_id e vínculo; múltiplos owners não cabem em coluna única.
Não confiar em user_metadata editável. Allowlist e estado vigente precisam valer inclusive para sessões existentes. Hook de criação não é autorização contínua.
Preferir invoker; SECURITY DEFINER exige motivo, escopo mínimo, search_path seguro e EXECUTE restrito. Views não podem vazar dados por bypass.
Service Role só servidor e necessidade demonstrada; nunca usar para contornar erro de permissão. Secrets fora de Git/logs. Operações privilegiadas validam caller/allowlist/papel/escopo.
Contas/links revogados não sincronizam comandos antigos sem nova autorização.

## Funções e testes

Edge Functions usam contratos compartilhados; verificar imports/runtime sem duplicar tipos. APIs pagas: autenticar → allowlist → permissão → quota/rate limit → provedor → consumo/auditoria. Sem integração paga nesta fase.
pgTAP testa SELECT/INSERT/UPDATE/DELETE em todos os papéis aplicáveis e ataques negativos; suíte privilegiada isolada não substitui teste como usuário comum.
Seeds sintéticos só LOCAL. Reset/push/SQL em produção fora do workflow automatizado e nunca para teste. Migrações remotas só com revisão e autorização explícita do ambiente.

## Separação Core / sistemas

Auth/allowlist/conta/membership/sharing/histórico são Core. Sistema de RPG não concede permissão; validar também compatibilidade entre Sheet, TemplateVersion, conteúdo e snapshots. Dados específicos não entram como colunas mecânicas da Sheet central. Estratégia relacional/JSONB/híbrida segue aberta em DECISION-057; nenhuma tabela de produto é autorizada pela ADR-018.

Operações servidor selecionam validação específica por sistema/versão confiáveis da Sheet e usam contratos/domínio públicos compatíveis com runtime. RLS central protege qualquer forma de persistência, incluindo dados específicos; módulo não pode contornar acesso. Tipos de conteúdo não formam enum global. Tipos DB são gerados somente após schema/migration aprovados.

## Estado do RQ-006

O recorte fechado em docs/rq/RQ-006-sheet-editing.md autoriza as tabelas específicas de estado corrente e a revisão genérica. A ausência de tabelas de Sheet descrita no início é histórica. Fonte física atual em schemas/sheets_core.sql, sheets_individualidades.sql, sheets_operations.sql e sheet_editing.sql; não editar tipos gerados nem resetar o banco de uso local.
