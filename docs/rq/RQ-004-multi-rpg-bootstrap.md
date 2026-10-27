# RQ-004 — Adequação do bootstrap multi-RPG

Scope: CROSS-CUTTING.

## Status

REVIEW — recorte técnico implementado e validado em 2026-10-26. Criado após auditoria da base e fechamento do recorte técnico. Autorização: usuário aprovou o plano de retomada e solicitou iniciar o ambiente e prosseguir. Branch: rq/004-multi-rpg-bootstrap. Não autoriza funcionalidades finais, merge em main, commit, push ou deploy.

## Context

main/9b83dcc contém o bootstrap técnico RQ-002; spec/001-product-scope/feff6bd contém a especificação multi-RPG e o design Core REVIEW. A branch técnica parte de main e recebe a documentação por integração sem commit, preservando os commits de origem. Conflitos de documentação são conciliados com as evidências técnicas de RQ-002. O checker herdado usa regex por package e rejeita todo subpath público; não cobre Core → sistema, reexports, imports dinâmicos ou ciclos.

## Objective

Reunir runtime e especificação na mesma árvore revisável, disponibilizar a fronteira mínima de metadados do primeiro sistema e verificar mecanicamente a direção das dependências, sem regras RPG, telas finais ou banco de produto.

## Business Rules

CORE-SYSTEM-001/002, CORE-SHEET-007, CORE-TEMPLATE-005, CORE-CONTENT-006/007 e CORE-ENV-001/002 em [BUSINESS_RULES](../BUSINESS_RULES.md). Metadados mínimos RpgSystemDefinition: id/name; Individualidades é o único módulo oficial desta entrega. Nomes/namespace técnicos legados permanecem conforme DECISION-060.

## Related Specs

SPEC-002/003 (fronteiras conceituais), SPEC-014 (segurança), SPEC-016 (runtimes/imports), SPEC-018/019 (verificação/reprodução). SPEC-015/DECISION-057/058 só bloqueiam futura persistência específica; nenhuma estratégia física é escolhida neste RQ.

## Related ADRs

ADR-002/003/004/005/006/007/008/018. [Prompt-mãe](../BOOTSTRAP_AI_FIRST_PROMPT.md) e [arquitetura](../ARCHITECTURE.md).

## Penpot Reference

N/A para mudança visual: o placeholder técnico existente permanece sem redesenho. A página Core está REVIEW e não é autorização de implementação final. Não alterar frames ou usar raster de ficha como componente funcional.

## Scope

- Conciliar base técnica e especificação sem modificar main ou criar commit.
- Domain/core publica RpgSystemDefinition; módulo Individualidades publica apenas seus metadados id/name, consumidos pela composição técnica.
- Contracts/core valida o DTO mínimo de metadados; módulo valida seu identificador específico. Não criar payload genérico de Sheet ou enum global de conteúdo.
- Exports públicos explícitos por Core/módulo; barrel raiz não reexporta sistemas.
- Composição web conhece o único módulo compilado e valida seus metadados; não implementar renderer ou telas de produto.
- Checker AST para imports/reexports/type imports/import dinâmico, APIs públicas declaradas, Core/módulo, features e ciclos. Testes negativos usam arquivos virtuais, sem segundo RPG de produto.
- Provar imports compartilhados no runtime Edge local com fixture exclusivamente de teste, sem serviço de produto ou acesso a dados.
- Executar checks reais de documentação, fronteiras, lint, typecheck, unidade, build e smoke E2E; instalação/lockfile congelados e Docker local preservados.

## Out of Scope

Auth funcional/RQ-003, schema/migrations/RLS de produto, mudanças no banco atual, modelos finais de Sheet/conteúdo, builder/DSL/plugins, renderer, dashboard/login finais, fórmulas/CALCs, novos RPGs, rebranding e upgrades de dependências sem necessidade demonstrada.

## Domain Changes

Somente metadados essenciais em core/systems e systems/individualidades, puros e com APIs públicas. Não criar diretórios vazios para todo o mapa conceitual.

## Database Changes

N/A: nenhuma alteração de schema, seed, migration ou tipos gerados. Iniciar containers existentes não reseta dados. Preservar project_id e volumes locais. Não testar em produção.

## Security Impact

Não introduzir secrets ou permissões. Core não importa módulos, contratos, web ou banco; contratos não importam UI/backend. Verificação transacional de autorização e compatibilidade de sistema continuam nos RQs de produto. Fixture Edge não usa Auth, DB, chaves ou dados de usuários e não é publicada.

## Frontend Changes

Registro estático mínimo em src/app; consome APIs públicas declaradas. Placeholder, layout e rotas de produto permanecem fora deste recorte. Features específicas não são globais.

## Backend Changes

Somente fixture de prova de imports do Core e módulo no runtime Supabase Edge local. Sem endpoint de aplicação. Registrar comando, imagem/runtime, resultado e limpeza do recurso temporário.

## Acceptance Criteria

1. Código técnico de main e documentação multi-RPG coexistem sem marcadores/conflitos não resolvidos; evidências herdadas e execução atual são distintas.
2. Consumidor importa APIs Core e módulo por subpaths explicitamente exportados; acesso privado é recusado. Domain permanece sem DOM/React/Supabase/CSS/Node e sem dependência de transporte/banco.
3. Checker nega Core → sistema, inclusive por barrel intermediário, import type, reexport e import dinâmico. Imports computados não rastreáveis são recusados nos diretórios verificados.
4. Módulo pode consumir Core público; não consome outro RPG. Features gerais não importam módulos específicos; cross-feature usa index público e ciclos são recusados.
5. Composição contém Individualidades, valida metadados e não inventa renderer/validador de ficha, segundo RPG ou fallback universal.
6. Fixture Edge executa imports Core/Individualidades/contratos no runtime real local; nenhum dado/schema/projeto remoto é acessado e o recurso temporário é removido.
7. Check documental, testes positivos/negativos de fronteiras, typecheck, lint, unidade, build, scan de bundle e smoke E2E aplicáveis passam. Registrar falhas/limites reais, sem reaproveitar aceite anterior como prova nova.
8. Docs de ambiente, comandos, RQs e AGENTS refletem esta árvore executável e os gates restantes. Main, fontes do livro e comentários existentes são preservados.

## Tests Required

| Critérios | Verificação |
| --- | --- |
| 1/8 | git diff --check; check:docs; ausência de conflitos; main preservada |
| 2–4 | Casos AST negativos/positivos em Node, sem arquivos falsos no domínio de produto; check:boundaries |
| 5 | Teste de composição web e rejeição de metadados inválidos no contrato específico |
| 6 | Prova isolada do runtime Edge, sem rede/portas e com dados constantes de metadados |
| 7 | pnpm check e test:e2e, lockfile congelado |
| DB/RLS/visual | N/A: sem schema/policies de produto nem implementação visual aprovada |

## Dependencies

RQ-002 e ADR-018 disponíveis. Node 24, pnpm fixado, dependências existentes e Docker local. Gates de Auth, armazenamento/versionamento de dados, administração de sistemas e aprovação visual continuam fora deste recorte.

## Migration Notes

Sem migration de dados. Não renomear projeto/namespace, não editar Database à mão e não copiar node_modules/.env de outro worktree. Conciliação usa commits existentes como fontes; nenhuma mudança em produção.

## Definition of Done

Critérios técnicos atendidos e evidências registradas, docs coerentes, pendências explícitas e nenhuma funcionalidade final. Conclusão de bootstrap não conclui RQ-003 nem aprova design ou regras RPG.

## Evidência desta execução — 2026-10-26

- Base técnica main/9b83dcc; especificação spec/001-product-scope/feff6bd incorporada por squash sem commit. Conflitos documentais conciliados; registro original preservado em [BOOTSTRAP_RQ002_RECORD](../BOOTSTRAP_RQ002_RECORD.md). Main não foi alterada.
- Node 24.6.0, pnpm 12.15.0 e TypeScript 6.0.3. Instalação offline com --frozen-lockfile passou; nenhuma dependência nova ou mudança no lockfile.
- pnpm check: documentação, fronteiras AST, ESLint, tipos dos três workspaces relevantes, quatro testes web, 30 testes Node (28 de arquitetura + dois de guardas locais), build Vite e scan de bundle passaram.
- pnpm test:e2e: um smoke Chromium do shell técnico passou. Sem jornada, renderer ou baseline visual de produto.
- node scripts/test-edge-imports.mjs: imagem public.ecr.aws/supabase/edge-runtime:v1.77.8. Metadados Individualidades aceitos, outro sistema recusado, campo strength recusado no DTO Core. Sem rede, portas, secrets ou dados. Bundle e containers temporários removidos.
- Diagnóstico Edge: o bundle inicial falhou com Module not found usando mapeamentos absolutos; a flag import-map retornou aviso de não suportada. Configuração deno.json com caminhos relativos e diretório de trabalho explícito resolveu; esta é a configuração validada, não o caminho legado.
- Docker: 12 containers existentes retomados; os serviços com healthcheck ficaram saudáveis. Volumes preservados, nenhum reset, migration, seed ou regeneração de Database.
- DB/RLS, visual e Auth de produto: N/A por escopo. Prova Edge demonstra imports/validação de metadados, não deploy, acesso a dados ou compatibilidade de uma ficha funcional.

## Próximo recorte recomendado

Revisar esta integração técnica e o design Core REVIEW; fechar o subconjunto de decisões/gates de SPEC-004/006 necessário para tornar RQ-003 READY. Não iniciar autenticação final enquanto os gates de Google negativo/concorrência, UX de erro e adoção no schema final permanecerem abertos. Armazenamento específico de fichas e representação de versão continuam em DECISION-057/058.

## Revalidação — 2026-10-27

- `pnpm run ci` passou: documentação, checker AST, lint, typecheck, testes unitários, build e scan do bundle; smoke E2E Playwright passou (1/1).
- `pnpm test:edge` passou com `public.ecr.aws/supabase/edge-runtime:v1.77.8`: definição `individualidades` aceita, metadados inválidos e campo RPG no contrato Core rejeitados; execução sem rede e sem portas publicadas. Bundle/container temporários removidos.
- Esta revalidação não alterou dependências nem lockfile, schema, migrations ou `main`. O RQ permanece REVIEW até revisão; não houve commit, merge ou implementação de produto.
