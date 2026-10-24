# SPEC-018 — Estratégia de testes

Status: DRAFT geral — critérios do bootstrap registrados; suites completas de produto e CI continuam pendentes.

## Objetivo

Vincular regra, cenário, camada, ambiente e evidência para cada RQ. Não considerar plano como teste executado nem criar baseline visual por inferência.

## Estratégia por fase

### Fase documental atual

- Executável hoje: pnpm check / check:docs. Valida referências locais, IDs, integridade do PDF e cobertura documentada; não valida semântica do livro, layout Penpot ou runtime.
- Revisão semântica: amostragem por seção/página e comentários pertinentes, com limites de leitura declarados.
- Unit/DB/E2E/visual: N/A enquanto não houver aplicação, domínio executável, schema ou frame aprovado.

### Bootstrap técnico

- Instalação reproduzível com pnpm install --frozen-lockfile em checkout limpo e Node/pnpm fixados.
- Lint, typecheck e build verificam todas as fronteiras dos workspaces e ausência de segredos no bundle.
- Teste de domínio comprova isolamento do pacote sem React, DOM, browser ou Supabase; contrato comprova Zod no runtime e resolução de imports compartilhados.
- Supabase local: provar inicialização/reset apenas local, execução idempotente de seed sintético e geração reprodutível de tipos quando schema declarado existir.
- Smoke E2E testa inicialização técnica da SPA apenas se houver shell; não representa jornada de produto nem aprovação visual.
- DB/RLS/pgTAP: N/A no bootstrap sem schema de produto. Não criar tabela apenas para fazer suite passar.
- Visual regression: N/A até SPEC-017 e frames de referência aprovados (DECISION-024).

Fechamento limitado para RQ-002: os critérios de install, fronteiras, build, bundle, shell e Supabase local acima são aplicáveis. Os caminhos/comandos exatos serão aceitos somente após implementação real e reprodução em checkout limpo; não presumir que scripts planejados já existem. E2E é somente smoke técnico, sem jornada funcional.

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
