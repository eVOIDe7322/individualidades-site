# SPEC-018 — Estratégia de testes

Status: DRAFT geral — RQ-002 de bootstrap técnico validado; suites completas de produto e CI continuam pendentes.

## Objetivo

Vincular regra, cenário, camada, ambiente e evidência para cada RQ. Não considerar plano como teste executado nem criar baseline visual por inferência.

## Estratégia por fase

### Entregável documental RQ-001

- `pnpm check:docs` valida referências locais, IDs, integridade do PDF e cobertura documentada; não valida semântica do livro, layout Penpot ou runtime.
- Revisão semântica: amostragem por seção/página e comentários pertinentes, com limites de leitura declarados.
- Unit/DB/E2E/visual eram N/A no escopo de RQ-001, antes do shell técnico de RQ-002.

### Bootstrap técnico

- Instalação com `pnpm install --frozen-lockfile`; Node 24 e pnpm 12.15.0 fixados.
- `pnpm check` passa documentação, fronteiras, lint, typecheck, teste unitário, build e verificação de bundle; `pnpm run ci` acrescenta o smoke E2E (`pnpm ci` é reservado pelo pnpm para install congelado).
- Packages domain/contracts compilam sem DOM/React; imports proibidos são verificados pelo script de fronteiras. Não há domínio ou contratos funcionais a testar.
- Supabase local: `start`, `db reset --local`, `gen types --local` e `stop` passaram; seed não insere dados e os tipos refletem apenas schema local padrão sem tabelas de produto.
- Smoke E2E Playwright passa para a inicialização do placeholder técnico; não representa jornada de produto nem aprovação visual.
- DB/RLS/pgTAP: N/A no bootstrap sem schema de produto. Não criar tabela apenas para fazer suite passar.
- Visual regression: N/A até SPEC-017 e frames de referência aprovados (DECISION-024).

Fechamento limitado para RQ-002: install congelado, `pnpm check`, `pnpm test:e2e` e ciclo Supabase local foram reproduzidos. O build não gera source maps e seu scan não encontrou marcadores de service role ou chaves pagas. Suites DB/RLS de produto, integrações Edge, E2E de jornada e visual regression continuam N/A.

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
