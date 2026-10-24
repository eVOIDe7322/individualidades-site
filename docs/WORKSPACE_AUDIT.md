# Auditoria do workspace — 2026-10-23

## Estado encontrado antes desta entrega

- Pasta: E:/livros/Individualidades/Desenvolvimento/individualidades-site.
- Arquivo de projeto único: references/Individualidades.pdf (152 páginas).
- .git inicializado, sem commits, branch master, PDF não rastreado.
- Sem manifests, lockfile, código, testes, CI, remotes inspecionados ou credenciais lidas.
- ../AGENTS.md existe e trata do design editorial do livro; não é a arquitetura da SPA.
- Busca complementar no diretório pai encontrou DESIGN_SYSTEM/ART_DIRECTION/PENPOT_WORKFLOW e RQs da ficha; não havia código desses materiais dentro do monorepo. Registro de integridade em docs/sources/external-design-register.json.
- Ferramentas observadas: Node v24.6.0, pnpm 12.15.0; executáveis Supabase CLI e Docker presentes. Presença não comprova serviço local disponível.
- Alias python do Windows indisponível; Python 3.13.5 localizado no runtime uv. Extração usou dependências temporárias isoladas em tmp, ignoradas pelo Git.

## Conflitos e preservação

Preservar PDF byte a byte e metadados Git. Nenhum código legado exige migração e nada precisa ser removido.
Especializar instruções locais para aplicativo; registrar precedência de produto e não importar referências editoriais inexistentes como bloqueio.
main ainda não existe: não renomear a branch de trabalho para main nem criar commit sem solicitação. A tarefa está em spec/000-foundation. Estabelecer main estável e proteção no primeiro fluxo de integração.

## Criado nesta fase / próxima fase

Esta entrega cria documentação populada, ADRs, AGENTS em camadas, evidências Penpot, índice do livro, roadmap, RQ template, slots de diretório e validador documental.
O bootstrap técnico criará manifests dos packages, Vite/React, strict TS, ESLint/import boundaries, Vitest/RTL, Playwright, Supabase local/config, seed seguro, geração de tipos e CI conforme BOOTSTRAP_PLAN. Não remover arquivos por antecipação.
