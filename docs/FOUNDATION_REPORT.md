# Entrega inicial — Individualidades

Snapshot da entrega inicial em 2026-10-23: branch spec/000-foundation, RQ-001 inicialmente em REVIEW. O estado atualizado dos RQs fica em docs/rq/README.md.
Esta entrega é Specification + Architecture + Repository Bootstrap documental. Nenhuma ficha funcional, UI final, auth ou tabela de produto foi implementada; Penpot permanece sem alterações.

## Atualização — 2026-10-24

O bootstrap técnico foi implementado na branch `rq/002-technical-bootstrap` e validado separadamente: instalação congelada, `pnpm run ci` (documentação, fronteiras, lint, typecheck, unitários, build/scan e smoke E2E) e ciclo Supabase LOCAL passaram. O runner E2E agora gerencia Vite diretamente para evitar o processo pendurado do `webServer` Playwright no Windows. A integração do código ainda está pendente; este worktree continua sem runtime funcional.

O mapeamento inicial do livro avançou de 52 para 54 conceitos em 10 capítulos, sem alegar leitura semântica completa. Quatro recomendações existentes foram aplicadas como decisões explícitas em DECISION-018/019/022/034 e ligadas às regras/SPECs. A validação documental atual cobre 126 Markdown, 440 referências, 180 threads Penpot preservadas e PDF sem alteração. A sequência depois da integração é demonstrar os fluxos de acesso em Supabase LOCAL e então criar o RQ vertical de acesso; nenhuma ficha funcional está autorizada por esse avanço.

## Atualização — 2026-10-25

RQ-002 foi integrado em `main` no commit `9b83dcc`; `pnpm run ci` passou no worktree de integração Windows. O worktree desta especificação continua documental. Probes descartáveis, isolados do banco de produto, demonstraram parcialmente o gate de email/senha e o formato one-shot para primeiro admin; os resultados e limites estão em [SPEC-004](spec/SPEC-004.md). OAuth, verificação real de operador/projeto, recuperação/revogação administrativa e enforcement de sessão/estado em operações protegidas ainda impedem que EPIC-ACCESS tenha um RQ READY. Nenhuma implementação de autenticação ou schema de produto foi criada.

## 1. Current State

Na auditoria havia somente .git sem commits e references/Individualidades.pdf. Node v24.6.0 e pnpm 12.15.0 estavam disponíveis; Supabase CLI/Docker presentes, sem validação de serviços. O AGENTS do diretório pai descreve o livro editorial e foi especializado por instruções locais de aplicativo.
Nada foi removido. O PDF foi preservado byte a byte. [Auditoria](WORKSPACE_AUDIT.md).

## 2. Decisions Applied

Registradas 17 ADRs aceitas por fonte explícita: AI First, monorepo, React/Vite, Supabase, pnpm, frontend por feature, domínio puro, Zod compartilhado, banco declarativo, conteúdo privado, snapshots de conteúdo, templates versionados, allowlist, autosave/offline, visual regression, /admin inicialmente na SPA e autoridades de fontes/comentários.
Regras de produto têm IDs; controles técnicos adicionais são propostas identificadas. Sem inventar política de owner, link anônimo, conflito de edição, fórmula ou hosting. [ADRs](adr/README.md), [Business Rules](BUSINESS_RULES.md).

## 3. Repository Structure

```text
AGENTS.md README.md package.json pnpm-workspace.yaml pnpm-lock.yaml
.env.example .gitignore
apps/web/
  AGENTS.md README.md
  src/{app,routes,features,shared}/README.md
packages/{domain,contracts,database-types}/README.md
supabase/
  AGENTS.md README.md seed.sql
  {schemas,migrations,functions,tests}/README.md
tests/e2e/README.md
docs/
  documentos de produto/domínio/permissões/segurança/arquitetura/design/testes
  WORKSPACE_AUDIT.md BOOTSTRAP_PLAN.md SOURCES.md
  PENPOT_NOTES.md CALCULATIONS.md OPEN_DECISIONS.md ROADMAP.md
  adr/ spec/ rq/ book/ sources/
scripts/
  check-docs.mjs trace-penpot.mjs extract-book.py README.md
references/Individualidades.pdf
```

Runtime packages, tsconfig/ESLint/Vite/Playwright e config.toml serão criados no bootstrap técnico proposto, com versões verificadas e validações reais. Não existem arquivos de runtime fictícios para parecer que o app já funciona.
Essa estrutura reduz descoberta: cada responsabilidade tem destino, fonte e gate; slots não fingem implementação.

## 4. Files Created/Changed

- 3 AGENTS: raiz, frontend e backend; workflow, dependências, Git, comandos e DoD.
- Documentos temáticos solicitados, além de DATA_MODEL, DESIGN_SYSTEM, UX_FLOWS, CALCULATIONS e fontes/auditoria/plano.
- 17 ADRs e índice; 19 fichas SPEC + roadmap; template RQ-000 e RQ-001 documental.
- Mapa do livro com metodologia, sumário e 52 conceitos; evidência JSON de outline/inventário.
- 180 registros de comentários com originais, IDs de board, feature, BR, SPEC e épico para futuro RQ; capturas JSON de comentários e inventário Penpot.
- Manifest/lockfile/workspace mínimos, sem dependências da aplicação; scripts de verificação/extração e diretórios de responsabilidade.
- Somente arquivos novos nesta entrega; PDF não alterado. Sem commit/push/PR/deploy.

## 5. Domain Mapping Status

52 conceitos iniciais nos 10 capítulos; identidade/acesso, ficha como arquivo colaborativo, personagem RPG, conteúdo/snapshots, templates, compartilhamento, histórico e sincronização separados.
Persistência é provável/conceitual, não tabelas definitivas. Recursos PV/PE/PI/PT/XP/Potencial/Espaços e versões são distintos. [DOMAIN_MODEL](DOMAIN_MODEL.md), [CONTENT_MODEL](CONTENT_MODEL.md), [inventário](book/INVENTORY.md).
Nenhuma função mecânica foi escrita.

## 6. Penpot Mapping Status

MCP confirmou arquivo “Novo arquivo 2”, ID db879e1e-2a0e-810a-8008-d4337802dd47 e página “04 — Experiments”, ID ebd0af5f-910d-80f4-8008-d45c69a7c160.
7 páginas inventariadas; 72 boards de topo em Experiments. Capturadas 180 conversas (180 mensagens, 5 resolvidas), associadas a 52 boards. Conteúdos históricos retirados são preservados sem reimplementação.
O método de comentários retornou 180 ao consultar cada objeto de página; isso não prova cobertura independente das demais páginas. Anomalia registrada em DECISION-032.
O export editorial externo corresponde exatamente aos 180 textos do MCP e fornece targetShapeIds preservados nas notas. A consulta final de existência desses alvos encontrou a aba suspensa, portanto a associação complementar não é apresentada como validação live dos controles.
Ficha está em Review/Experiments; Approved Pages não contém boards. Sem aprovação presumida, extração completa de tokens, breakpoints ou screenshots oficiais. [PENPOT_NOTES](PENPOT_NOTES.md), [DESIGN_SYSTEM](DESIGN_SYSTEM.md).

## 7. Book Mapping Status

PDF com 152 páginas; outline com 159 entradas, incluindo bookmark vazio preservado como evidência. Sumário visual das páginas PDF 2–3 conferido.
Extração técnica por página concluída, leitura semântica **parcial** descrita por capítulo. Não foi transcrito ou populado o catálogo inteiro.
SHA-256: f43417074489ca753db471db6bac4d24d760376f524ed8ba5f65cd9acb199530.
21 cálculos receberam ficha inicial com indicação explícita do design, entradas/saídas/atualização/arredondamento/casos/testes planejados; nenhum está declarado pronto para código.
[Continuidade do livro](book/README.md), [CALCULATIONS](CALCULATIONS.md). Livro do Mestre não localizado. Guia e JSON das 24 Modificações foram encontrados em ../RQs; integridade registrada e snapshot de referência preservado sem torná-lo seed/catálogo aprovado.

## 8. Open Decisions

33 DECISION-REQUIRED com pergunta, contexto, importância, gate, opções, recomendação não vinculante e status. Incluem:
owners/último owner; poderes do editor; lixeira/links; migração de template; conflitos/filas; snapshots; hosting; admin futuro; quota/auditoria; export/import; responsividade/viewports; acesso anônimo vs allowlist; provisionamento/primeiro admin; remoção de conta; conteúdo oficial; sessão de link; aprovação visual; validação das fontes externas encontradas e Livro do Mestre ausente.
Conciliações concretas: Objetivo exigido pelo livro mas retirado do design; Ataque/CD por Técnica vs leitura compartilhada; etapa de arredondamento; automáticos de Básicas/Estilo.
[OPEN_DECISIONS](OPEN_DECISIONS.md). Pendências bloqueiam somente capacidade afetada.

## 9. SPEC Roadmap

19 SPECs DRAFT, cada uma com objetivo, entradas, saídas, dependências e critério de conclusão. Ordem recomendada:
escopo → glossário + lote inicial do livro → domínio → contas/fichas/templates → permissões → compartilhamento/conteúdo → versionamento/offline/segurança → dados → fronteiras API.
Design e testes amadurecem junto às capacidades; deployment fecha reprodução e produção. Nenhuma das 19 SPECs foi falsamente marcada concluída por existir um arquivo.
[Roadmap SPEC](spec/README.md), [épicos prováveis](ROADMAP.md).

## 10. Proposed Next Step

Continuar a fechar os gates de SPEC-004 em Supabase LOCAL, com credenciais sintéticas e isolando probes do banco de produto: OAuth, identidade/projeto/ator do operador, recuperação/revogação e validação de sessão/estado sob acesso protegido. Atualizar evidências e limites em SPEC-004 e ROADMAP; só então preparar o RQ vertical de acesso conforme o recorte fechado em SPEC-004/006/014.
Uma primeira capacidade funcional só avança com suas regras, permissões, comentários e gates visuais fechados.

## 11. Risks / Technical Debt

- Biblioteca de regras ainda parcialmente lida e dados oficiais não extraídos integralmente.
- Design da ficha ainda em Review; tokens, assets, responsividade e aprovação pendentes.
- Política de compartilhamento e contas tem decisões que impactam segurança; RLS não implementada.
- Cookies de sessão de link dependem dos domínios/hosting; evitar escolher armazenamento por conveniência.
- Protocolo offline/conflitos é proposta, não política final.
- Associação de comentários é triagem inicial e deve ser relida no MCP antes de cada implementação.
- Ambiente técnico ainda não reproduz app/DB. Somente check documental está disponível; sem dívida funcional disfarçada por stubs.
- Lockfile inclui o gerenciador pnpm fixado, sem bibliotecas de runtime. Dependências Python foram usadas apenas em tmp ignorado para leitura.

## 12. Validation Performed

- node scripts/check-docs.mjs e pnpm check: links locais, definições/IDs, documentos obrigatórios, SPECs, cobertura dos dez capítulos, presença dos originais Penpot e IDs dos boards, hash do PDF.
- node --check dos scripts JavaScript e compilação sintática Python sem gerar arquivos de produto.
- Validação negativa temporária confirmou rejeição de referência local quebrada e ID de segurança inexistente; fixture removida depois.
- Varredura dos arquivos novos para whitespace; tmp e dependências temporárias ignorados pelo Git.
- Lockfile gerado pelo pnpm, sem edição manual; verificação offline congelada passou com --lockfile-only. Isso valida o lockfile documental, não instalação/build de uma aplicação ainda inexistente.
- Inspeção visual do sumário PDF 2–3 e revisão semântica inicial de fontes.
- Typecheck/lint da aplicação, unit/DB/RLS/Edge/E2E/visual: **N/A nesta entrega documental**, sem aplicação ou políticas implementadas.
Validação estrutural não substitui aprovação de produto/design nem revisão completa da mecânica.
