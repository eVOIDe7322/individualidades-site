# Estratégia de testes

Adequação multi-RPG: RQ-004 verifica imports Core → systems proibidos e composição pública de metadados. Isolamento de biblioteca por criador/sistema e negação de TemplateVersion/conteúdo/snapshot incompatível permanecem critérios futuros. Sharing, revisão e sincronização respeitarão autorização central em todos os sistemas; ainda não há implementação dessas capacidades.

Status: bootstrap técnico executável; testes de produto continuam planejados. Critérios normativos e gates estão em [SPEC-018](spec/SPEC-018.md); este arquivo é a consulta operacional resumida. Stack aceita: Vitest, React Testing Library, Playwright (E2E + visual), pgTAP e integração de Edge Functions. Evidências novas estão no RQ-004; históricas de RQ-002 no registro de bootstrap.

Cada RQ registra cenários rastreáveis a critérios, regras/fontes, camada que prova a propriedade, ambiente, fixture e evidência da execução. N/A indica capacidade ainda não aplicável e cita o gate que a desbloqueia. Mocks de frontend não comprovam autorização/RLS; testes visuais só usam frames aprovados com viewport e fontes definidos. Não existe meta percentual universal de cobertura.

| Camada | O que provar | Evidência esperada |
| --- | --- | --- |
| Documentação | Links, IDs e cobertura declarada consistentes | pnpm check |
| domain | Regra pura aprovada, limites/arredondamento e não duplicação | Teste vinculado a BR/BOOK/CALC |
| contracts | Rejeitar payload inválido/forjado e compatibilidade de versões | Schemas compartilhados e casos negativos |
| React/RTL | Entrada vs resultado, foco, validação e rascunho | Testes por feature/comportamento |
| PostgreSQL/pgTAP | Constraints, transação, grants e RLS com identidades reais de teste | Matriz por entidade/papel/ação |
| Edge Functions | Autenticação/autorização, replay, quota, erro externo | Integração local com serviço pago simulado |
| E2E | Jornadas verticais e persistência real local | Playwright com seeds sintéticos |
| Visual | Comparação com design aprovado em viewport oficial | Baseline rastreada e diff revisado |
| Offline/concor­rência | Fila sobrevive fechar/reabrir; retry idempotente; conflito detectado | Duas sessões e desligamento de rede |

O workspace contém runtime React técnico, metadados Core/módulo e contratos mínimos. `pnpm check` valida docs, fronteiras AST, lint, tipos, unidade e build com scan do bundle. `test:e2e` verifica o shell; `test:edge` verifica imports no runtime real isolado. Isso não comprova autorização, persistência, mecânicas ou fidelidade visual de produto.

## Gates do bootstrap técnico

- Checkout limpo instala com lockfile congelado e versões fixadas.
- check:docs é documental; check agrega também verificações executáveis de runtime técnico.
- Typecheck/lint/build percorrem os workspaces; check:boundaries recusa imports proibidos e ciclos com casos negativos AST.
- Domain não inclui React/DOM/browser/Supabase; bundle web não contém service role, token administrativo ou chave paga.
- Supabase local inicia e reseta sem contato com produção; seed é sintético; teste não executa com project ref/URL de produção.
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

Admin, Owner A/B, Editor, Viewer, Unauthorized e Disabled; fichas ativa/trashed/multi-owner; oficial e privados A/B. Não criar fixtures de link/sessão enquanto a capacidade estiver fora do escopo (DECISION-017). Valores locais sintéticos, sem emails reais, tokens produtivos ou coleção completa do livro.
Relógio e dados fixos para retenção, autosave e screenshots. Isolar cenários e limpar somente LOCAL.
Não criar testes espelhando implementação ou cristalizando pendências. Um RQ indica testes aplicáveis e justifica N/A; CI completa deve falhar quando validação obrigatória estiver ausente.
