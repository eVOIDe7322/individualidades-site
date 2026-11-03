# SPEC-007 — Compartilhamento

Scope: CORE. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

**Fora do escopo atual do produto — proposta histórica.** O conteúdo abaixo registra a proposta anterior de ShareLink/ShareSession e não autoriza implementação. Compartilhamento ativo de Sheet é por membership; a matriz vigente está em [SPEC-006](SPEC-006.md). A exclusão foi aprovada na [DECISION-017](../OPEN_DECISIONS.md#decision-017--links-e-allowlist).

Status: OUT OF SCOPE — nenhuma feature de link/sessão será implementada no escopo atual. Reabrir exige decisão de produto e revisão desta SPEC.

O restante deste documento é somente o registro da proposta anterior; definições, opções e critérios abaixo não são requisitos ativos.

## Objetivo

Especificar como uma ficha concede acesso a pessoas por membership e a destinatários por link, preservando revogação server-side e separação entre acesso ao app, à ficha e à sessão de compartilhamento. Esta SPEC não aprova links anônimos, papéis ou experiência de usuário enquanto as decisões relevantes estiverem abertas.

## Vocabulário e fronteiras

- **Membership:** relação duradoura entre `user_id` e ficha com papel OWNER/EDITOR/VIEWER; as capacidades seguem CHAR-001–003.
- **Link de compartilhamento:** concessão revogável ligada a uma ficha e configurada conforme as opções de senha/expiração/persistência aceitas pelo produto.
- **Sessão de compartilhamento:** autorização limitada derivada de validar um link; não é identidade de conta, membership ou senha.
- **Confiar neste dispositivo:** preferência opcional para persistência, não autorização permanente nem credencial que dispense expiração/revogação.
- **Destinatário:** pessoa/sessão que apresenta uma concessão de link; sua relação com autenticação/allowlist ainda depende de DECISION-017.

Autorização de membership e autorização de link são caminhos distintos. Não converter sessão de link em membro automaticamente. Link não pode conceder edição/exclusão por inferência: papel/capacidade do link ainda precisa ser decidido.

## Regras aceitas

| ID | Invariante | Referência |
| --- | --- | --- |
| SHARE-001 | O produto deve suportar membership e links; senha, expiração e persistência são opcionais; concessões podem ser revogadas. | BUSINESS_RULES; Produto §§17–18 |
| SHARE-002 | Senha não aparece no URL nem é guardada em plaintext; validação ocorre server-side e sucesso pode gerar sessão de compartilhamento. | BUSINESS_RULES; SEC-004/009 |
| SHARE-003 | Sessões persistentes expiram, são revogáveis e usam token seguro; evitar expor credencial persistente ao JavaScript quando possível. | BUSINESS_RULES; SEC-005 |
| SHARE-004 | Deve ser possível revogar todas as sessões derivadas de um link. | BUSINESS_RULES |

As regras aceitas definem requisitos, não algoritmo criptográfico, duração numérica, cookie, escopo de papel ou garantia de ausência de cache local.

## Fluxos conceituais

### Link sem senha

Apresentar link → servidor verifica existência, ficha, estado, expiração e revogação → aplica política de elegibilidade definida em DECISION-017 → concede apenas a capacidade explicitamente aprovada.

### Link com senha

Apresentar link → servidor verifica elegibilidade e estado → solicita senha sem incluí-la em URL/log/analytics → valida no servidor com limites contra tentativa abusiva → em sucesso emite sessão limitada → cada consulta verifica sessão, link, ficha e estado atuais.

O fluxo é conceitual: senha/link expirado, erro de elegibilidade ou link revogado falham fechados. Não especifica endpoint, formato do token nem mecanismo de armazenamento.

### Concessão individual (membership)

Para Sheet ACTIVE, RQ-022 fecha parcialmente a concessão por membership: Owner pode adicionar conta existente ativa/autorizada como Editor/Leitor, mudar entre esses papéis e remover não-Owner. Gestão/saída de Owner continua em DECISION-001/002. Convite, notificação, aceite e descoberta de conta não estão aprovados. A autoridade para criar/alterar/revogar links permanece em DECISION-003/017.

## Matriz de decisões

| Pergunta | Estado | Gate |
| --- | --- | --- |
| Link permite anônimo ou exige identidade/autorização allowlist? | DECISION-REQUIRED | DECISION-017; antes de endpoint/RQ |
| Link concede leitura ou outros papéis/capacidades? | DECISION-REQUIRED | DECISION-017; antes de endpoint/RQ |
| Quem cria, altera, revoga link? | DECISION-REQUIRED | DECISION-003/017; matriz SPEC-006 |
| Quem gere membership Owner/Editor/Viewer? | Parcial: Owner gere só Editor/Viewer em RQ-022; Owner não pode ser alterado | DECISION-001/002 restantes; CORE-SHARE-005 |
| O que acontece com links/sessões ao entrar na lixeira e ao restaurar? | DECISION-REQUIRED | DECISION-005; antes de RQ de lixeira/links |
| O que acontece com sessão/link ao emissor ficar DISABLED ou perder allowlist? | DECISION-REQUIRED | DECISION-018/020; SPEC-004/014 |
| Senha alterada invalida sessões existentes? | DECISION-REQUIRED | DECISION-035; antes de RQ de senha/sessão |
| Como sessão persiste entre SPA, Edge Function e domínios, com revogação? | DECISION-REQUIRED | DECISION-023; SPEC-019 |
| Qual expiração, armazenamento, limite de tentativas e retenção de eventos? | DECISION-REQUIRED | SPEC-014/019; DECISION-013 para auditoria |
| Como revogação afeta cache/fila offline já baixados? | DECISION-REQUIRED | DECISION-030; SPEC-013/014 |

Não escolher comportamento de invalidação após mudança de senha por esta nota; DECISION-035 registra a pergunta e mantém recomendação não vinculante.

## Riscos e controles obrigatórios

- Senha, token de link, refresh token e segredo não podem ir para URL, logs, analytics, mensagens de erro públicas ou storage inseguro (SHARE-002/003; SEC-004/005/014).
- Link expirado/revogado ou sessão associada revogada não pode abrir a ficha; validar autorização atual no servidor e no estado do recurso (SHARE-004; SEC-001/009/019).
- A validação de senha precisa de controle server-side contra abuso; algoritmo/parametrização e limite numérico ficam para especificação de segurança antes do RQ.
- Alterar URL, ID de ficha, papel ou `user_id` no cliente não pode alterar escopo da concessão (SEC-001/002/009/012).
- A associação de snapshot não pode expor biblioteca privada do criador (CONTENT-002/003).
- Revogação não apaga dados já vistos nem garante apagamento remoto de cache; documentar limite e política local em SPEC-013/014.
- Cookie `Secure`/`HttpOnly`/`SameSite` é candidato, não decisão; validar origens, CORS, domínio e topologia real primeiro (DECISION-023).

## Casos de aceite futuros

- Link válido aplica somente elegibilidade e capacidade aprovadas; usuário sem concessão e sem membership não consegue ler.
- Senha nunca aparece no URL nem em logs; senha incorreta, link expirado e revogado não emitem sessão.
- Sessão de compartilhamento tem escopo de ficha/link, expira e é revogável; revogar link invalida todas as sessões relacionadas no servidor.
- Membership e sessão de link não se convertem automaticamente uma na outra.
- Mudança de ID/metadata/papel no cliente não aumenta acesso; operações contra ficha/trash revalidam autorização.
- Revogação, remoção da allowlist, disable e trash são exercitados separadamente nos testes, sem assumir equivalência.
- Link não oferece edição/exclusão até que essas capacidades sejam explicitamente aprovadas.
- Acesso a ficha por link não lista nem consulta a biblioteca privada que originou conteúdo instanciado.

## Dependências e saídas

Dependências: SPEC-004/006/013/014/019; SHARE-001–004; DECISION-003/005/013/017/018/020/023/030/035. Saídas esperadas: política de elegibilidade e capacidade, ciclo de vida de link/sessão, efeitos de revogação/estado e casos negativos suficientes para RQ vertical com SECURITY/RLS/Edge e Playwright.

## Critério de conclusão

DECISION-017, 003, 005, 023 e 035 resolvidas para a capacidade do RQ; elegibilidade, papel, autoridade, expiração, senha, sessão, revogação, lixeira e persistência explicitamente especificados; fronteiras server-side e testes negativos definidos; topologia de sessão validada em LOCAL. Pendências de outra capacidade podem seguir abertas se não alterarem o comportamento do RQ. Nenhum link é implementado enquanto pergunta que muda sua capacidade estiver aberta.
