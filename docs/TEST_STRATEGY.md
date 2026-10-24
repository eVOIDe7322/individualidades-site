# Estratégia de testes

Status: plano geral; bootstrap técnico validado. Vitest + React Testing Library executam 1 teste unitário técnico; Playwright executa 1 smoke técnico. Nenhum teste de regra RPG, banco/RLS, integração Edge ou regressão visual foi criado.

| Camada | O que provar | Evidência esperada |
| --- | --- | --- |
| Documentação | Links, IDs e cobertura declarada consistentes | pnpm check:docs |
| domain | Regra pura aprovada, limites/arredondamento e não duplicação | Teste vinculado a BR/BOOK/CALC |
| contracts | Rejeitar payload inválido/forjado e compatibilidade de versões | Schemas compartilhados e casos negativos |
| React/RTL | Entrada vs resultado, foco, validação e rascunho | Testes por feature/comportamento |
| PostgreSQL/pgTAP | Constraints, transação, grants e RLS com identidades reais de teste | Matriz por entidade/papel/ação |
| Edge Functions | Autenticação/autorização, replay, quota, erro externo | Integração local com serviço pago simulado |
| E2E | Jornadas verticais e persistência real local | Playwright com seeds sintéticos |
| Visual | Comparação com design aprovado em viewport oficial | Baseline rastreada e diff revisado |
| Offline/concor­rência | Fila sobrevive fechar/reabrir; retry idempotente; conflito detectado | Duas sessões e desligamento de rede |

## Evidências do bootstrap técnico (RQ-002)

- Checkout instala com lockfile congelado e versões fixadas.
- `pnpm check` conclui check documental, fronteiras de import, lint, typecheck, teste unitário e build.
- `pnpm test:e2e` passa com Chromium e testa somente o shell placeholder.
- `pnpm run ci` executa `check` e E2E; `pnpm ci` é o alias nativo do pnpm para instalação congelada.
- Domain não inclui React/DOM/browser/Supabase; bundle web não contém service role, token administrativo ou chave paga.
- Supabase local inicia, reseta, gera tipos e encerra sem contato com produção; seed está vazio/comentado; wrapper exige project ID local, ausência de vínculo e API URL loopback.
- Sem schema de produto, pgTAP/RLS de produto são N/A; não inventar tabela para produzir teste artificial.
- Sem frames aprovados e viewport definidos, visual regression de produto é N/A; não usar screenshot inferido como baseline.

## Casos obrigatórios antes de liberar capacidades

- A lê/edita/exclui seu privado; B e anon não leem/listam/alteram/excluem; owner_id forjado também falha.
- Owner A/B, Editor e Viewer: conteúdo vs exclusão e membership conforme matriz fechada.
- Conta desabilitada/não allowlisted com sessão existente é bloqueada no servidor.
- Snapshot da ficha permanece legível para membro sem abrir biblioteca original.
- Link expirado/revogado/senha incorreta/sessão revogada não acessa dados.
- Autosave sem dirty não envia; edição durante saving não se perde; replay não repete gasto/compra.
- Dois clientes com mesma baseRevision: um confirma, outro recebe conflito.
- Template novo não altera ficha antiga; trash/expiração/exclusão têm auditoria.
- API paga nunca é chamada sem autenticação, permissão e limite válidos.

## Fixtures e seeds planejados

Admin, Owner A/B, Editor, Viewer, Unauthorized e Disabled; fichas ativa/trashed/multi-owner; oficial e privados A/B; link protegido/expirado. Valores locais sintéticos, sem emails reais, tokens produtivos ou coleção completa do livro.
Relógio e dados fixos para retenção, autosave e screenshots. Isolar cenários e limpar somente LOCAL.
Não criar testes espelhando implementação ou cristalizando pendências. Um RQ indica testes aplicáveis e justifica N/A; CI completa deve falhar quando validação obrigatória estiver ausente.
