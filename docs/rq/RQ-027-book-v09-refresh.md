# RQ-027 — Atualização do conteúdo de Individualidades para V0.9

**Scope:** SYSTEM/INDIVIDUALIDADES
**Status:** Migrations aplicadas ao Supabase LOCAL sem reset; pronta para teste funcional, checks t?cnicos pendentes
**Fonte:** `references/individualidades/2026-11-05/Individualidades-V0.9.pdf`
**SHA-256:** `2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57`

## Objetivo

Tornar V0.9 a fonte corrente do módulo, refletindo as habilidades, enfoques e demais catálogos oficiais na UI, nas fontes versionadas e numa migration local. A edição de 28/10 permanece evidência histórica, sem sobrescrita.

## Recorte concluído no código

- Atualiza 277 definições oficiais dos catálogos, preservando UUIDs existentes: 6 Variantes, 17 Personalidades, 75 Talentos, 81 habilidades escolhidas, 44 Equipamentos, 36 Condições e 18 Treinamentos.
- Atualiza as 18 habilidades básicas e os 27 estágios de enfoque.
- Atualiza as 24 Modificações com texto das páginas 65–66.
- Altera a apresentação do enfoque tático para **Flanqueador**; `escaramucador` continua sendo o identificador persistido para compatibilidade com fichas existentes.
- Atualiza comentários de fonte de perícias e o hash de ruleset usado em novas fichas. A lista de 23 perícias e os atributos associados foram conferidos nas páginas 90–91.
- Adiciona manifests com hash e página de origem, evidência de correspondência de IDs e gerador determinístico da migration.

## Fontes por seção

| Conteúdo | V0.9 |
| --- | --- |
| Criação, fórmulas de recursos e movimento | §§2.1–2.3, pp. 6–10 |
| XP, progressão e Talentos | §§3.1–3.4, pp. 15–25 |
| Especializações, habilidades e enfoques | §4.2, pp. 27–53 |
| Modificações | §4.9, pp. 65–66 |
| Treinamentos e aprimoramentos | §§5.2–5.6, pp. 84–89 |
| Perícias | §6.1, pp. 90–91 |
| Equipamento e itens de suporte | §§8.1–8.5, pp. 123–130 |
| Condições | Capítulo 10, pp. 137–141 |

## Identidade e compatibilidade

Itens oficiais mantêm UUIDs para preservar vínculos de ficha e de template. Onde o título permaneceu, o UUID foi mantido por título. As 31 substituições de habilidade foram associadas aos IDs restantes na mesma especialização, com nomes anteriores e atuais registrados em `docs/sources/rq027-ability-id-mapping.json`; isso preserva os vínculos estruturais e não declara equivalência mecânica entre os textos. A migration incrementa `version` apenas quando definição ou proveniência mudou; instâncias e snapshots personalizados não são reescritos.

`escaramucador` continua aceito como valor persistido e passa a ser apresentado como Flanqueador. Fichas existentes não recebem alteração retroativa do hash de ruleset ou de suas escolhas. Novas fichas usam o hash V0.9. Conteúdo oficial por referência passa a mostrar a definição atual V0.9, conforme o comportamento já aprovado para catálogos oficiais.

## Arquivos de fonte e geração

- `docs/sources/rq027-v09-individualidades-catalog.json`
- `docs/sources/rq027-v09-basic-abilities.json`
- `docs/sources/rq027-v09-modifications.json`
- `docs/sources/rq027-ability-id-mapping.json`
- `scripts/build-rq027-book-refresh.mjs`
- `supabase/migrations/20261105215900_individualidades_v09_ruleset_hash_compatibility.sql`
- `supabase/migrations/20261105220000_individualidades_v09_catalog_refresh.sql`
- supabase/migrations/20261106014601_individualidades_v09_declarative_review.sql

O gerador valida a integridade do PDF, os contratos, as contagens e os IDs antes de escrever DML. O schema declarativo foi comparado no shadow DB e sua migration foi gerada pelo Supabase CLI. As tr?s migrations foram aplicadas ao Supabase LOCAL existente sem resetar volumes; nenhum banco hospedado ou produ??o foi alterado.

## Critérios de aceite

- [x] V0.9 preservada em `references/` com hash verificável.
- [x] Conteúdo oficial e regras correntes do módulo vinculados às páginas da edição atual.
- [x] IDs oficiais mantidos e mudanças de nome rastreáveis.
- [x] UI de habilidades básicas e enfoque atualizada; enfoque aparece como Flanqueador.
- [x] DML de refresh oficial reexecutável; não altera custom content, snapshots, fichas, memberships ou histórico de usuários.
- [x] Compatibilidade de `rulesetSourceHash`: fichas existentes mantêm a edição de origem; novas criações recebem a edição selecionada no Template.
- [ ] Contratos e build validados na branch.
- [ ] Migrações revisadas e validadas contra banco local; não aplicadas neste recorte. `supabase db schema declarative sync --no-apply` não iniciou o shadow DB porque o Docker Engine estava indisponível; a migration de compatibilidade foi escrita a partir do diff declarativo e aguarda revisão com o engine.

## Fora do recorte

Aplicar a migration em Supabase, incluindo produção; recalcular fichas antigas; reescrever conteúdo personalizado ou snapshots; migrar templates já publicados; editar o Penpot; e alterar regras sistêmicas que não estejam nos campos/contratos existentes. A migration não cria eventos de auditoria/autoria de Admin para uma publicação editorial.
