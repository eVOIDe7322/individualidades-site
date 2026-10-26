# Arquitetura

Stack aceita: React 19, TypeScript strict, Vite, React Router, TanStack Query, Zod, Radix Primitives, CSS Modules/CSS Variables e supabase-js. Node 24, pnpm Workspaces. Backend Supabase (PostgreSQL/Auth/Data API/RLS, RPC e Edge Functions quando apropriado). Realtime somente quando necessário.

## Responsabilidades e dependências

| Área | Responsabilidade | Dependências permitidas |
| --- | --- | --- |
| apps/web/src/app | composição, providers e roteador | features e shared |
| routes | composição de jornadas | APIs públicas de features |
| features/<nome> | capacidade vertical e seus componentes/queries/mutations/model/tests | shared, packages, APIs públicas necessárias |
| shared/ui | UI genérica seguindo Penpot | Radix, CSS e utilitários genéricos |
| packages/domain | regras puras aprovadas e funções determinísticas | TypeScript; sem DOM, React, Supabase |
| packages/contracts | comandos, respostas, DTOs e validações compartilhadas | Zod; domain quando necessário, sem ciclo |
| packages/database-types | representação gerada do banco | saída do gerador, sem lógica |
| supabase | estado declarativo, migrations, RLS, RPC, operações privilegiadas | contracts/domain compatíveis com runtime |

domain não usa contracts como transporte. Frontend não importa código server-side. Queries/mutations da feature isolam acesso a dados; não criar services globais ou um repositório genérico antes de haver necessidade.
Formulários compartilham editor base entre official/custom/character instance; contexto define destino e autorização, sem triplicar UI. /admin permanece em apps/web com composição isolada (ADR-016).

## Fluxos de dados propostos, não implementados

Edição local → validação compartilhada → comando com revisão esperada → autorização no servidor → operação atômica → nova revisão + autoria → resposta → invalidar/atualizar cache.
TanStack Query gere estado remoto; estado de formulário/rascunho é local. Cache de query não substitui fila durável.
Fila offline persistida em IndexedDB: sequência por ficha, identidade do autor, baseRevision e identificador idempotente. Esses campos são proposta técnica da SPEC-013; conflitos não são sobrescritos.
Operações simples autorizadas podem usar Data API + RLS. Operações compostas/revisionadas precisam de transação/RPC. Secrets, senha de link e APIs pagas usam Edge Functions. Fronteira HTTP/cookie do link exige prova antes de implementação.

Seleção de fronteira e controles estão detalhados em [SPEC-016](spec/SPEC-016.md): Data API para CRUD simples com grants+RLS; RPC para operações transacionais/dados; Edge Functions para secrets/serviços externos ou operações server-side que as SPECs definam. Isto é guia de escolha, não catálogo de endpoints. Contratos são fechados por RQ em `packages/contracts`; autorização não se move para client Zod.

## Runtimes

Frontend SPA estática portável. Edge Functions usam o runtime do Supabase, distinto do Node das ferramentas; confirmar imports compartilhados e versão no bootstrap. Não assumir resolução de workspace do browser nas funções.
Schemas SQL por domínio somente após DOMAIN_MODEL, PERMISSIONS e VERSIONING fechados. Sem apps/api, microfrontends, task runner extra ou abstrações especulativas.

## Estado atual

A árvore é documental com slots de responsabilidade. Sem runtime dependencies, Vite, build, lint/typecheck ou supabase/config.toml ativo. BOOTSTRAP_PLAN define como introduzir tudo com versões fixadas e lockfile revisado. Essa separação evita que boilerplate incompleto pareça produto validado.
