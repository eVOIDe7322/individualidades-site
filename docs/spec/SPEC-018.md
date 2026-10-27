# SPEC-018 — Estratégia de testes

Scope: CROSS-CUTTING. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

Testar fronteiras Core → systems proibidas, consistência de sistema/origem, isolamento de biblioteca e permissão equivalente em Sheet de qualquer sistema. Um segundo ID sintético pode ser usado só em teste de negação, sem implementar novo RPG. RQ-004 executa somente fronteiras técnicas e metadados; capacidades de produto continuam futuras.

Status: DRAFT geral — critérios do bootstrap registrados; suites completas de produto e CI continuam pendentes.

## Objetivo

Vincular regra, cenário, camada, ambiente e evidência para cada RQ. Não considerar plano como teste executado nem criar baseline visual por inferência.

## Estratégia por fase

### Validação documental

- check:docs valida referências locais, IDs, integridade do PDF e cobertura documentada; não valida semântica do livro, layout Penpot ou runtime. check agrega também os checks técnicos abaixo.
- Revisão semântica: amostragem por seção/página e comentários pertinentes, com limites de leitura declarados.
- DB/RLS e visual de produto: N/A até schema ou frame aprovado. Unidade e E2E técnicos existem no bootstrap.

### Bootstrap técnico

- Instalação reproduzível com pnpm install --frozen-lockfile em checkout limpo e Node/pnpm fixados.
- Lint, typecheck e build verificam todas as fronteiras dos workspaces e ausência de segredos no bundle.
- Teste de domínio comprova isolamento do pacote sem React, DOM, browser ou Supabase; contrato comprova Zod no runtime e resolução de imports compartilhados.
- Supabase local: provar inicialização/reset apenas local, execução idempotente de seed sintético e geração reprodutível de tipos quando schema declarado existir.
- Smoke E2E testa inicialização técnica da SPA apenas se houver shell; não representa jornada de produto nem aprovação visual.
- DB/RLS/pgTAP: N/A no bootstrap sem schema de produto. Não criar tabela apenas para fazer suite passar.
- Visual regression: N/A até SPEC-017 e frames de referência aprovados (DECISION-024).

Fechamento limitado para RQ-002: install, fronteiras, build, bundle, shell e Supabase local foram executados conforme seu registro histórico. RQ-004 acrescenta fronteiras AST Core/módulos, exports públicos, composição mínima e prova Edge isolada, com nova evidência própria. E2E é somente smoke técnico, sem jornada funcional. Não estender esse aceite a RLS, mecânicas ou visual de produto.

### RQ de produto

Cada RQ identifica testes de domínio, contrato, RTL, DB/RLS, Edge, E2E, visual, offline/concor­rência e justificativas N/A. Casos negativos de privacidade são obrigatórios sempre que a capacidade toca dados privados.

## Matriz por camada

| Camada | Prova | Evidência do RQ |
| --- | --- | --- |
| Documentação | Links/IDs/fontes e cobertura consistentes | saída de pnpm check |
| Domain/Vitest | Regra aprovada, limites, arredondamento e não duplicação | teste com BOOK/BR/CALC e exemplos aprovados |
| Contracts/Zod | payload válido aceito e payload inválido/forjado rejeitado | teste de schema e compatibilidade |
| React Testing Library | entrada vs resultado, foco, validação, rascunho e estado | teste por comportamento/feature |
| PostgreSQL/pgTAP | constraints, transação, grants e RLS com identidades reais sintéticas | matriz por entidade/papel/operação |
| Edge integration | autenticação/autorização, replay, quota e erro externo | ambiente LOCAL e serviço pago simulado |
| Playwright E2E | jornada vertical e persistência real local | seeds sintéticos isolados |
| Visual Playwright | fidelidade ao design aprovado no viewport indicado | screenshot de referência, versão e diff revisado |
| Offline/concorrência | fila durável, reabertura, idempotência e conflito | duas sessões/dispositivos simulados e estados de rede |

## Cenários de segurança reutilizáveis

- Usuário A acessa seu privado; B e anon não listam, leem, alteram ou excluem; owner_id/user_id forjados falham.
- Conta não allowlisted ou DISABLED com token ainda válido é bloqueada conforme política aprovada em DECISION-018.
- Viewer não altera; Editor não exclui; Owner tem somente poderes CHAR-002; Admin sem membership não obtém ownership automático.
- Snapshot da ficha permanece legível para membro sem abrir biblioteca privada original.
- Link expirado, revogado, senha incorreta e sessão inválida não liberam conteúdo.
- Sem dirty, nenhum autosave; edição durante save não se perde; replay não repete compra/gasto.
- Dois clientes na mesma revisão: alteração obsoleta recebe conflito, não sobrescreve silenciosamente.
- Template novo não atualiza ficha antiga; lixeira, expiração e exclusão auditada seguem políticas fechadas.
- API paga não é chamada sem autenticação, permissão, quota e rate limit válidos.

## Fixtures e ambiente

Fixtures planejadas: admin, Owner A/B, Editor, Viewer, Unauthorized, Disabled; fichas ACTIVE/TRASHED/multi-owner; conteúdo oficial, bibliotecas privadas A/B e links válidos/expirados. Valores sintéticos, sem emails reais, tokens produtivos ou catálogo integral.

Relógio e dados fixos para retenção, autosave e screenshots. Isolar cenários e limpar somente LOCAL. Produção nunca recebe reset, seed ou suite automatizada.

## Política de evidência e conclusão

- Cada cenário cita BR/SEC/BOOK/CALC, SPEC, RQ e camada.
- Cada comando é executável e falha de forma útil quando precondição faltar; não criar script placeholder que retorna sucesso.
- RQ registra saída, ambiente, versão de dependências e resultado; nenhum teste inexistente é anunciado como aprovado.
- Requisito visual precisa de frame/Node aprovado e viewport conhecido; sem “parecido”.
- Suite obrigatória ausente falha no CI; N/A é justificado por escopo e fonte.
- N/A não elimina a obrigação futura: registrar o gate e a SPEC/DECISION que o desbloqueia.
- CI pode separar verificações rápidas de pull request de suítes mais pesadas somente se isso não fizer validação obrigatória parecer opcional; o gate final do RQ executa todas as suítes aplicáveis.
- Evidências registram checkout/commit de base, alterações não commitadas, versões, ambiente e saída. Separar runtime técnico de funcionalidades de produto; não declarar cobertura destas por um smoke de bootstrap.

## Contrato de cada cenário

Todo cenário de aceite deve registrar:

- ID estável do cenário, RQ e critério de aceite;
- BR/SEC/BOOK/CALC e SPEC de origem, com página/Node quando aplicável;
- condição inicial, identidade/papel, ação, resultado observável e resultado proibido;
- camada que dá a prova principal e ambiente/fixture necessários;
- evidência produzida, comando executado e resultado; cenário planejado não é evidência de execução.

Um cenário pode ter cobertura complementar em mais de uma camada, mas deve declarar qual camada prova a propriedade. Testes de UI não substituem teste de política no banco; mock de autorização não prova RLS. Teste não deve codificar recomendação pendente nem inferir comportamento a partir da implementação.

## Critérios de qualidade e execução

- Priorizar comportamento e invariantes observáveis, inclusive limites e casos negativos derivados de regra aprovada; não fixar detalhes privados da implementação sem necessidade.
- Usar identidades, fixtures, relógio e resultados externos controlados. Testes de Edge não chamam serviços pagos reais; produção nunca é destino de testes, reset, seed ou migração de teste.
- Um teste de segurança deve falhar quando a política estiver ausente. Cobrir operações relevantes em cada papel, incluindo acesso direto ao banco/API, e não apenas elementos ocultos pela interface.
- Testes que alteram estado precisam isolar dados e limpar exclusivamente o ambiente local dedicado. Paralelismo só é permitido quando project IDs, portas, banco e fixtures não colidem.
- Retries não podem transformar falha intermitente em sucesso silencioso. Investigar e corrigir flakiness; registrar ambiente e causa de qualquer execução repetida.
- Não estabelecer percentual universal de cobertura como substituto de critérios. Toda regra executável aprovada precisa de cenários que distingam resultados válidos e inválidos pertinentes; limitações ficam explícitas no RQ.
- Atualização de snapshot visual exige referência Penpot aprovada e revisão explícita do diff. Nunca atualizar baseline automaticamente para fazer CI passar.

## Gates visuais

SPEC-017 permanece DRAFT. Visual regression de produto só é aplicável ao RQ quando design, estado, viewport, escala/densidade, carregamento de fonte e fixture estão aprovados e rastreados. Até lá, uma UI técnica de bootstrap pode ter smoke estrutural, mas não recebe critério de fidelidade nem screenshot de referência inferida. Mudanças visuais sem baseline aprovada devem ser descritas e revisadas manualmente no escopo do RQ, sem declarar pixel-perfect.

## Escopo e conclusão da fase atual

O repositório contém shell React técnico, domínio/contratos mínimos de metadados e checks executáveis. RQ-004 registra unidade, fronteiras AST, build/bundle, smoke E2E e prova Edge isolada. Não há schema/RLS, jornadas, renderer ou visual regression de produto. Check técnico não é aceite dessas capacidades.

SPEC-018 pode ser detalhada por RQ conforme cada camada passa a existir. Para fechar o documento para uma capacidade, o RQ deve indicar cenários, evidências, gates e justificativas N/A; não é necessário decidir cenários de domínio que dependem de regras ainda abertas.
