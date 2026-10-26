# Estratégia de testes

Adequação multi-RPG: verificar imports Core → systems proibidos, composição pública dos módulos, isolamento de biblioteca por criador/sistema e negação de TemplateVersion/conteúdo/snapshot de sistema diferente da Sheet. Sharing, revisão e sincronização devem respeitar autorização central em todos os sistemas. Estes são critérios futuros; não há suíte multi-RPG executada nesta adaptação documental.

Status: plano; só check documental existe. Critérios normativos e gates estão em [SPEC-018](spec/SPEC-018.md); este arquivo é a consulta operacional resumida. Stack aceita: Vitest, React Testing Library, Playwright (E2E + visual), pgTAP e integração de Edge Functions. Não confundir planos com suítes executadas.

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

O estado do workspace nesta fase é documental: não há runtime React/domínio/schema de produto nem suites de aplicação. O `pnpm check` atual valida documentação; sua aprovação não deve ser descrita como aprovação de testes de runtime.

## Gates do bootstrap técnico

- Checkout limpo instala com lockfile congelado e versões fixadas.
- pnpm check continua descrito corretamente como verificador documental até runtime checks existirem.
- Typecheck/lint/build futuros percorrem os workspaces e falham em import proibido ou erro de fronteira.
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

Admin, Owner A/B, Editor, Viewer, Unauthorized e Disabled; fichas ativa/trashed/multi-owner; oficial e privados A/B; link protegido/expirado. Valores locais sintéticos, sem emails reais, tokens produtivos ou coleção completa do livro.
Relógio e dados fixos para retenção, autosave e screenshots. Isolar cenários e limpar somente LOCAL.
Não criar testes espelhando implementação ou cristalizando pendências. Um RQ indica testes aplicáveis e justifica N/A; CI completa deve falhar quando validação obrigatória estiver ausente.
