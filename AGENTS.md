# Plataforma multi-RPG — instruções para agentes

Este repositório implementa uma plataforma de fichas para múltiplos RPGs; Individualidades é o primeiro módulo oficial. A fase atual é **implementação local multi-RPG**: os recortes autorizados de RQ-003 a RQ-013 incluem ficha interativa e catálogos. SPECs futuras continuam sujeitas aos próprios gates. Estas instruções especializam o AGENTS editorial do diretório pai. O contexto explícito de produto prevalece sobre a hierarquia editorial do pai. Parágrafos de progresso datados abaixo são históricos; a integração em main é documentada em docs/INTEGRATION_MAIN.md e não altera aprovações/limites de produção.

## Comece aqui

1. Leia [README](README.md), [RQ ativo](docs/rq/README.md), Business Rules citadas e ADRs aplicáveis.
2. Identifique domínio, testes existentes e impacto em schema, contratos, segurança e frontend.
3. Classifique a mudança como CORE, SYSTEM/<id> ou CROSS-CUTTING. Consulte livro/Penpot apenas do módulo pertinente e fontes próprias do Core; livro de Individualidades não governa o Core.
4. Registre ambiguidades como DECISION-REQUIRED em OPEN_DECISIONS; continue trabalho independente.
5. Implemente somente critérios fechados do RQ. Sugestão não vira requisito por iniciativa do agente.

## Fontes de verdade

| Responsabilidade | Local |
| --- | --- |
| Produto | docs/PRODUCT.md |
| Glossário | docs/GLOSSARY.md |
| Regras de negócio | docs/BUSINESS_RULES.md |
| Mecânicas Individualidades | references/Individualidades.pdf + docs/book/ + docs/systems/individualidades/ |
| Decisão arquitetural | docs/adr/ |
| Design e comportamento | Penpot + docs/DESIGN_SYSTEM.md + docs/PENPOT_NOTES.md |
| Domínio | packages/domain/ (Core genérico e módulos específicos tipados) |
| Banco atual | supabase/schemas/ |
| Histórico do banco | supabase/migrations/ |
| Tipos DB | packages/database-types/ (gerados; sem tabelas de produto) |
| Contratos | packages/contracts/ |
| Frontend por feature | apps/web/ |
| Segurança/RLS | docs/SECURITY.md + supabase/ |
| Requisito de implementação | docs/rq/ |
| Pendências | docs/OPEN_DECISIONS.md |
| Proveniência | docs/SOURCES.md |

Prioridade: decisões explícitas de produto > livro para mecânicas > Penpot para visual/UX e indicação de automação > ADRs aprovadas posteriormente. Conflitos são registrados; prioridade não autoriza alterar silenciosamente uma mecânica. Comentário prevalece sobre layout para comportamento. Comentário resolvido continua evidência histórica; verificar se foi substituído.

## Fronteiras

- apps/web pode consumir domain, contracts e database-types.
- domain é TypeScript puro: sem React, DOM, browser, Supabase ou CSS.
- contracts usa Zod em contratos compartilhados; não depende de React ou features.
- database-types é exclusivamente gerado: GENERATED FILE — DO NOT EDIT MANUALLY.
- supabase/functions pode consumir contratos e domínio compatíveis com o runtime; provar resolução de imports no bootstrap.
- Features importam APIs públicas (index.ts) de outras features; evitar ciclos e imports em diretórios internos.
- Sem apps/api, packages especulativos, Redux, Tailwind, Next, GraphQL, tRPC ou Turborepo.
- Dependência nova exige necessidade no RQ e atualização de lockfile. Zustand só com necessidade concreta.

## Trabalho rastreável

IDs permanecem estáveis. Livro: BOOK-xxx; comentário: PENPOT-xxx; regra de produto: prefixo do domínio; SPEC-xxx; RQ-xxx; CALC-xxx. Os RQ-xxx existentes no Penpot são **IDs de design externos**, não RQs deste repositório.
Cadeia: fonte/página ou node/comentário → regra → SPEC → RQ → código → teste/evidência.
Não inventar fórmula, catálogo, arredondamento, progressão ou automação. Fórmula no livro não basta: exige design/especificação explícita e ficha CALC validada.

## Git

main deve permanecer estável. Nunca desenvolver diretamente nela. Branches rq/NNN-slug para implementação e spec/NNN-slug para especificação. Não fazer commits, push, PR ou deploy sem necessidade/autorização da tarefa. Não reverter trabalho de outro autor.
RQ vertical mantém docs/domain/contracts/DB/frontend/testes na mesma branch/PR. Worktrees opcionais: ver docs/BOOTSTRAP_PLAN.md. Não iniciar agentes paralelos sem solicitação explícita ou instrução aplicável.

## Comandos e ambiente

Node 24 LTS e pnpm fixado no package.json. RQ-004 concilia o bootstrap técnico com a especificação multi-RPG. pnpm check executa docs, fronteiras AST, lint, tipos, unidade e build; test:e2e prova o shell técnico; test:edge prova imports em container isolado. Consulte docs/BOOTSTRAP_PLAN.md para comandos e limites. Isso não comprova funcionalidades de produto.
Não apresentar testes inexistentes como aprovados. Não testar em produção. LOCAL usa dados sintéticos e Supabase local; PRODUCTION não é alvo de reset, seed ou suíte automatizada.

## Segurança e banco

Leia supabase/AGENTS.md antes de backend. Sem SQL de produto até domínio/permissões fechados. Sem alteração manual de produção, bypass de RLS, senha em plaintext ou secret no browser.
Privacidade é testada com casos negativos. Custom content de terceiros nunca pode ser exposto por associação à ficha; usar snapshot próprio.
Ao alterar schema declarativo, gerar/revisar migration, reset local, testar grants/RLS e regenerar tipos; nunca editar tipos à mão.

## Definition of Done

Critérios do RQ, regras, fontes e pendências vinculados; typecheck/lint/unidade/DB/RLS/integração/E2E/visual aplicáveis aprovados com evidências; schema+migration verificados; docs atualizadas; nenhum TODO crítico oculto. Justificar N/A. Sem baseline visual inferida ou aceite baseado em “parecido”.
Para documentação/SPEC: links e IDs verificáveis, limites de cobertura explícitos e fonte preservada. Para implementação: somente o recorte autorizado do RQ, com os checks aplicáveis e sem promover testes locais a prova de produção.

## Core ou RPG System?

Antes de trabalhar, aplicar ADR-018 e declarar Scope no RQ. Se a funcionalidade existe por causa de regras de um RPG, colocá-la em systems/<id>; o Core usa Sheet/RpgSystem/Template e não conhece Técnica, PI/PT ou atributos. Core nunca importa módulos, inclusive por reexport; módulo depende de APIs públicas do Core. Composição web/servidor conecta renderer/validador compilados.

Domain e contracts separam src/core de src/systems/individualidades; features específicas ficam em apps/web/src/features/systems/individualidades. Autorização, sharing, histórico, autosave e offline são centrais. Preservar system_id/origem compatíveis e privacidade dos snapshots; não modelar tudo como JSON irrestrito. Novos tipos de conteúdo são do sistema, sem enum global.

Livro/Penpot atuais são de Individualidades; fontes históricas não são reescritas. IDs antigos permanecem aliases em docs/core/RULE_NAMESPACES.md. Usar nomes qualificados em regras novas. Sem builder, DSL, SDK de plugins, microserviços ou novos packages sem necessidade. O bootstrap multi-RPG está implementado e validado na branch `rq/004-multi-rpg-bootstrap`, aguardando revisão. RQ-003 está READY FOR IMPLEMENTATION; a execução começa em branch própria e não promove fixtures para schema de produto.

## Estado do RQ-005 — 2026-10-28

Execução na branch rq/005-create-sheet-from-template, worktree .worktrees/spec-005-sheet-creation. RQ-005 IN PROGRESS: domínio/contratos e CALC-122 implementados; Auth RQ-003 incorporada por snapshot rastreado, sem alterar a origem. Fonte atual do módulo: references/individualidades/2026-10-28/Individualidades.pdf e docs/systems/individualidades/CURRENT_RULESET.md. references/Individualidades.pdf e docs/book são históricos da edição anterior. Próxima etapa é schema/RLS/operação atômica e depois UI; não reabrir os gates semânticos já fechados nem afirmar que a criação está funcional.

## Continuação autorizada — RQ-006

O usuário solicitou a implementação interativa e a fidelidade aos frames aprovados. RQ-005 está REVIEW; RQ-006 executa edição persistida na branch rq/006-sheet-editing, nesta mesma worktree. O parágrafo anterior é histórico. Dados iniciais são preservados; estado corrente tipado e revisão Core são separados. Não reintroduzir o renderer simplificado/somente leitura nem remover as 23 perícias. DECISION-028 foi resolvida: piso apenas no resultado final, sempre para Individualidades.

## Continuação autorizada — RQ-007

A branch atual desta worktree é rq/007-content-catalogs; RQ-007 está REVIEW após testes e aplicação LOCAL sem reset. O pedido explícito substituiu os novos registros manuais pelos seletores do livro e criação privada. Biblioteca personalizada só do autor; inserção cria snapshot independente, sem expor origem privada. Conteúdo oficial acompanha a definição publicada atual, preservando dados operacionais da instância; não inferir origem de registros antigos pelo nome. O usuário autorizou saldo negativo de PT em confirmações. Fonte atual e limites em docs/systems/individualidades/CONTENT_CATALOGS.md. pnpm test:rq007 testa migrations/API/Chromium em fixture isolada. Não promover exemplos de Técnicas a sementes oficiais nem converter prosa em efeitos automáticos.

## RQ-008 — publicação de habilidades oficiais

Branch atual rq/008-official-abilities, estado REVIEW. System Admin ativo publica básicas/escolhíveis sem membership de Sheet. Cargo vem do banco, não de user_metadata. Nunca converter Owner/Editor em System Admin nem presumir acesso a bibliotecas privadas. O usuário aprovou uma concessão LOCAL separada e auditada à conta especificada; isso não autoriza outras concessões. 18 básicas estão no catálogo, com fallback compilado só para respostas antigas. Publicações preservam níveis/especialização das básicas, versionam antes/depois e propagam por referência/foco/polling. Não converter texto em efeito automático. pnpm test:rq008 usa fixture isolada; não resetar banco de uso.

## RQ-009 — cards do enfoque

Branch atual rq/009-focus-ability-cards, REVIEW. Página Talentos e Habilidades mostra três estágios do enfoque (1/6/12), conforme escolha e nível calculado por XP. Textos compilados do livro atual pertencem ao módulo; não executam efeitos nem integram os 99 itens editáveis de RQ-008. Nenhuma mudança no banco/Core. Tipos/lint/build, 21 testes web e previews desktop/estreito passaram; sem baseline visual nova nem teste autenticado adicional.

## RQ-010 — expressões em descrições

Branch atual rq/010-description-calculations, REVIEW. IND-DESC-001/CALC-123: chaves delimitam aritmética restrita com FOR/VEL/INT/CAR/CON/TEC/POD/PROF/NVL, piso final e tooltip de substituições. Parser puro no módulo domain; nunca usar eval/Function ou executar efeitos. Preservar expressão original na edição/histórico e texto inválido na leitura. Contexto React só na ficha; Admin sem ficha conserva texto literal. 43 testes web, tipos/lint/build e preview Chromium de hover/foco/Escape/edição/recalcular passaram; sem mudança em banco/Core ou baseline visual nova.

## RQ-011 — formatação editorial do conteúdo

Branch atual rq/011-ability-calculation-formatting, REVIEW. Revisão de 218 entradas; 64 itens oficiais e sete estágios de enfoque receberam fórmulas. Preservar os JSON originais e o overlay antes/depois em docs/sources/rq011-ability-formatting.json. Migration somente de dados compara texto anterior por campo e incrementa versão sem sobrescrever edições divergentes; replay é inócuo. Não converter custo de uma Técnica em TEC nem valores contextuais em atributos do usuário. Vitalidade PE segue a decisão global de piso; divergência histórica registrada. Aplicado só LOCAL, sem reset; privados/snapshots/histórico/roles preservados. 163 pgTAP, 11 jornadas Chromium, 61 testes Node e 43 web passaram; convergência declarativa sem alterações. Sem alteração no Penpot ou baseline nova.

## RQ-012 — cálculos nos treinamentos

Branch atual rq/012-training-calculation-formatting, REVIEW. 18 treinamentos revisados, nove formatados, aplicados somente LOCAL sem reset. Resolver descrição do snapshot/vínculo pelo instance_id na tabela e no formulário; não inferir origem pelo nome. Usar o mesmo contexto matemático; nunca recalcular PT pagos ou aplicar benefícios pela descrição. Reserva, Grau, compras anteriores e dados de terceiros permanecem contextuais; não calcular parcialmente constantes de uma fórmula desconhecida. 168 pgTAP, 12 jornadas Chromium, 63 testes Node e 45 web passaram; schema convergente sem mudança. RQ012_EVIDENCE=1 grava evidência própria da suíte, preservando relatórios anteriores. Nenhum dado privado/histórico/cargo foi alterado.

## RQ-013 — textos estruturados como o formulário Admin

Branch atual rq/013-structured-ability-text, REVIEW. 174 definições revistas; 159 reorganizadas nos campos existentes (156 em lote + três edições anteriores revistas em migration complementar). Preservar os dois overlays de RQ-013 e o efeito completo; metadados básicos têm fonte no livro atual. Não inventar ativação/custo ausentes nem converter frequência em gasto. Cards de básicas/escolhíveis/talentos exibem AbilityDetails. Guardar de modo coerente todos os campos textuais, inclusive efeito não alterado; divergência preserva entrada inteira. As três divergências locais foram conferidas e corrigidas separadamente com efeitos mantidos. 176 pgTAP, 13 jornadas Chromium, 66 testes Node e 47 web; complemento DML validou três estados/replay/edição mais nova. Aplicado só LOCAL sem reset; privados/histórico/roles preservados. RQ013_EVIDENCE=1 preserva relatórios anteriores. Sem nova permissão administrativa, schema ou baseline visual.
