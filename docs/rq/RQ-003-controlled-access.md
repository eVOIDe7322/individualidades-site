# RQ-003 — Acesso controlado e autenticação

Scope: CORE. Classificação documental de 2026-10-26 conforme ADR-018; histórico/evidências anteriores permanecem limitados ao recorte executado.

## Status

**IN PROGRESS — 2026-10-27; gates locais fechados.** Semântica de auditoria, matriz administrativa, contrato público de erro/recuperação e visual Auth 10–19 (somente desktop 1440×960) estão aprovados. Schema/migrations, reset local, tipos gerados, pgTAP (47/47), integração Auth/Edge (9/9), Data API com JWT Google após revogação (6 checks) e alerta sintético Discord (HTTP 204) estão registrados em [ACCESS_READINESS](../core/ACCESS_READINESS.md). Restam apenas requisitos operacionais de hospedagem — identidade individual do operador e webhook em projeto real — que dependem de project-ref e autorização específicos. Não aplicar ao remoto.

## Context

O produto exige acesso somente para pessoas previamente autorizadas, identidade persistente por `user_id`, login desejado por Google OAuth ou email/senha e consulta de autorização/estado atuais em operações protegidas. O primeiro administrador e sua recuperação seguem procedimento de operador fora do browser, sem promoção por ordem de cadastro. DECISION-018/019 fecharam comportamento; a prova técnica disponível permanece parcial.

Evidências locais descartáveis demonstraram hook de criação, barreira candidata antes de associar identidade, concorrência com mutex, refresh fail-closed, Data API CRUD/RLS, RPC invoker e Edge encaminhando JWT. O teste HTTP encontrou que tabelas públicas podem herdar grants de `anon`; o desenho final deve revogar grants por objeto e validar sequências/default privileges. A fixture não é schema de produto. Ver [SPEC-004](../spec/SPEC-004.md) e [evidência HTTP](../sources/access-http-boundaries-probe-2026-10-26.json).

## Objective

Permitir que pessoas autorizadas autentiquem-se e usem o app conforme o estado atual da conta; impedir cadastro, vínculo, sessão ou operação protegida por identidade não autorizada, conta DISABLED ou falha de verificação.

## Business Rules

- [AUTH-001–005](../BUSINESS_RULES.md): sem cadastro público; métodos desejados Google OAuth e email/senha; identidade por `user_id`; convite administrativo para email/senha; política híbrida para OAuth; email completo comparado após trim e case-insensitive, sem remover ponto ou `+tag`; email verificado necessário ao vínculo.
- [ACCESS-001–006](../BUSINESS_RULES.md): allowlist e estado verificados em fronteira confiável; capacidades de app, IA e admin separadas; primeiro admin por procedimento externo controlado.
- [ACCOUNT-001–002](../BUSINESS_RULES.md): ACTIVE/DISABLED/DELETED; disable preserva dados; exclusão pelo usuário prefere desativação.
- [SEC-001–009](../BUSINESS_RULES.md): segurança server-side, RLS, secrets fora do browser e operações privilegiadas validadas.

## Related Specs

- [SPEC-004](../spec/SPEC-004.md): identidade, allowlist, estados e sessões. Ainda DRAFT, com gates indicados abaixo.
- [SPEC-006](../spec/SPEC-006.md): permissões do recorte de acesso; revisar a matriz para cada operação administrativa/protegida antes de READY.
- [SPEC-014](../spec/SPEC-014.md): ameaças e controles de segurança.
- [SPEC-015](../spec/SPEC-015.md): dados e schema final da allowlist/estado/auditoria.
- [SPEC-016](../spec/SPEC-016.md): RPC/Edge e contratos, quando incluídos.
- [SPEC-018](../spec/SPEC-018.md): testes e evidências.
- [RQ-002](RQ-002-technical-bootstrap.md): bootstrap técnico concluído; Auth de produção segue fora deste RQ.

## Related ADRs

ADR-004 e ADR-013 conforme aplicabilidade documentada em SPEC-004/014. Nenhuma decisão arquitetural nova está aprovada por este rascunho.

## Penpot Reference

Na captura inicial não havia design de login: a fonte existente era a ficha de Individualidades. O usuário autorizou depois a criação do Core. A página separada CORE PLATFORM / APP SHELL (ef0556d9-3493-80a9-8008-d9db5e373f65) contém login, acesso não autorizado e recuperação. Frames Auth 10–19 estão aprovados visualmente somente para desktop 1440×960; limites e registro do aceite de 10–13 em [comentários próprios](../core/PENPOT_NOTES.md). [Relatório](../CORE_UX_DESIGN_ARCHITECTURE.md), [inventário de frames](../sources/core-platform-design-architecture-2026-10-26.json).

Os 180 comentários de Individualidades permanecem históricos e não substituem essas fontes Core. Os estados Auth 10–19 têm aprovação visual restrita ao viewport desktop 1440×960. Acessibilidade, teclado, outros viewports e integração não estão incluídos nessa aprovação. O contrato comportamental PENPOT-193/194 foi aprovado em 2026-10-27; não há aceite de cópia além das regras de privacidade já fechadas.

## Scope

- Login Google OAuth e email/senha somente para identidade autorizada e fluxo definido em SPEC-004.
- Provisionamento, vínculo e reconciliação sem confiar em email não verificado ou metadata editável.
- Estado de conta ACTIVE/DISABLED e allowlist aplicados a login, refresh e operações protegidas com token antigo.
- Persistência dos dados de autorização e privilégios mínimos do Auth, Data API, RPC e Edge incluídos no recorte aprovado.
- Procedimento externo para primeiro System Admin e recuperação administrativa, validado por `user_id`, projeto/ambiente e autorização do operador.
- Feedback de acesso e recuperação apenas após fluxo/estados visuais aprovados e contrato de erro especificado.

## Out of Scope

- Ficha, ownership/membership de ficha, compartilhamento e conteúdo.
- DELETED, retenção/cascata e migração de ownership; DECISION-020.
- Fila e cache offline; DECISION-030.
- Papéis de IA/quota ou chamadas pagas.
- Signup público, elevação por primeiro cadastro, email hardcoded como admin ou segredo no browser.
- Aplicar migration ao remoto/produção ou usar conta real em suíte automatizada.

## Domain Changes

Representar a identidade persistente por `user_id`, autorização prévia por email segundo AUTH-004/005, estado e capacidades independentes. CORE-AUDIT-001 fecha eventos, envelope minimizado, ator, motivo, resultado, retenção de 90 dias e leitura exclusiva por operador externo autenticado neste recorte. Formato físico, credencial concreta e scheduler dependem da execução de SPEC-015; não copiar tabelas da fixture.

## Database Changes

N/A para este rascunho. Quando READY, definir schema privado/declarativo, migration gerada, triggers/hooks necessários, grants explícitos e policies. Reproduzir em reset local, auditar privilégios herdados (inclusive `anon` e sequências), testar SELECT/INSERT/UPDATE/DELETE e regenerar tipos. A fixture descartável não deve ser promovida por cópia.

## Security Impact

- Não confiar em frontend, `user_metadata`, email sem verificação ou claims velhas para autorização atual.
- Before User Created é apenas barreira de criação; vínculo exige controle antes de persistir identidade.
- Custom Access Token Hook pode negar emissão/refresh, mas operações com JWT ainda válido consultam allowlist/estado atuais.
- RLS, grants, RPC e Edge devem ser avaliados por operação; função invoker é preferida, e caminho privilegiado precisa de regra própria.
- Revogar explicitamente grants públicos herdados e provar ausência de acesso anônimo; failure/timeout é deny-by-default.
- Service-role/secret nunca chega ao cliente. Operador bootstrap valida projeto/alvo antes de mutação.

## Error and Recovery Contract (approved 2026-10-27; CORE-AUTH-006)

- Requests to start password recovery return the same public acknowledgment whether the address exists or not; this follows the existing LOCAL endpoint probe and prevents account enumeration. Do not expose delivery status or distinguish unknown, disabled, or non-allowlisted accounts in that acknowledgment.
- Login/OAuth failure, authorization rejection, and provider/hook timeout must not create a usable session. Public feedback does not reveal whether an address is registered, allowlisted, or disabled. Exact wording and timeout duration remain unchosen; use the approved frames within their viewport and the documented provider configuration.
- Keep diagnostic detail server-side, redact credentials/tokens, and correlate failures without returning internal hook/provider errors to the client. A timeout is fail-closed; do not retry a mutating identity association automatically unless the operation is proven idempotent.
- The user approved this behavior in 2026-10-27. It does not approve literal interface copy, a numeric timeout, a password policy, or revocation of all sessions.

## Administrative Procedure Validation

DECISION-019 fixes the procedure shape: trusted operator, existing confirmed target `user_id`, environment/project guard, contextual confirmation, one-shot grant, actor/time/reason audit, and operator-led revocation/recovery. The 2026-10-26 LOCAL probe captured the invoking Windows principal, rejected a wrong project ID before mutation, granted one confirmed synthetic target, rejected repetition, revoked and recovered through the guarded operator path, and recorded three audit events; details are in [the evidence record](../sources/admin-bootstrap-local-probe-2026-10-26.json). The **local mechanics gate is closed**. The fixture has no product schema and does not validate a hosted operator credential/runbook; no production project was used. Schema adoption remains gated by SPEC-015 and the RQ-specific decision for DECISION-013.

## Schema and Grants Gate

Nenhuma migration de produto está aprovada. O desenho semântico e a matriz administrativa RQ-003 foram aprovados em 2026-10-27 e registrados em [ACCESS_READINESS](../core/ACCESS_READINESS.md). Nenhum schema físico foi escolhido. Migration/reset/tipos, limpeza e grants/default privileges, sequences, funções, views, RLS e objetos futuros pertencem à execução do RQ. O probe descartável encontrou INSERT herdado de anon até revogação explícita; validar o estado final localmente. A fixture não é o schema do produto.

## Frontend Changes

Indeterminado até identificar/aprovar design Penpot e contrato de erros/recuperação. Nenhuma tela é autorizada por este rascunho.

## Backend Changes

Auth hooks/trigger, tabelas privadas, policies e eventual RPC/Edge somente conforme arquitetura fechada em SPEC-004/014/015/016. Provar resolução de runtime/imports se Edge consumir contratos compartilhados. Procedimento bootstrap executa apenas em contexto confiável.

## Acceptance Criteria

1. Identidade fora da allowlist não cria usuário/identidade, não se associa a conta existente, não recebe sessão e não acessa dados.
2. OAuth só cria/associa identidade com email verificado; controle positivo, callback negativo e dois ordenamentos da concorrência com adaptador Google real passaram em fixture descartável. Revalidar com o schema/migration final e testar operações protegidas com JWT Google após revogação.
3. Email/senha não oferece cadastro público; convite segue fluxo administrativo e não duplica conta existente.
4. Login e refresh exigem allowlist e estado ACTIVE atuais; timeout/erro falha fechado e resposta externa não revela existência de conta.
5. JWT ainda válido não autoriza SELECT/INSERT/UPDATE/DELETE após revogação ou DISABLED; casos de linha antiga/nova não permitem trocar autorização/owner.
6. RPC e Edge incluídos no RQ negam anon e verificam autorização atual; caminho privilegiado não bypassa controles sem validação explícita.
7. Grants do schema final permitem somente papéis/ações necessárias; `anon` não obtém leitura/escrita por default privilege.
8. Primeiro admin e recuperação usam operador externo, `user_id` existente confirmado, validação do projeto/alvo, uma única concessão e auditoria definida.
9. Usuário ACTIVE autorizado percorre login, saída, sessão/refresh e recuperação conforme fluxo visual aprovado; erros e estados visuais correspondem a Penpot/comportamento aprovado.

## Tests Required

| Critério | Evidência futura |
| --- | --- |
| 1–3 | Integração LOCAL Auth/Google, identidade pré-existente, convite, email verificado/não verificado, allowlist negativa; sem sessão/identidade nos casos negados. |
| 4 | Login/refresh, revogação e DISABLED antes/depois de emissão; indisponibilidade, timeout, concorrência e ausência de sessão nova. |
| 5 | pgTAP/RLS e Data API HTTP nos quatro comandos, JWT não expirado, troca de linha antiga/nova e isolamento entre usuários. |
| 6 | RPC e Edge HTTP, anon/usuário válido/revogado; auditar security invoker/definer, `EXECUTE`, `search_path` e uso de chave privilegiada. |
| 7 | Inspeção de grants/default privileges, replay de migration/reset local, role matrix e ausência de tabela/sequence exposta indevidamente. |
| 8 | Prova do procedimento com projeto/local sintético, operador inválido, alvo inválido, segunda execução, auditoria e recuperação. |
| 9 | Testes de acessibilidade/RTL/E2E e revisão visual contra frame/viewport aprovados; N/A até design aprovado. |

## Dependencies

- Controle positivo integrado Google concluído em fixture LOCAL descartável: identidade Google verificada vinculada ao mesmo usuário sintético confirmado pré-provisionado; sessão encerrada e fixture integralmente removida. [Evidência](../sources/google-auth-prelink-integrated-probe-2026-10-26.json). Permanecem o OAuth negativo real, a concorrência de revogação pelo adaptador Google e a adoção em schema/migration finais; não repetir com conta real em suíte automatizada.
- Revalidar o contrato público de erro/recuperação aprovado contra a versão/configuração Auth efetivamente usada na implementação.
- UX Auth 10–19 aprovado apenas para desktop 1440×960; acessibilidade, teclado e outros viewports precisam de critério separado antes da implementação dessas capacidades.
- Mapear a rotina local já ensaiada para o schema/migration aprovados quando SPEC-015 e a auditoria do RQ estiverem fechadas; manter operação hospedada fora da suíte de teste.
- Aplicar CORE-AUDIT-001 ao schema implementado; evento e mutação atômicos quando persistidos na mesma base, sem atomicidade distribuída presumida. Credencial de operador, limpeza física e grants devem respeitar o desenho aprovado e ser provados na execução local.
- DECISION-020/030 permanecem fora se exclusões forem mantidas.

## Migration Notes

Sem migration de produto neste rascunho. Ao implementar, migration vem do estado declarativo; revisar SQL, grants, triggers, rollback e reset somente LOCAL. Dados/autorização existentes requerem reconciliação sem associação por email não verificado. Produção não é alvo de teste/reset.

## Definition of Done

Ready: aceite semântico, visual desktop e contrato de erro/recuperação registrados. Definition of Done da execução: critérios, testes negativos, migration/reset/tipos, revisão de segurança, implementação no viewport visualmente aprovado e evidências documentadas. Nenhum destes aceites autoriza deploy ou teste em produção.

## Revisão de prontidão — 2026-10-26

[ACCESS_READINESS](../core/ACCESS_READINESS.md) consolida gates, dicionário semântico, contrato UX, resultados Google e ensaios restantes. Na revisão de prontidão de 2026-10-26, os frames base Auth 10–13 e outros viewports ainda aguardavam aprovação; em 2026-10-27, 10–19 foram aprovados visualmente somente para desktop 1440×960. PENPOT-193/194 continuam definindo limites comportamentais de erro/recuperação. Auditoria semântica do RQ-003 foi aprovada em 2026-10-27; isso não fecha auditoria de ficha/infraestrutura nem define schema físico. A evidência Google negativa e concorrente não cobre schema final ou operações protegidas com JWT Google após revogação.

Em 2026-10-27, o usuário aprovou semântica de auditoria/matriz administrativa, visual Auth 10–19 em desktop 1440×960 e contrato público de erro/recuperação. O estado de execução substitui o status anterior READY e está registrado em [ACCESS_READINESS](../core/ACCESS_READINESS.md). Integração local também comprova que JWT antigo de conta DISABLED não passa na checagem atual e que refresh não emite sessão; não ampliar o aceite visual para outros viewports.
