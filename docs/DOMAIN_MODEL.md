# Modelo de domínio

Status: separação Core Platform / RPG Systems aprovada em ADR-018; dados físicos, contratos e funcionalidades dependem de RQs. Sem agregados físicos ou tabelas inferidos.

## Core Platform

| Contexto | Conceitos | Invariantes |
| --- | --- | --- |
| Acesso | User, Account, Allowlist, permissões de app/IA/admin | user_id estável; estado e autorização atuais; sem ownership implícito |
| Sistemas | RpgSystem, RpgSystemDefinition | Identidade do sistema separada de User e de System Admin; registro mínimo |
| Templates | Template, TemplateVersion | Um sistema por Template; versões pertencem ao Template; criação só por versão selecionada |
| Fichas | Sheet, SheetMember, papéis, ciclo de vida | Sheet preserva system_id/template_id/template_version; vários Owners; Editor não exclui |
| Conteúdo | OfficialContent, CustomContent, SheetContentSnapshot | Sistema e tipo específicos; privado tem owner_id; inserção não abre biblioteca |
| Sharing | SheetMember e papel | Acesso compartilhado exige membership explícita de conta ativa autorizada; links/sessões fora do escopo atual (DECISION-017) |
| Histórico | SheetRevision, SheetSnapshot, atribuição | Revisão/autor/tempo; sem interpretar nível, PV ou Técnica; Editor/Owner leem histórico |
| Persistência local | Dirty state, alteração pendente, fila, conflito | Ordem por ficha/autor, revisão-base; nova autorização na sincronização |
| Administração | Usuários/allowlist; sistemas/templates/versões/oficial | Capacidades explícitas; editores de conteúdo pertencem aos módulos |

RpgSystem → Template → TemplateVersion → Sheet → SheetRevision / SheetSnapshot é a cadeia de origem. Sheet associa-se a exatamente um sistema e a uma versão de Template desse mesmo sistema. OfficialContent, CustomContent e SheetContentSnapshot respeitam o mesmo contexto ao entrar na ficha. Identificadores físicos, formato de versões e modelagem de relações aguardam SPEC-015.

## RPG Systems

[Individualidades](systems/individualidades/DOMAIN_MODEL.md) conhece personagem, atributos, perícias, progressão, Talentos, Técnicas, Individualidades, inventário, condições e cálculos. Seu livro e Penpot são fontes específicas. O módulo define tipos de ficha/conteúdo e validações, sem fornecer Auth, membership, sharing, histórico ou sincronização alternativos.

Permissão e validade mecânica são verificações distintas e ambas necessárias para uma alteração protegida. O módulo não decide quem é Owner; o Core não interpreta custo em PT. Dados sem validação do módulo não podem ser gravados como válidos apenas porque possuem um system_id conhecido.

## Direção de dependência

Core puro ← módulos puros de RPG ← composição frontend / operações servidor. Core nunca importa systems/individualidades. Transporte fica em contracts e o domínio não importa contratos de transporte. UI React fica em apps/web; módulo de domínio não tem DOM/Supabase/CSS.

O registro mínimo descreve id/name; o registro de renderers é responsabilidade da composição web e o de validadores server-side é da composição do servidor. Nenhum componente React pertence a RpgSystemDefinition no Core. A resolução usa sistema/origem confiáveis da Sheet. Não há carregamento de plugins externos nem um esquema universal de campos.

## Adicionar outro RPG

Acrescentar módulo de domínio e contratos próprios, tipos/conteúdo/templates específicos e renderer; registrar na composição. Reutilizar entidades, autorização, revisões e salvamento do Core. Não alterar o domínio de Individualidades para incluir termos do novo RPG. Ajustes no Core só ocorrem diante de requisito comum demonstrado e RQ apropriado. Validação cruzada rejeita template/conteúdo/snapshot de outro sistema.

Próximos gates: armazenamento específico (DECISION-057), compatibilidade/versões (DECISION-058), ciclo administrativo de sistemas (DECISION-059). Pendências anteriores de autoria, offline, lixeira e auditoria continuam nas respectivas SPECs; não se fecham por renomeação.
