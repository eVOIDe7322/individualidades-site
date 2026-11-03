# SPEC-016 — Fronteiras de API

Scope: CROSS-CUTTING. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

Comandos genéricos e payloads específicos ficam em contracts/core e contracts/systems/<id>. Servidor resolve sistema/versão da origem confiável e aplica autorização central + validação do módulo; domínio não importa transporte. Runtime Edge continua exigindo prova no bootstrap.

Status: DRAFT — limites arquiteturais registrados; contratos e endpoints só serão definidos por RQ com domínio fechado.

### Endpoint do RQ-003 — 2026-10-27

`supabase/functions/admin-invite` é a primeira operação privilegiada do Core. Ela recebe JWT do chamador, valida a identidade via Auth e o papel persistido por RPC, atualiza allowlist pelo RPC administrativo e usa a service key somente no Edge Runtime para `inviteUserByEmail`. Após sucesso do provedor registra o evento por RPC sob a identidade System Admin. A mutação da allowlist, envio externo e evento posterior não formam transação distribuída; falha exige inspeção antes de repetir. Request inválido/sem papel/erro de Auth/provedor retorna mensagem genérica. Ver [código](../../supabase/functions/admin-invite/index.ts) e [registro](../core/ACCESS_READINESS.md#implementação-rq-003--registro-de-execução--2026-10-27).

## Objetivo

Definir qual camada é responsável por ler/escrever dados, validar contratos, autorizar operações e interagir com serviços privilegiados. Evitar lógica de autorização apenas no browser, contratos duplicados e uma API Node separada sem necessidade.

## Camadas e responsabilidades

| Camada | Responsabilidade | Limites |
| --- | --- | --- |
| `apps/web` / feature | Interação de usuário, estado local, consultas/mutations via supabase-js, validação de formulário e feedback | Não guarda secret, não determina autorização final, não constrói query privilegiada nem chama API paga diretamente |
| `packages/contracts` | Schemas Zod compartilhados de comandos, requests, responses, DTOs e eventos quando realmente usados por mais de uma camada | Não depende de React/features; contrato não concede permissão nem substitui validação server-side |
| `packages/domain` | Regras puras determinísticas aprovadas | Sem React, DOM, browser, Supabase, CSS ou transporte HTTP |
| Supabase Data API | Acesso direto a operações CRUD simples autorizadas por grants + RLS | Cada objeto exposto exige privilégio explícito e policy adequada; não é autorização só porque o usuário está autenticado |
| PostgreSQL RPC | Operação transacional/data-intensive que precisa consistência entre mudanças no banco ou lógica próxima dos dados | `EXECUTE` é uma superfície de API; validar ator/escopo; preferir invoker; privilégio elevado exige justificativa e grants restritos |
| Supabase Edge Function | Secret externo, API paga ou coordenação privilegiada fora da transação de banco; fluxos de link/sessão estão fora do escopo atual (DECISION-017) | Validar identidade e autorização atuais; não confiar no payload/ID do cliente; service/secret key só quando indispensável e servidor-side |
| `packages/database-types` | Tipos gerados do schema corrente | GENERATED FILE — DO NOT EDIT MANUALLY; não é contrato de produto nem DTO de endpoint |

Não criar `apps/api`/servidor Node nesta fase. Edge Function e RPC são fronteiras server-side apropriadas quando a operação exigir; não colocar lógica em função server-side por hábito se Data API + RLS bastarem.

## Matriz para escolher a fronteira

| Necessidade da operação | Fronteira candidata | Critério e ressalva |
| --- | --- | --- |
| Consultar/alterar linha simples, sem sequência transacional especial | Data API via supabase-js | Somente com grants mínimos, RLS e teste de ator positivo/negativo; filtros do cliente não são controle de acesso |
| Gravar várias entidades com uma invariável atômica de domínio | RPC PostgreSQL | Uma transação no banco aplica/valida conjunto; testar `EXECUTE`, invoker/definer, `search_path`, autorização e idempotência |
| Comparar revisão esperada, gravar mudança, autoria e revisão nova como unidade | RPC ou outra operação transacional server-side aprovada | Compatibilizar com SPEC-012/013; retorno inclui revisão confirmada e conflito explícito; não substituir estado integral cegamente |
| Consumir API paga/secret ou integrar serviço externo | Edge Function | Autenticação → allowlist/estado → permissão/quota → provedor; registrar consumo conforme RQ/DECISION-012; nunca browser direto |
| Validar senha de link e emitir sessão de compartilhamento | — | Fora do escopo atual por DECISION-017; a linha permanece apenas como item histórico da proposta SPEC-007 |
| Trabalho interno/admin privilegiado | RPC/Edge Function conforme atomicidade e dependências externas | Caller, autoridade, alvo, escopo, idempotência e auditoria verificados server-side; sem bypass de RLS genérico |
| Atualizar estado visual/cache ou validar formato de campo | Feature/web + contrato compartilhado quando requerido | Validação UX não substitui regra de domínio ou segurança server-side |

Esta matriz orienta escolha por operação; não aprova endpoints, schemas, caminhos de URL, nomes de RPC ou um padrão universal de repositório.

## Contratos e fluxo de uma operação

Contrato futuro de comando/response deve nascer no RQ após regra e autorização estarem fechadas. Campos possíveis de contrato não são campos obrigatórios de banco. A operação deve declarar:

1. ator esperado e pré-condições de identidade/conta/allowlist;
2. recurso e ação autorizada (incluindo papel/estado da ficha);
3. payload mínimo, validação Zod de entrada e validação de invariantes server-side;
4. comportamento transacional e revisão esperada se houver concorrência;
5. idempotência/retry caso uma resposta se perca;
6. response segura e erro tipado, sem dados sensíveis ou confirmação excessiva de existência;
7. efeitos em histórico/autoria/auditoria e eventual evento;
8. testes positivos, negativos, acesso cruzado e falha/timeout.

Fluxo-base de escrita concorrente:

```text
Feature / comando Zod
→ Data API + RLS ou RPC/Edge conforme operação
→ autenticar e autorizar no servidor
→ validar recurso, revisão e escopo
→ transação aplica alteração e registra autoria/revisão
→ response com resultado/revisão confirmada ou conflito
→ atualizar cache/estado local
```

Dados provenientes de fila offline usam o mesmo significado de comando e precisam revalidar autorização e revisão ao sincronizar. O formato de `command_id`, patch, código de conflito e resolução permanece pendente em SPEC-013/RQ.

## Regras de segurança da fronteira

- HTTP/UI, parâmetros, headers, `user_metadata`, `user_id`, revision e papel enviados pelo cliente são dados não confiáveis.
- Zod valida forma do payload; somente regra autorizada server-side valida identidade, pertencimento, papel, estado e invariantes.
- RLS exige grants coerentes na Data API. RPC não herda proteção de linha automaticamente; controlar `EXECUTE` e autorizar no contexto da função. Revisar views por bypass.
- Se Edge Function agir em nome do usuário, preservar o contexto JWT/RLS sempre que adequado; uso de service/secret key não pode ser padrão nem corrigir acesso negado.
- Função elevada exige motivo, privilégio mínimo, escopo estrito, `search_path` seguro, checagem de `auth.uid()`/caller e logs sem segredo, segundo SPEC-014.
- Mensagens de erro são tipadas para produto, mas não expõem tokens, senha, stack, query, segredo ou existência de conteúdo privado/link.
- Serviço externo nunca é chamado antes de validar identidade, autorização, quota e rate limit quando aplicável.
- API pública/anônima não é presumida; relação entre allowlist e share segue DECISION-017.

## Contratos compartilhados e imports

- Usar `packages/contracts` quando o mesmo contrato precisar ser usado entre frontend e Edge/server; não criar DTO redundante de um único componente sem motivação.
- Schemas de formulário podem viver na feature se não forem contratos compartilhados; compartilhar tipo não implica compartilhar autoridade.
- `packages/domain` pode ser importado por web/Edge quando puro e compatível; não duplicar regras, e comprovar resolução/runtime durante bootstrap.
- Tipos DB gerados descrevem schema; mapear para contrato/DTO do produto quando a API não dever expor linha/colunas diretamente.
- Sem import de React/features em packages; sem ciclo contracts ↔ feature; features consomem APIs públicas `index.ts`.
- Schemas Zod no cliente e servidor devem ser compartilhados quando formam o mesmo contrato, mas validações de autorização/invariantes permanecem no servidor.

## Perguntas para fechar por capacidade

| Pergunta | Gate/fonte |
| --- | --- |
| Quais operações são CRUD direto e quais precisam transação? | SPEC-005/012/013/015 + RQ |
| Como comando de concorrência/idempotência é representado? | DECISION-007/009 e SPEC-013 |
| Quais tabelas/views/functions podem ser expostas e a quais roles? | SPEC-006/014/015 |
| O que exige Edge Function (secret, external ou privilegiado)? | SPEC-004/014 e RQ; links/sessões fora do escopo atual (DECISION-017) |
| Como versionar request/response após alteração de schema/conteúdo? | SPEC-012/015 |
| Quais erros podem ser retornados sem vazar recurso privado? | SPEC-006/007/010/014 |
| Como serão limites, idempotência e auditoria de APIs pagas? | DECISION-012/013 |

## Dependências e critério de conclusão

Dependências: SPEC-004/006/007/010/012/013/014/015/018; `ARCHITECTURE.md`, `supabase/AGENTS.md`, `packages/contracts/README.md`; DECISION-007/009/012/013/017/018/023/030/035/038.

Para cada RQ: fronteira da operação escolhida com justificativa; contrato Zod request/response único e versionado quando necessário; identidade/autorização/revisão/idempotência definidas; runtime/imports testados; grants/RLS/RPC/Edge revisados; tratamento de erro seguro; testes de integração e negativos. Pendências que não afetem a capacidade ficam abertas, mas nenhuma rota/endereço/tabela fictícia é introduzida nesta SPEC.

## Recorte executável RQ-005 — 2026-10-28

O [contrato de criação](../core/SHEET_CREATION_CONTRACT.md) fecha somente catálogo/eligibilidade, proveniência, estado inicial, atomicidade, idempotência e validação necessários ao [RQ-005](../rq/RQ-005-create-sheet-from-template.md). Detalhes físicos e provas locais são entregáveis de execução. As demais capacidades desta SPEC conservam seus gates. Transferência de autoria e UI de publicação não fazem parte do consumo de versão existente.
