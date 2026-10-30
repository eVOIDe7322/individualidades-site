# Core Platform

Scope: CORE. Definição aprovada em [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md); detalhamento funcional ainda depende das SPECs e RQs.

O Core oferece usuários, Auth, allowlist, estados de conta, sistemas suportados, Sheets, templates/versionamento/proveniência, membership, permissões, links/sessões, histórico, snapshots, lixeira, autosave, offline, propriedade da biblioteca privada, governança oficial e administração. Não interpreta regras ou campos do livro.

| Conceito | Responsabilidade comum |
| --- | --- |
| RpgSystem | Identifica o sistema suportado; metadados essenciais, sem engine de regras |
| Sheet | Arquivo colaborativo genérico; sistema/origem, identidade, nome, estado e ciclo de vida |
| Template / TemplateVersion | Origem de criação ligada a um sistema; versão preservada pela Sheet |
| SheetMember | Relação usuário–ficha e papel; vários Owners são possíveis |
| OfficialContent / CustomContent | Identidade, sistema, propriedade/governança e versão; estrutura específica é do módulo |
| SheetContentSnapshot | Cópia no escopo da ficha, sem conceder acesso à origem privada |
| SheetRevision / SheetSnapshot | Concorrência, autoria, tempo e retenção; sem conhecer PV ou Técnica |

Permissões consultam conta/allowlist e vínculo/concessão da ficha; escolher RPG não concede acesso. Admin não é Owner implícito. Histórico de ficha visível a Editor/Owner segue a decisão de 2026-10-26; auditoria administrativa continua em DECISION-013. Autosave e fila offline preservam identidade, revisão e alterações sem interpretar regras do RPG.

Entradas: [Produto](../PRODUCT.md), [domínio](../DOMAIN_MODEL.md), [regras e aliases](../BUSINESS_RULES.md), [permissões](../PERMISSIONS.md), [dados](../DATA_MODEL.md), [versionamento](../VERSIONING.md), [sincronização](../spec/SPEC-013.md). O livro de Individualidades não é fonte mecânica do Core.

Operação de acesso RQ-003: [prontidão](ACCESS_READINESS.md), [runbook local](ACCESS_OPERATOR_RUNBOOK.md) e [desenho de operação hospedada](ACCESS_OPERATIONS.md).

Design próprio em revisão: [Core UX Design Architecture](../CORE_UX_DESIGN_ARCHITECTURE.md), com página separada no Penpot e [comentários formais Core](PENPOT_NOTES.md). Ficha de Individualidades preservada e demonstrada dentro do Editor Shell; nenhuma funcionalidade final nesta etapa.
