# Registro de fontes

Captura inicial: 2026-10-23. O pedido de produto de 66 seções e o adendo “PENPOT COMMENTS” são a origem normativa das decisões aceitas; referências “Produto §N” nos documentos apontam para suas seções. BUSINESS_RULES consolida os requisitos sem transformar recomendações em decisões aceitas.

| Fonte | Identificador / integridade | Cobertura |
| --- | --- | --- |
| Livro | references/Individualidades.pdf; 152 páginas; SHA-256 f43417074489ca753db471db6bac4d24d760376f524ed8ba5f65cd9acb199530 | Sumário completo e leitura inicial selecionada; sem catálogo integral validado |
| Penpot | arquivo db879e1e-2a0e-810a-8008-d4337802dd47, “Novo arquivo 2” | Inventário das 7 páginas; comentários da página de Experiments |
| Página consultada | ebd0af5f-910d-80f4-8008-d45c69a7c160, “04 — Experiments” | 180 conversas capturadas, incluindo resolvidas |
| Produto | Contexto fornecido pelo usuário nesta tarefa | Regras aprovadas em BUSINESS_RULES; detalhes em docs temáticos |
| AGENTS pai | ../AGENTS.md | Direção editorial existente; instruções locais especializam o aplicativo |
| ADRs | docs/adr/ | Aceitas somente quando decisão já explícita no contexto |

[Penpot](https://design.penpot.app/#/workspace?team-id=8af72ccb-2daf-802c-8008-d373475639b9&file-id=db879e1e-2a0e-810a-8008-d4337802dd47&page-id=ebd0af5f-910d-80f4-8008-d45c69a7c160&layout=layers).

## Como citar e atualizar

Referências complementares encontradas no diretório pai: DESIGN_SYSTEM.md, ART_DIRECTION.md, PENPOT_WORKFLOW.md e RQs da ficha, incluindo guia de desenvolvimento e JSON de Modificações. Caminhos de origem e hashes em [registro externo](sources/external-design-register.json). O guia confirma 180 notas em 52 pranchas e cinco históricos. Uma cópia JSON normalizada das 24 referências de Modificações está [preservada como evidência](sources/penpot-modification-reference-2026-10-23.json), não como seed ou catálogo aprovado. Não é necessário possuir o diretório pai para rodar o check. Materiais editoriais não substituem produto/livro/Penpot nas respectivas responsabilidades; ainda validar cada entrada na edição utilizada.

O export editorial de comentários foi comparado com o MCP: os 180 textos correspondem exatamente. Seus targetShapeIds estão em [evidência de alvos](sources/penpot-comment-targets-2026-10-23.json), com hash da origem. Eles enriquecem o vínculo além do board; existência atual desses alvos ainda deve ser conferida no MCP antes de implementar. A tentativa final dessa consulta encontrou a aba suspensa; não foi alegada validação live dos 180 alvos.

Livro: página **física PDF 1-based**, seção e hash da edição. O rodapé observado não possui número impresso; não assumir offset de paginação. Não reaproveitar referências de outra edição sem comparar hash.
Penpot: arquivo + página + board ID + seqNumber da conversa + data/texto do comentário. ID local PENPOT-NNN corresponde à sequência da conversa nessa página/arquivo. Novas respostas não ganham novo ID da conversa; registrar data e histórico.
Capturas JSON em sources são evidências datadas, não substituem fonte viva. Antes de implementar, reler threads pertinentes e registrar diferenças. Não sobrescrever história nem inferir aprovação por “resolved” ou nome do frame.

## Documentação técnica consultada

- [Schema declarativo Supabase](https://supabase.com/docs/guides/local-development/declarative-database-schemas): fonte do fluxo declarativo; engine/CLI deverão ser confirmados no bootstrap.
- [Before User Created Hook](https://supabase.com/docs/guides/auth/auth-hooks/before-user-created-hook): candidato server-side para negar criação; não cobre sozinho contas existentes.
- [Convites de usuários](https://supabase.com/docs/guides/auth/users#inviting-users), [Identity Linking](https://supabase.com/docs/guides/auth/auth-identity-linking) e [User sessions](https://supabase.com/docs/guides/auth/sessions): consultados em 2026-10-24 para DECISION-018; convites são ação admin, associação de identidade usa email verificado e JWT emitido não é invalidado imediatamente ao revogar sessão.
- [Security](https://supabase.com/docs/guides/security), [User management](https://supabase.com/docs/guides/auth/managing-user-data), [Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security) e [Data API security](https://supabase.com/docs/guides/api/securing-your-api): consultados em 2026-10-24 para SPEC-014; não foi consultado nem alterado projeto Supabase remoto.
- [Changelog Supabase](https://supabase.com/changelog): o endpoint Markdown retornou formato não suportado na consulta; revisão de mudanças relevantes permanece obrigatória antes de implementação.

Nenhum projeto Supabase remoto foi consultado ou modificado. RQ-002 confirmou o CLI local, selecionou pg-delta e validou o stack local vazio; nenhuma alteração remota ou schema de produto foi criado.

## Referências técnicas do bootstrap (2026-10-24)

- [Node.js releases](https://nodejs.org/en/blog/release) e [pnpm installation/compatibility](https://pnpm.io/installation): Node 24 LTS e suporte pnpm 12.
- [React versions](https://react.dev/versions), [Vite guide](https://vite.dev/guide/) e [TanStack Query installation](https://tanstack.com/query/latest/docs/framework/react/installation): compatibilidade e fluxo da stack web.
- [Supabase CLI releases](https://github.com/supabase/cli/releases), [config reference](https://supabase.com/docs/guides/local-development/cli/config), [local workflow](https://supabase.com/docs/guides/local-development/cli-workflows) e [declarative schemas](https://supabase.com/docs/guides/local-development/declarative-database-schemas): CLI 2.122.0, execução local e engine pg-delta.
- Versões exatas das dependências ficam em package.json por workspace e pnpm-lock.yaml; foram consultadas no registry em 2026-10-24. Node.js 24.22.1 LTS é a release corrente consultada; o projeto aceita a linha Node 24, sem fixar patch local.
