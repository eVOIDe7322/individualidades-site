# Arquitetura

Direção aprovada: Core Platform + módulos RPG no mesmo monorepo, conforme [ADR-018](adr/ADR-018-multi-rpg-platform-architecture.md). Separação de código e domínio, sem runtime de plugins ou engine universal.

Stack aceita preservada: React 19, TypeScript strict, Vite, React Router, TanStack Query, Zod, Radix Primitives, CSS Modules/CSS Variables, supabase-js, Node 24 e pnpm Workspaces. Backend Supabase; RPC/Edge conforme necessidade demonstrada. Versões operacionais devem ser verificadas no bootstrap.

## Responsabilidades e direção

| Área | Responsabilidade / imports permitidos |
| --- | --- |
| packages/domain/src/core | User/Access/RpgSystem/Sheet/Template/membership/sharing/history/trash/content; TypeScript puro; nunca importa systems |
| packages/domain/src/systems/individualidades | Regras/validações/cálculos aprovados; importa APIs públicas de core; sem React/DOM/browser/Supabase |
| packages/contracts/src/core | Comandos e envelopes genéricos validados com Zod; sem campos de RPG |
| packages/contracts/src/systems/individualidades | Payloads/comandos específicos; pode consumir Core e domínio público, sem ciclos |
| packages/database-types | Somente saída gerada do banco; sem tipos editados à mão |
| apps/web/src/app | Providers, router e composição estática do registry de sistemas/renderers |
| apps/web/src/features | authentication, dashboard, sheets, templates, sharing, permissions, history, trash, library, settings, admin |
| apps/web/src/features/systems/individualidades | sheet, equipment, techniques, talents, quirks, progression; UI e queries/mutations específicas |
| apps/web/src/shared/ui | Componentes comprovadamente genéricos; não recebe editores de Técnica/Talento |
| supabase/functions | Operações servidor e composição de validadores compatíveis com runtime; Auth/autorização central antes da operação |
| supabase/schemas e migrations | Estado declarativo e histórico, somente após RQ fechar dados/permissões |

Domain não importa contracts como transporte. Features consomem APIs públicas index.ts, sem imports internos ou ciclos. Features genéricas não importam um módulo RPG diretamente para determinar comportamento: a composição da aplicação conecta os pontos necessários. Não criar package por RPG, apps/api, SDK ou dezenas de diretórios vazios.

## Registry e renderização

Contrato conceitual mínimo: RpgSystemDefinition com id/name. React, layout e execução de fórmulas não entram nele. Sheet.system_id resolve, na composição web, o renderer compilado apropriado. As opções disponíveis podem ser listadas pelo dashboard; filtro Todos/sistema opera sobre metadados genéricos. Templates e biblioteca usam contexto de sistema; Admin agrupa templates/versões/conteúdo oficial por sistema, mantendo usuários/allowlist globais.

Servidor resolve sistema e versão a partir da Sheet/Template persistidos e seleciona validação específica antes da escrita. system_id informado pelo browser não concede acesso nem permite trocar o sistema de uma ficha. Sistema/versão sem suporte tem resposta explícita; nunca renderizar ou validar por Individualidades como fallback. Política de retirada/compatibilidade aguarda DECISION-058/059.

## Salvamento e fronteiras confiáveis

Draft local → validação específica do módulo → comando com sheet_id/revisão esperada → autorização central server-side → resolução/validação específica no servidor → persistência atômica de estado/autoria/revisão → resposta e atualização do cache.

Core mantém dirty state, autosave, fila IndexedDB, identidade, ordem, revisão e conflitos. Não interpreta atributo ou pagamento de PT. Um comando pendente mantém sistema/versão necessários para validar sua compatibilidade; envelope final e política de migração/retry ainda dependem de SPEC-013/016. Alteração não conhecida não pode ser descartada silenciosamente. TanStack Query não substitui formulário local ou fila durável.

Data API serve operações simples com grants/RLS; RPC serve transações/dados; Edge serve secrets/serviços externos e fronteiras definidas pelo RQ. Payload de RPG exige validação confiável mesmo quando o cliente já validou. Não assumir que uma função TypeScript do domínio é executável em SQL; SPEC-016 deve fechar a estratégia de escrita e validação no runtime escolhido.

## Estrutura alvo

Ver árvore detalhada e transição em [relatório](MULTI_RPG_ADAPTATION.md) e [prompt de bootstrap](BOOTSTRAP_AI_FIRST_PROMPT.md). docs/core e docs/systems/individualidades organizam fontes por responsabilidade; documentos transversais/IDs SPEC/RQ/ADR mantêm caminhos. references/Individualidades.pdf e docs/book ficam preservados por rastreabilidade, semanticamente pertencentes ao módulo.

## Estado e limites

RQ-004 reúne a base técnica RQ-002 e a especificação multi-RPG em branch própria. O runtime contém somente shell técnico, contrato Core de metadados e módulo Individualidades id/name. Exports explícitos e checker AST verificam direção de imports, inclusive reexports e ciclos; a composição web usa APIs públicas. Não há renderer, persistência de ficha ou armazenamento físico escolhido. Sem microserviços, microfrontends, event bus, service mesh, DSL, builder, editor visual ou marketplace. Evidências e limites estão no RQ-004.
