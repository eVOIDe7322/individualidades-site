# Adaptação arquitetural multi-RPG — 2026-10-26

Status: direção arquitetural aceita por instrução explícita do produto; detalhamento funcional continua nas SPECs DRAFT. Scope: CROSS-CUTTING. Nenhuma funcionalidade final ou estratégia física de banco foi implementada.

## 1. Impact Analysis

| Acoplamento anterior | Adaptação | Evidência / documento |
| --- | --- | --- |
| Produto identificado exclusivamente como Individualidades | Plataforma multi-RPG; primeiro módulo oficial Individualidades | PRODUCT, ADR-018 |
| Ficha colaborativa chamada Character e revisão character_revision | Sheet/SheetMember/SheetRevision; sheet_id/sheet_revision nas especificações atuais | GLOSSARY, SPEC-002/005/012 |
| Domínio central misturava membership com atributos/Técnicas | Core genérico; mapa mecânico preservado no módulo | DOMAIN_MODEL, systems/individualidades/DOMAIN_MODEL |
| Templates e conteúdo sem sistema explícito | system_id e proveniência coerentes em Template/Sheet/conteúdo/snapshots | CONTENT_MODEL, SPEC-008/009/010/015 |
| Equipment/techniques/talents como features gerais | features/systems/individualidades; composição em app | ARCHITECTURE, guia frontend |
| Penpot/livro pareciam fontes de toda a plataforma | Fontes do módulo; Core tem requisitos e futura área visual próprios | DESIGN_SYSTEM, SOURCES |
| IDs CHAR/UX/CONTENT misturavam responsabilidades | Canônicos CORE/IND e aliases estáveis; fontes históricas íntegras | core/RULE_NAMESPACES |
| Bootstrap apontava apenas à estrutura antiga | Prompt revisado e delta ao RQ-002 já integrado | BOOTSTRAP_PLAN, BOOTSTRAP_AI_FIRST_PROMPT |

RQ-002 técnico já existe em main; a expressão “antes do bootstrap principal” passa a significar antes da próxima execução de adequação. Este worktree é documental. Rebranding, mudança de project_id e renomeação dos manifests não são necessários para definir fronteiras e aguardam decisão específica.

## 2. Core Platform Definition

User/Access/Auth/allowlist/conta, RpgSystem, Sheet, Template/TemplateVersion, SheetMember/permissões, biblioteca privada e governança oficial, histórico/SheetRevision/SheetSnapshot, SheetContentSnapshot, lixeira, dirty/autosave/offline/conflitos e administração. Compartilhamento ativo usa membership; ShareLink/ShareSession permanecem apenas como proposta histórica fora do escopo atual (DECISION-017). O Core identifica e autoriza recursos; não interpreta atributos, PI/PT ou Técnica. Definição navegável em [core](core/README.md).

## 3. Individualidades Module Definition

Personagem, atributos, perícias, Talentos, Técnicas, Individualidades/Base, equipamento, progressão, condições, recursos, regras e design da ficha. O módulo fornece dados/validações/cálculos aprovados e UI específica. Livro, BOOK/CALC e Penpot mantêm proveniência e cobertura anteriores. [Entrada do módulo](systems/individualidades/README.md).

## 4. Revised Domain Boundaries

Core puro ← módulo RPG puro ← composição frontend/operações servidor. Domain não importa contracts/React/backend; contracts pode consumir domain público. Registro mínimo de sistemas é metadado; registro de componentes pertence ao app. Servidor resolve sistema/versão por dados confiáveis, aplica autorização central e validação específica. Compartilhamento não conhece RPG; autosave não interpreta payload como mecânica, mas preserva ordem/identidade/revisão e exige validação na gravação.

## 5. Revised Repository Structure

Árvore conceitual alvo, sem criar diretórios vazios ou código fictício:

```text
apps/web/src/
  app/                         composição, registry e router
  routes/                      jornadas
  features/
    authentication/ dashboard/ sheets/ templates/ sharing/
    permissions/ history/ trash/ library/ settings/ admin/
    systems/individualidades/
      sheet/ equipment/ techniques/ talents/ quirks/ progression/
  shared/ui/                   comprovadamente genérico
packages/
  domain/src/
    core/
      access/ users/ sheets/ systems/ templates/ sharing/
      permissions/ history/ trash/ content/
    systems/individualidades/
      attributes/ skills/ talents/ techniques/ quirks/
      equipment/ progression/ rules/
  contracts/src/
    core/
    systems/individualidades/
  database-types/              exclusivamente gerado
supabase/
  schemas/ migrations/ functions/ tests/
docs/
  core/
  systems/individualidades/
  adr/ spec/ rq/ sources/ book/
references/Individualidades.pdf
```

Mantivemos três packages, sem package por sistema. Documentos transversais permanecem na raiz docs e IDs SPEC/RQ mantêm caminhos; índices Core/sistema organizam responsabilidades. Livro/documents BOOK e JSON de evidência continuam nos caminhos legados para preservar links, scripts e hashes. A árvore references/individualidades é destino possível, não requisito de mover o PDF nesta execução; semanticamente ele já é fonte do módulo.

## 6. Naming Changes

| Antes no modelo de plataforma | Agora | Exceções preservadas |
| --- | --- | --- |
| Character / character file | Sheet | Personagem do módulo, quotes e arquivos históricos |
| CharacterMember | SheetMember | IDs legados CHAR continuam aliases |
| CharacterRevision / character_revision | SheetRevision / sheet_revision | Evidências e snapshots de teste antigos não são reescritos |
| character_id | sheet_id | Nomes em probes/JSON históricos permanecem |
| CharacterContent | SheetContent / SheetContentSnapshot conforme significado | Snapshot histórico continua separado de conteúdo |
| Global equipment/techniques/talents | systems/individualidades/... | Categorias futuras pertencem a seus módulos |
| Livro/Penpot como design geral | Fonte do módulo Individualidades | Requisitos explicitamente comuns foram mantidos no Core |
| Nome/namespace técnico Individualidades | Descrição genérica, namespace legado temporário | Marca/manifests/repo/infra dependem de DECISION-060 |

Não houve substituição cega de “personagem” em fontes do livro. Regras antigas são rastreáveis por [aliases](core/RULE_NAMESPACES.md). Enunciados mistos TEMPLATE-002/CONTENT-001 foram qualificados; mecânicas/catálogos específicos permanecem do módulo.

## 7. Database Modeling Implications

RpgSystem → Template → TemplateVersion → Sheet → revisão/snapshot. Sheet mantém system_id/template_id/template_version; privado mantém owner_id/system_id; oficial mantém system_id/content_type/version; snapshot mantém escopo de Sheet/sistema. Nenhuma dessas listas é DDL aprovado. O Core não recebe sheets.strength/power/quirk ou enum global de conteúdo.

DATA_MODEL compara relacional por módulo, payload tipado/versionado e híbrido; nenhuma estratégia escolhida. Validação confiável, relações consultáveis, RLS e migrations são critérios obrigatórios. Atualização não pode transferir dados de um sistema a outro por identificador forjado; SQL de produto aguarda DECISION-057 e RQ de dados. Banco original, migrations e tipos gerados não foram alterados.

## 8. Frontend Modeling Implications

Dashboard lista/filtro Todos ou sistema; templates e library têm contexto de RPG; Admin combina gestão geral e conteúdo/templates/versões por sistema. Renderer é resolvido por system_id na composição web. Sistema/versão sem suporte gera erro explícito, sem fallback para Individualidades. Não foi implementado renderer ou tela. Penpot atual é Individualidades / Character Sheet; APP SHELL / CORE PLATFORM ainda necessita design próprio, incluindo login.

## 9. Documentation Changes

Atualizados produto, glossário, domínio, arquitetura, regras/aliases, conteúdo, implicações de dados, design/fontes, segurança/permissões/versionamento/sincronização, guias de agentes/packages, SPECs, template de RQ, roadmap e contrato de bootstrap. Mecânicas extraídas foram organizadas no módulo e mantêm suas fontes. A adaptação de nomenclatura alcança os modelos atuais; ADRs antigas, RQs concluídos, transcrições e JSONs mantêm o registro histórico.

## 10. ADR Proposal

[ADR-018 — Multi-RPG Platform Architecture](adr/ADR-018-multi-rpg-platform-architecture.md) está Accepted porque a separação foi explicitamente determinada pelo produto. A implementação não foi aprovada por esse status. As ADRs anteriores continuam válidas, especializadas por esta decisão, com data e limites históricos preservados.

## 11. SPEC Roadmap Changes

Prioridade: SPEC-001/002/003 para vocabulário/fronteiras → SPEC-005/008/009/010/012 para sistema/proveniência → SPEC-014/015/016 para integridade e opções → RQ técnico de adequação do bootstrap → capacidades Core e primeiro módulo por RQs verticais. SPEC-011 fica explicitamente SYSTEM/INDIVIDUALIDADES. Cada SPEC/RQ tem Scope; a maturidade DRAFT não foi promovida. [Roadmap revisado](spec/README.md).

## 12. Risks

| Risco | Tratamento / limite |
| --- | --- |
| Generalização antecipada virar engine universal | Registry mínimo; módulos compilados; nenhum builder/DSL/plugin runtime |
| Core importar sistema por barrel indireto | APIs públicas por subdomínio e check negativo exigido no próximo bootstrap |
| JSONB mascarar ausência de modelo | Comparação explícita, decisão física aberta e validação/consulta/integridade como gates |
| Vazamento por snapshot ou conteúdo cruzado | Autorização central + mesmo sistema + biblioteca privada isolada, incluindo joins/RPC/offline |
| Versões antigas sem interpretação compatível | Proveniência preservada; DECISION-058; sem fallback ou migração silenciosa |
| Histórico anterior confundido com aceite multi-RPG | RQ-002/probes mantêm escopo original; nova adequação exige evidência própria |
| Design de ficha virar shell universal | Fontes e áreas separadas; aprovação por capacidade |
| Renomeação quebrar fontes ou bootstrap existente | Aliases/paths históricos mantidos; renomeação técnica futura rastreada |

## 13. Open Decisions

- DECISION-057: armazenamento dos dados específicos, a escolher só no RQ pertinente.
- DECISION-058: compatibilidade/versões dos sistemas, templates, payloads e comandos offline.
- DECISION-059: ciclo de publicação/retirada e administração de sistemas, sem builder arbitrário.
- DECISION-060: marca e namespace técnico; descrição genérica já adotada sem inventar nome público.
- Permanecem DECISION-013 (auditoria administrativa/segurança), gates de design, papéis/links/lixeira e políticas de conflito/retensão das capacidades afetadas. Não foram fechados pela mudança arquitetural.

## 14. Recommended Next Step

Executar o [prompt-mãe de bootstrap AI First revisado](BOOTSTRAP_AI_FIRST_PROMPT.md), começando pela comparação da base main/RQ-002 com o delta e pela preparação/revisão do RQ técnico. Só implementar critérios técnicos autorizados e suficientemente fechados. Não começar ficha/login funcional, novo RPG, engine universal ou schema específico antes dos respectivos RQs READY.

## Validação e alcance

Validação executada em 2026-10-26: node scripts/check-docs.mjs passou — 135 documentos Markdown, 540 definições de IDs, 180 threads preservadas, 54 conceitos do livro em dez capítulos e hash do PDF inalterado. O checker também exige os documentos da arquitetura e Scope explícito em SPECs/RQs. git diff --check passou. Esse comando documental não valida importação real de um runtime ainda ausente neste worktree nem comportamento multi-RPG. Os checks de código, DB/RLS, renderer, autosave e E2E pertencem aos RQs de implementação; N/A nesta adaptação sem runtime/schema. Nenhum teste de aplicação foi executado.
