# Requisitos de implementação

[RQ-029 — Fórmulas em Bônus escolhíveis](RQ-029-choice-bonus-formulas.md) permite expressões nos seis campos de bônus da Ficha Geral.

[RQ-028 — Atualização do livro para V1.0](RQ-028-book-v10-refresh.md) atualiza os valores e textos oficiais e a origem de novas definições.

[RQ-027 ? Atualiza??o do livro Individualidades para V0.9](RQ-027-book-v09-refresh.md): SYSTEM/INDIVIDUALIDADES; cat?logos, habilidades b?sicas/enfoques e Modifica??es atualizados. Migrations aplicadas ao Supabase LOCAL sem reset; produ??o intocada.

[RQ-026 — Identidade do documento do site](RQ-026-site-document-identity.md): CORE; favicon vetorial, identidade neutra e títulos de navegador por rota.

[RQ-025 ? Autoria de conteúdo de Template para Individualidades](RQ-025-individualidades-template-authoring.md): SYSTEM/INDIVIDUALIDADES com composição Core; concluído localmente e aceito pelo usuário em 2026-11-02. Integrado em `main` no commit `baed5e3`; migrations aplicadas sem reset no Supabase LOCAL. 44 assertions específicas, três corridas, 250 assertions DB e jornada Chromium passaram. Produção não alterada.

[RQ-024 — Acesso autoral e versionamento de Templates](RQ-024-template-access-versioning.md): CROSS-CUTTING; DONE, integrado localmente em `main` nos commits `7a4d654` e `3b1b950`. 206 pgTAP, E2E focado, typecheck, lint, build, fronteiras, docs, Security Advisor e bateria Chromium 18/18 passaram. Revisão do usuário encerrada em 2026-11-02; aceite visual limitado a desktop 1440×960. Conteúdo copiado sem edição; sem validação hospedada.

[RQ-022 — Gestão de membros da ficha](RQ-022-sheet-members.md): CORE; Owner gere memberships Editor/Leitor de contas ativas existentes. Links e Owners permanecem fora do recorte.

[RQ-018 — PI máximo base e bônus automáticos](RQ-018-individuality-pi-maximum-source.md): SYSTEM/INDIVIDUALIDADES; PI Máximo em Técnicas soma a Base e Expansão de Reserva oficial vinculada.
[RQ-019 — Efeitos automáticos e revisão dos Treinamentos](RQ-019-training-effects-and-editorial-refresh.md): SYSTEM/INDIVIDUALIDADES; descrições revisadas, atributo e recursos derivados de Treinamentos oficiais.

[RQ-017 — Base funcional compartilhada para modais](RQ-017-shared-modal-foundation.md): CROSS-CUTTING; dimensões e comportamento comum, com aparência e regras específicas por sistema.

[RQ-016 — Fórmulas personalizadas nos cálculos da ficha](RQ-016-sheet-formula-overrides.md): SYSTEM/INDIVIDUALIDADES; override por ficha de valores numéricos derivados, no formato textual restrito, com submodal em Ajustes com a mesa.

[RQ-014 — Técnicas e Modificações MD-01](RQ-014-technique-modifications.md): SYSTEM/INDIVIDUALIDADES; criação compacta, seleção contextual, Espaços e biblioteca privada existente.

[RQ-013 — Textos no padrão administrativo](RQ-013-structured-ability-text.md): SYSTEM/INDIVIDUALIDADES; efeito e parâmetros distribuídos nos campos existentes, sem alterar regras.

[RQ-012 — Cálculos nos treinamentos](RQ-012-training-calculation-formatting.md): SYSTEM/INDIVIDUALIDADES; catálogo, descrições na ficha e tooltips com valores atuais.

[RQ-011 — Formatação dos cálculos nas habilidades](RQ-011-ability-calculation-formatting.md): SYSTEM/INDIVIDUALIDADES; revisão editorial do catálogo e enfoques, com overlay de dados versionado.

[RQ-010 — Cálculos nas descrições](RQ-010-description-calculations.md): SYSTEM/INDIVIDUALIDADES; expressões entre chaves e valores atuais da ficha, sem execução de efeitos.

[RQ-009 — Cards dos estágios do enfoque](RQ-009-focus-ability-cards.md): SYSTEM/INDIVIDUALIDADES; três estágios automáticos na página de habilidades, conforme enfoque e nível.

Regra a partir de ADR-018: todo RQ declara Scope CORE, SYSTEM/INDIVIDUALIDADES ou CROSS-CUTTING; novos RPGs usam SYSTEM/<id>. [RQ-004 — bootstrap multi-RPG](RQ-004-multi-rpg-bootstrap.md) executa o recorte técnico do [prompt revisado](../BOOTSTRAP_AI_FIRST_PROMPT.md), conciliando RQ-002 e documentação na mesma branch. Tags de escopo acrescentadas aos RQs históricos são classificação documental; não mudam seu aceite passado.

RQ-001 [Fundação documental](RQ-001-specification-foundation.md) e RQ-002 [Bootstrap técnico](RQ-002-technical-bootstrap.md) estão DONE. RQ-002 foi integrado em `main` no commit `9b83dcc`; `pnpm run ci` passou em Windows em 2026-10-25. A stack local foi retomada em 2026-10-26, preservando volumes; configuração versionada não comprova o estado efetivo de Auth dos containers antigos. EPIC-ACCESS tem agora o [RQ-003 READY FOR IMPLEMENTATION](RQ-003-controlled-access.md), com limite de visual desktop e critérios ainda sujeitos à validação na execução. Escopo no [roadmap](../ROADMAP.md#gate-detalhado-do-próximo-rq-candidato). [Template](RQ-000-TEMPLATE.md) para novos RQs.

RQ-004 está REVIEW: exports Core/módulo, composição mínima, checker AST e prova Edge isolada implementados. Revalidação em 2026-10-27: `pnpm run ci` (inclui `pnpm check` e smoke E2E) e `pnpm test:edge` passaram; a prova Edge aceitou metadados válidos, rejeitou sistema/campo específicos no contrato Core e executou sem rede nem portas publicadas. Nenhuma dependência, lockfile, schema ou migration foi alterada nesta revalidação. Alterações preparadas sem commit ou merge em main. RQ-003 está READY FOR IMPLEMENTATION após os aceites de 2026-10-27. RQ-000 é modelo; RQ-xxx nos nomes dos boards Penpot é namespace externo de design. Não assumir que existe implementação correspondente neste repositório.

RQ-003 [Acesso controlado e autenticação](RQ-003-controlled-access.md) está **READY FOR IMPLEMENTATION**. Probes descartáveis ampliaram evidência de refresh, Data API CRUD, RPC, Edge, grants e Google OAuth. Adoção em schema de produto, revalidação de RLS/handlers, credencial operacional e grants físicos são critérios de execução, não aceite prévio. Visual aprovado somente para desktop 1440×960.

RQ-005 [Criar Sheet a partir de Template oficial](RQ-005-create-sheet-from-template.md) está **REVIEW** em 2026-10-28 após DECISION-063 e fechamento do [contrato de criação](../core/SHEET_CREATION_CONTRACT.md). Domínio/contratos e CALC-122 implementados; base Auth incorporada por snapshot rastreado. Banco/RLS/operação de criação e UI de leitura implementados; 93 asserções pgTAP, concorrência HTTP e cinco jornadas Chromium passaram em fixture isolada. Conferir o registro final do RQ para limites e evidências.

Revisão posterior: [prontidão de acesso](../core/ACCESS_READINESS.md). Seis estados adicionais de autenticação foram aprovados no Penpot somente para desktop 1440×960 (PENPOT-195); o usuário fechou retenção de 90 dias e leitura somente por operador autorizado para a auditoria administrativa do recorte (CORE-AUDIT-001). Schema/grants finais, estados base e cobertura visual restante permanecem pendentes; não promover o RQ a READY por essas provas parciais. Google real negativo e os dois ordenamentos da corrida foram testados em fixture descartável em 2026-10-27; [evidência](../sources/google-auth-negative-race-probe-2026-10-27.json).

Criar RQ a partir de SPEC suficientemente fechada → citar regras/ADRs/fontes → critérios e testes → branch rq/NNN-slug → mudança vertical → checks → PR/review → main estável. Scope e pendências devem ser revisáveis sem o chat. IDs permanecem estáveis; não gerar centenas de RQs antes de fechar o domínio.

Estado de integração desta worktree: o código local do RQ-003 foi incorporado do worktree original por snapshot em 2026-10-28; [manifesto](../sources/rq003-dependency-snapshot-2026-10-28.json). As menções anteriores a READY referem-se ao início do RQ-003; o registro atualizado de gates locais é [ACCESS_READINESS](../core/ACCESS_READINESS.md). Isso não altera o estado de main nem autoriza operação hospedada.

RQ-006 [Fidelidade e edição persistida](RQ-006-sheet-editing.md) executa o pedido posterior de aproximar a ficha 1:1 do Penpot e tornar os controles funcionais. O limite somente leitura do RQ-005 foi explicitamente ampliado pelo usuário, preservando o estado inicial e os dados existentes. Scope CROSS-CUTTING.

RQ-007 [Seletores de conteúdo e biblioteca privada](RQ-007-content-catalogs.md) está REVIEW na branch rq/007-content-catalogs. Amplia explicitamente os registros manuais do RQ-006: catálogo atual do livro, seleção separada da criação privada, snapshots e referência oficial atualizável. Sem reset do banco de uso.

RQ-008 [Edição administrativa de habilidades oficiais](RQ-008-official-abilities.md) está REVIEW na branch rq/008-official-abilities. System Admin publica básicas/escolhíveis sem membership de Sheet; snapshots privados e autorização das fichas permanecem independentes.

## Estado consolidado da integração — 2026-10-29

RQ-003 tem gates LOCAL fechados: 47 pgTAP de acesso, integração Auth/Edge e revogação Google/Data API e alerta de retenção, conforme ACCESS_READINESS. Identidade de operador e operação hospedada continuam limitadas ao ambiente configurado; nenhum remoto foi promovido. RQ-005 a RQ-013 têm os recortes locais implementados e evidências próprias. Parágrafos anteriores de prontidão/execução são históricos. Integração em main em [INTEGRATION_MAIN](../INTEGRATION_MAIN.md).

RQ-015 [Editor MD-02](RQ-015-technique-editor.md), Scope SYSTEM/INDIVIDUALIDADES, em rq/015-technique-editor.
[RQ-020 — Compromissos de PI das Técnicas](RQ-020-technique-pi-commitments.md): SYSTEM/INDIVIDUALIDADES; alternância de Reserva, soma automática de Passiva em Reserva e máximos de PI derivados.
[RQ-021 — Duração Permanente em Técnicas](RQ-021-technique-permanent-duration.md): SYSTEM/INDIVIDUALIDADES; opção de duração tipada, sem inferir efeitos ou pagamentos adicionais.

[RQ-022 — Gestão de membros da ficha](RQ-022-sheet-members.md) está REVIEW: CORE; convite de plataforma é separado do compartilhamento da ficha. Convite/aceite e gestão Owner → Editor/Leitor validados em LOCAL; revogação da allowlist, Owner protegido, contas sem vínculo, concorrência e negativas de Editor/Leitor cobertos.

[RQ-023 — Diretório de acesso à plataforma](RQ-023-platform-access-directory.md) está DONE, aprovado pelo usuário em 2026-11-02: CORE; listar autorizações e convites e permitir revogação auditada com confirmação/motivo. `pnpm test:rq023` passou com o runtime Edge ativo, incluindo envio de convite sintético e confirmação de que a nova linha aparece com estado “Convite enviado”; `pnpm test:rq023:edge` passou 5 casos, incluindo falha fechada por paginação excessiva. Typecheck, check documental e ESLint scoped passaram. Integrado em `main` em 2026-11-02; nenhuma operação hospedada foi executada.
