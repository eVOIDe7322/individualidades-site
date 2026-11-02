# RQ-023 — Diretório de acesso à plataforma

## Status

DONE — 2026-11-02, aprovado pelo usuário após revisão. Scope CORE. Implementação local e evidências integradas em main no commit de RQ-023.

## Context

A página administrativa de convites autoriza e convida um email, mas não mostra quem já foi autorizado. Pedido explícito do usuário em 2026-11-01: exibir a lista de pessoas autorizadas e estados de acesso/convite. A página existente `/admin/users/invitations` e a Edge Function `admin-invite` são o fluxo atual.

## Objective

Acrescentar ao painel existente uma listagem administrativa de emails autorizados, estado efetivo da autorização/conta e estado de convite/conta Auth, mantendo a ação de enviar convites.

## Business Rules

- [CORE-ACCESS-001–007](../BUSINESS_RULES.md) continuam aplicáveis.
- A listagem é de acesso à plataforma, nunca membership ou acesso a fichas.
- DECISION-013 limita a leitura do log de auditoria ao operador autorizado. Este RQ não expõe eventos nem motivos de auditoria ao System Admin.

## Related Specs

- [SPEC-004 — Accounts and Access](../spec/SPEC-004.md): identidade, allowlist e autorização administrativa.
- [SPEC-014 — Security](../spec/SPEC-014.md): serviço privilegiado e falha fechada.
- [PERMISSIONS](../PERMISSIONS.md): allowlist permanece invisível para usuários não administrativos.

## Related ADRs

- [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md): capacidade Core, independente de sistema RPG.

## Penpot Reference

Sem novo frame neste recorte. A página administrativa existente recebe uma tabela Core compacta na mesma página; frames e fichas de sistemas RPG não são alterados.

## Scope

Scope: CORE. Atualiza o diretório de acesso junto ao formulário de convite. Nenhuma feature ou regra RPG é envolvida.

## Out of Scope

- Exclusão permanente de identidades Auth, dados ou linhas de auditoria.
- Reativação pela tabela; uma autorização revogada permanece visível como histórico.
- Alterar estado de conta, cargo administrativo ou identidade Auth.
- Ler ou exibir o log de auditoria e motivos.
- Criar/editar usuários fora do fluxo atual de convite.
- Operações hospedadas ou implantação remota.

## Domain Changes

Sem novas entidades. A listagem é uma projeção de `authorized_emails`, estado agregado de `account_access` e estado de confirmação/convite da identidade Auth. O email identifica a linha de autorização, não ownership.

## Database Changes

Adicionar RPC de leitura administrativa, com `SECURITY DEFINER`, `search_path` vazio, verificação de `auth.uid()` e papel System Admin ativo revalidado no banco. Retornar somente email, flags de autorização/conta e data de autorização. Sem grants de SELECT direto para tabelas privadas.

## Security Impact

- Somente System Admin com conta ativa e allowlist atual pode obter a lista.
- A Edge Function revalida o JWT e papel administrativo antes de usar credencial privilegiada para ler metadados mínimos de Auth.
- A resposta contém somente identidades correspondentes a emails presentes na allowlist; nenhum diretório geral de Auth é retornado.
- A resposta não inclui tokens, credenciais, metadata, motivos ou eventos de auditoria e usa `Cache-Control: no-store`.
- Usuários comuns, sem sessão, desabilitados ou com allowlist revogada são recusados.

## Frontend Changes

Na página administrativa atual, mostrar email, acesso (ativo, conta desativada, aguardando primeiro acesso ou revogado), status de conta/convite e data da autorização. Atualizar a lista após convite e permitir recarregamento manual. A navegação usa o rótulo “Usuários e acesso”. Por solicitação explícita do usuário em 2026-11-02, cada autorização ativa pode ser revogada na tabela; exigir confirmação e motivo, preservar conta/dados/auditoria, esconder a ação da própria conta logada e atualizar a linha para “Revogado”. A UI não oferece reativação. `pnpm dev:local` serve Vite e Edge Functions locais em conjunto.

## Backend Changes

RPC `admin_list_authorized_emails` e Edge Function `admin-list-access`. O endpoint é POST autenticado, valida System Admin persistido e aplica paginação à Auth Admin API.

## Acceptance Criteria

- System Admin ativo vê todas as linhas de autorização, incluindo revogadas, e estado de conta/convite.
- Convite novo aparece na lista após sucesso do envio.
- System Admin pode revogar uma autorização ativa com confirmação e motivo; a mutação é auditada atomicamente e a conta/dados não são excluídos.
- O próprio usuário logado não recebe a ação de revogação na interface.
- A lista distingue autorização ativa/revogada e conta confirmada/convite enviado/conta não confirmada/sem conta.
- Usuário comum, sem vínculo administrativo, sem sessão, desabilitado ou revogado não obtém a lista chamando RPC/Edge diretamente.
- O endpoint falha fechado diante de falha de RPC, Auth Admin API ou paginação excessiva.
- O browser nunca recebe credencial privilegiada e a resposta não contém eventos de auditoria nem identidades fora da allowlist.
- Nenhuma exclusão permanente ou ação de reativação é adicionada.

## Implementation Progress

Migration `20261102011348_rq023_platform_access_directory.sql` foi gerada por sync declarativo e aplicada somente ao Supabase LOCAL sem reset. Tipos de banco foram regenerados. A UI permite revogar autorização ativa com confirmação/motivo via RPC existente; a linha permanece como Revogado. Em 2026-11-02, após extrair o handler e iniciar o runtime Edge local, `pnpm test:rq023` passou: Chromium envia convite a um email sintético, aguarda confirmação, verifica que a linha entrou no diretório com o estado “Convite enviado” e segue validando revogação; não-Admin é recusado; alvo perde acesso na sessão existente e novo login termina em `/auth/login-failed`; Admin desativado/revogado perde acesso; identidade Auth sem linha de allowlist é omitida; ator/motivo são auditados; a própria linha do Admin não oferece ação para revogar a própria conta. A identidade criada pelo Edge Function, as demais contas, linhas de allowlist e eventos sintéticos são removidos pelo `finally`; mensagens anteriores do Mailpit não são apagadas. `pnpm test:rq023:edge` passou com 5 casos: JWT ausente/inválido, não-Admin, falhas de RPC/Auth Admin API sem dados ou cache, filtro da allowlist e paginação Auth além do limite falhando fechada. Typecheck, documentação e ESLint dos arquivos RQ-023 passaram. O endpoint Deno foi carregado pelo runtime Edge e a integração concluiu com exit code 0. RQ-023 está DONE; integração local em main não implica deploy.

## Tests Required

Cobertura executada: integração LOCAL com System Admin, convite recém-enviado aparecendo no diretório, usuário comum, sessão/revogação, listagem, revogação auditada, bloqueio de sessão existente e de novo login, identidade fora da allowlist, proteção contra auto-revogação e limpeza de fixture; testes unitários do handler cobrem falhas injetadas e paginação excessiva. `pnpm test:rq023`, `pnpm test:rq023:edge`, `pnpm typecheck`, `pnpm check:docs` e ESLint scoped passaram em 2026-11-02.

## Dependencies

SPEC-004 e ACCESS-001–003 existentes. DECISION-013 não é reaberta: o log de auditoria continua exclusivo do operador.

## Migration Notes

Mudança aditiva. Gerar migration pela sincronização declarativa; aplicar somente ao Supabase LOCAL sem reset. Regenerar tipos pelo comando do repositório. Nenhuma operação remota.

## Definition of Done

Implementação vertical concluída; schema declarativo/migration/tipos consistentes; verificação positiva e negativa local, typecheck e revisão de segurança registrados; documentação atualizada; commit integrado em `main`; nenhuma operação hospedada ou deploy.
