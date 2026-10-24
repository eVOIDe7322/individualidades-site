# Frontend — instruções

Leia ../../AGENTS.md e o RQ, BRs, ADRs, comentários/frames relevantes antes de modificar código.
React 19 + TypeScript strict + Vite. React Router para composição de rotas; TanStack Query para estado remoto; Zod para validação. CSS Modules + CSS Variables; Radix Primitives para comportamento, visual próprio Penpot.

## Organização

src/app compõe providers/router; src/routes compõe jornadas; src/features/<feature> contém components/queries/mutations/model/tests/index.ts conforme necessário; src/shared/ui guarda somente UI realmente genérica.
Feature importa API pública index.ts de outra feature, sem acessar internals ou criar ciclos. Código específico não vai para utils/services/hooks globais.
Admin em /admin com feature própria e guardas server-side; guard de rota só melhora UX. Extrair app futuramente não deve exigir reescrever domínio/editores.

## Estado e dados

TanStack Query não substitui formulário local ou fila IndexedDB. Separar draft, dados confirmados e comando pendente. Não limpar dirty de edições feitas após request. Não calcular fórmulas fora de domain.
Supabase client usa apenas chave publicável; VITE_* é público. Nenhum secret/Service Role/API paga no browser.
Não duplicar DTOs compartilhados; contracts usa Zod; database-types é gerado. Não tratar tipos TypeScript como autorização.

## Visual e teste

Ler comentários antes de implementar cada frame. Registrar file/page/node e estado aprovado; não inferir fluxo ou responsividade. Valores de exemplo não viram regras. Só automatizar CALC explícito validado com livro.
Respeitar foco, teclado, nomes acessíveis e estados de erro/leitura. Reutilizar editores entre oficial/privado/instância, com operação/contexto autorizado separado.
RTL para comportamento; Playwright E2E e visual nos estados aprovados. “Parece parecido” não é aceite. Sem baseline inventada.
Não criar UI final no bootstrap técnico. O shell atual é apenas um placeholder para smoke tests; não é baseline de design nem tela aprovada.
