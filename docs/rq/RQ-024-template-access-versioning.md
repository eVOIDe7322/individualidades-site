# RQ-024 — Acesso autoral e versionamento de Templates

Scope: CROSS-CUTTING. Esta entrega implementa grants e ciclo de versões no Core. O conteúdo é copiado sem edição; o editor tipado específico de cada sistema fica para um RQ próprio.

## Status

DONE — revisão encerrada pelo usuário em 2026-11-02. O aceite visual fica limitado ao desktop 1440×960, conforme a aprovação já registrada; outros viewports e teclado/foco não foram validados e não fazem parte deste aceite. A bateria Chromium completa passou em 18/18 jornadas; as cinco falhas E2E anteriormente registradas foram corrigidas atualizando fixture, fluxo e seletores para a UI atual. Implementação integrada localmente em `main` nos commits `7a4d654` e `3b1b950`; sem deploy ou validação hospedada. Evidência: [rq024-template-management-validation.json](../sources/rq024-template-management-validation.json).

## Context

Templates e TemplateVersions já são a origem autorizada para criar Sheets (RQ-005). Falta a capacidade geral de o autor administrar quem pode usar cada Template e criar versões independentes sem mudar versões publicadas ou fichas existentes.

Fontes normativas: [SPEC-008](../spec/SPEC-008.md), [regras Core de Templates](../BUSINESS_RULES.md#core--templates-core-template-aliases-template), [DECISION-062/068–073](../OPEN_DECISIONS.md), [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md) e [auditoria de acesso](../core/ACCESS_READINESS.md). Penpot Core: boards 55–58, aprovados somente visualmente em 1440×960 (PENPOT-268–271). O aceite não cobre outros viewports, teclado ou implementação.

## Objective

Implementar grants individuais por Template e o ciclo autoral de rascunho/publicação/retirada, preservando autorização central, autoria e proveniência imutável das Sheets.

## Business Rules

- CORE-TEMPLATE-004: somente autor designado administra grants e versões; publicados são imutáveis.
- CORE-TEMPLATE-006: consumir Template exige conta ativa autorizada à plataforma e grant explícito por Template.
- CORE-TEMPLATE-007: recuperação de autoria somente por operação explícita e auditada de System Admin autorizado; sem transferência automática.
- TEMPLATE-001/003 e DECISION-036: Sheets originam-se de versão elegível, e versões referenciadas permanecem imutáveis/resolvíveis.
- DECISION-068: autor escolhe publicação-base para cópia independente em rascunho.
- DECISION-069: sistema atribui inteiro sequencial por Template no ato da publicação; rótulos não são reutilizados.
- DECISION-070: grant somente para conta existente, ativa e autorizada; busca por email exato, sem diretório, com resposta não enumerável.
- DECISION-071: todas as publicadas/não retiradas são elegíveis; “Atual” é escolha explícita do autor; retirada terminal sem republicação.
- DECISION-072: múltiplos drafts simultâneos por Template, cada um com ID próprio; publicar é serializado.

## Related Specs

- SPEC-008: origem, autorização, gestão autoral, versão e retirada.
- SPEC-014/015/016: consistência, proveniência, estratégia de persistência, atomicidade e idempotência.
- SPEC-004/006: estado de conta e autorização ativa.
- SPEC-017/018: handoff visual, acessibilidade e testes aplicáveis.

## Related ADRs

- ADR-018 — Core Platform + módulos de RPG; o Core não conhece payload ou regras de Individualidades.

## Penpot Reference

Arquivo `db879e1e-2a0e-810a-8008-d4337802dd47`, página `CORE PLATFORM / APP SHELL` (`ef0556d9-3493-80a9-8008-d4337802dd47`). Boards 55 (`a9771f47-0614-800d-8008-e264484b3fed`), 56 (`a9771f47-0614-800d-8008-e26448b25133`), 57 (`a9771f47-0614-800d-8008-e26489d23d02`), 58 (`a9771f47-0614-800d-8008-e2648a021965`). Visual aprovado somente 1440×960; threads formais PENPOT-268–271. Boards 31/54 não foram modificados.

## Scope

Classification: CROSS-CUTTING. Core fornece grants, autoria, autorização, estado e proveniência. Cada módulo fornece o editor tipado para conteúdo interno da versão; a composição usa o módulo compilado indicado pelo `system_id`.

## Out of Scope

- Builder universal, DSL, runtime de plugins, marketplace ou edição visual de esquemas.
- Edição do conteúdo interno do Template, formulários específicos de RPG e alteração do payload copiado; serão especificados em RQ próprio por sistema.
- Migração automática de Sheets existentes entre versões.
- Convites, allowlist, provisionamento ou ativação de conta pelo grant de Template.
- Aprovação editorial separada por Admin.
- Mudanças em compartilhamento/membership de Sheet, bibliotecas privadas e conteúdo personalizado.
- Publicação hospedada ou operações em produção.

## Domain Changes

- Modelar grants por `template_id` e usuário elegível, com unicidade/revogação segura.
- Modelar autor designado e autoria imutável por versão; recuperação altera designação somente por operação administrativa auditada.
- Distinguir draft, published e retired sem sobrescrever versão publicada. Rótulo público sequencial é atribuído uma única vez na publicação.
- Cópia de base cria rascunho independente com conteúdo idêntico à versão-base, preservando sua origem; nenhuma edição do payload faz parte deste RQ.
- Fechar DECISION-071 antes de permitir criar Sheet a partir de múltiplas versões.

## Database Changes

Implementado declarativamente em `supabase/schemas/{sheets_core,access,template_management}.sql`, com migrations aditivas e tipos gerados. O modelo distingue grants por usuário, autor designado, versões com origem e payload copiado, rótulo sequencial atribuído sob lock, pointer explícito de versão atual e retirada terminal. Constraints/RLS preservam sistema, origem e referências de Sheets; não existe editor nem payload genérico editável neste RQ.

## Security Impact

- Autoriza toda leitura/mutação no servidor contra sessão, estado/allowlist atual, Template, usuário-alvo, autoria e estado da versão.
- Busca exata não enumera conta inexistente/inativa/não autorizada; retorno neutro e limitação de consultas. Revalidar o estado na mutação. A auditoria cobre somente mutações concluídas.
- System Admin não recebe uso/autoria implícitos. Recuperação de autoria é uma ação privilegiada separada, auditada e sem acesso ao conteúdo privado.
- Grant/revogação e criação, publicação/retirada e criação de Sheet devem serializar com falha fechada e sem estado parcial.
- Registrar concessão/revogação de Template e recuperação de autoria sob o mesmo envelope aprovado de CORE-AUDIT-001/DECISION-013: somente mutações concluídas; ator confiável, alvo opaco, operação, instante UTC, motivo obrigatório e resultado; sem email, credenciais ou payload de conteúdo; atomicidade no mesmo banco; retenção de 90 dias; leitura somente por operador externo autorizado, sem DML pelo browser.

## Frontend Changes

- Rotas Core separadas: Templates disponíveis e Templates que gerencio.
- Gerenciar grants, conceder por email completo, mensagens neutras, versões e estado; confirmação para remover grant/retirar versão.
- Preparar versão a partir de publicação selecionada e exibir o rascunho copiado sem controles para editar o payload.
- Para System Admin, listar somente Templates cujo autor perdeu elegibilidade e permitir recuperação explícita para outra conta elegível, com motivo e auditoria.
- O estado atual “Atual”, a seleção de versão retirada e a republicação ficam bloqueados por DECISION-071.
- Keyboard, foco, diálogos, tablet/laptop e estado indisponível precisam de handoff adicional antes da implementação visual completa; aprovação cobre somente desktop 1440×960.

## Backend Changes

Operações confiáveis para listar grants/versões, adicionar/remover grant, copiar base, publicar, marcar versão atual, retirar e recuperar autoria. Não haverá operação para salvar/editar payload neste RQ. Contratos Zod/Core compartilhados não incluem conteúdo específico de Individualidades. Transações, controle de concorrência, idempotency keys e autorização são definidos neste RQ.

## Acceptance Criteria

1. Autor vê e administra somente Templates em que é autor designado; usuário com grant não vê gestão; Admin sem autoria não ganha uso nem gestão.
2. Grant só aceita conta elegível; ausência, inatividade e não autorização produzem resultado público indistinguível; não há enumeração por busca/autocomplete.
3. Revogar grant impede uso futuro do Template, mas preserva Sheets, memberships, revisions e proveniência existentes.
4. Nova versão copia uma publicação escolhida para draft independente, preserva payload e proveniência da origem; este RQ não permite editar o payload. A criação/publicação não altera origem ou Sheets.
5. Publicar atribui uma única vez o próximo inteiro sequencial por Template; tentativas concorrentes não duplicam rótulo nem publicam estado parcial.
6. Versão publicada é imutável. Retirar preserva referências existentes. Elegibilidade, “Atual” e republicação obedecem à DECISION-071 fechada no RQ.
7. Recuperação de autor inelegível exige ação explícita autorizada, auditada; nenhuma mudança automática de autoria ocorre.
8. Corridas entre grant/revogação/criação e publicação/retirada/criação têm ordem observável, falham fechadas e não produzem referências inconsistentes.
9. A interface segue boards 55–58 no viewport aprovado e implementa estados acessíveis adicionais documentados no RQ.

## Tests Required

Matriz executada em fixture LOCAL descartável: 206 asserções pgTAP; grant/revogação exatos, neutralidade e limite de busca, cópia idempotente com payload inalterado, publicação serializada, autoria histórica, `isCurrent` booleano inclusive quando nenhuma versão foi escolhida, versão atual explícita, imutabilidade/retirada, recuperação idempotente auditada, negativas de acesso e jornada Chromium do fluxo de grants/versões. Registro em [evidência](../sources/rq024-template-management-validation.json). Fixture removida; a stack local de uso foi preservada. O browser foi validado em 1440×960, o único viewport aprovado no Penpot.

### Validation in the clean review worktree — 2026-11-02

In `rq/024-template-access-versioning-clean`, replaying the fixture reconfirmed 206 pgTAP assertions and the focused RQ-024 Chromium journey for grants and version lifecycle. `pnpm typecheck`, `pnpm build`, `pnpm lint`, `pnpm check:boundaries`, `pnpm check:docs`, `git diff --check`, and the local Supabase Security Advisor passed; the Advisor reported no warnings. Database types were regenerated from the local schema/migrations. The fixture was removed and the `individualidades-site` local stack remained active.

The original full-suite run exposed five stale journeys outside RQ-024: `admin-invitations`, `sheet-catalogs`, `sheet-editing`, `sheet-sharing`, and `training-formulas`. Follow-up changes update the synthetic System Admin fixture and version-publication assertions for the current RQ-025 API, then align those journeys with current labels, selector/dialog flows, and duplicated shell/sheet headings. No product behavior changed. The complete 18-journey Chromium suite now passes alongside 250 pgTAP assertions and the RQ-024 concurrency/access checks. The fixture was removed and the user's local Supabase stack preserved. At that time, review remained for the approved visual handoff limit; the user closed it on 2026-11-02 with acceptance restricted to desktop 1440×960. No hosted validation was performed.

## Dependencies

- SPEC-008, DECISION-062/068–073, ADR-018 e CORE-AUDIT-001.
- Execução em branch/worktree próprios, sem incorporar alterações locais não commitadas de `rq/015-technique-editor`.

## Migration Notes

Migration aditiva gerada do schema declarativo; ensaiar reset/upgrade em Supabase LOCAL isolado, verificar RLS/grants, gerar tipos e confirmar que a criação RQ-005 continua preservando proveniência. Não usar PRODUCTION nem resetar a stack de uso.

## Definition of Done

Critérios fechados, domain/contracts/database/frontend integrados verticalmente; concorrência e negativas provadas em LOCAL; docs e evidência atualizadas; typecheck, lint e jornada funcional passam; nenhum segredo/dado real exposto. O usuário encerrou a revisão para o escopo aprovado: desktop 1440×960. Não há baseline visual determinística nem prova de responsividade/teclado/foco fora desse viewport; esses limites não foram incluídos no aceite. A edição tipada de payload é RQ futuro por sistema conforme DECISION-073.
