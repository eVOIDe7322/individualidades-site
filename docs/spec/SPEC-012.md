# SPEC-012 — Versionamento

Scope: CORE. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

SheetRevision/sheet_revision e SheetSnapshot são Core. Sistema pode fornecer descrição de alteração; autoria, retenção e autorização seguem regras centrais. ruleset_version é interpretada no contexto do sistema, independente de revisão/template/schema/content.

Status: DRAFT — eixos e invariantes de proveniência definidos; gatilhos, restauração e retenção exata pendentes.

## Objetivo

Definir a semântica dos eixos de versão e o histórico de revisões por ficha antes de desenhar armazenamento físico. Distinguir proveniência de template, edição das regras, formato técnico, versão de conteúdo oficial e revisão colaborativa da ficha.

## Eixos independentes

| Eixo | O que identifica | Evento/mudança relacionado | Fonte/invariante | Não representa |
| --- | --- | --- | --- | --- |
| `template_version` | Versão do template oficial usada na criação da ficha | Escolha de versão na criação; migração só por operação futura explícita | TEMPLATE-002/003; DECISION-022/036 | Alterações/edições subsequentes da ficha |
| `sheet_revision` | Revisão da ficha usada para concorrência e histórico atribuível | Mudança aceita na ficha deve usar controle de revisão; base obsoleta nunca sobrescreve silenciosamente | SAVE-002/004, VERSION-001/002 | Nível de personagem ou versão de template |
| `ruleset_version` | Edição/conjunto de regras RPG interpretado pela ficha/conteúdo | Atribuição/mudança de edição de regra, conforme política futura | VERSION-001 | Proveniência do template ou schema técnico |
| `schema_version` | Versão do formato persistido/payload da aplicação | Migração técnica de representação | VERSION-001 | Edição de regras ou versão visual de template |
| `content_version` | Versão de uma definição oficial de conteúdo | Publicação de alteração no catálogo | VERSION-001; DECISION-021 | Revisão de ficha ou snapshot da biblioteca privada |

Os valores podem usar formatos diferentes. Formato (inteiro, semver, ID opaco), escopo de alocação, compatibilidade e migração técnica são questões para SPEC-015/016/ADR aplicável; não inferir uma sequência única de versões.

## Revisões e snapshots históricos

Uma ficha tem histórico próprio. Snapshot histórico registra pelo menos `sheet_id`, revisão/version, `created_at` e `created_by_user_id` (VERSION-002). Retenção é aproximadamente 30 dias; não criar snapshots permanentes/fixados sem requisito explícito (VERSION-003).

Snapshot histórico da ficha não é o mesmo que:

- versão de template preservada para a ficha;
- instância de conteúdo privado inserida na ficha (CONTENT-003);
- cópia/materialização de template necessária para DECISION-036;
- fila offline ainda não confirmada no servidor (SAVE-003).

A gravação aceita precisa preservar ator e revisão, e a detecção de revisão base desatualizada deve impedir sobrescrita cega. Se a mudança de conteúdo e registro de histórico são uma transação lógica, a implementação deve especificá-los juntos; layout, tabela, armazenamento e frequência física dependem de SPEC-015/016 e DECISION-008.

### Relação com instâncias de condições e conteúdo

- Acrescentar, editar ou encerrar uma instância ativa de condição é uma alteração do conteúdo da ficha; quando aceita, usa `sheet_revision` e autoria da ficha, segundo SAVE-002/004 e CHAR-002. Não há eixo de versão próprio para uma condição ativa.
- Uma definição privada inserida na ficha produz uma instância/snapshot de conteúdo separada da origem privada e do snapshot histórico da ficha (CONTENT-003/004). Editar a origem não altera o conteúdo já inserido silenciosamente.
- A relação entre versões de definições oficiais e instâncias já inseridas não é fechada nesta SPEC; governança de publicação/atualização continua em DECISION-021/037 e SPEC-009/010. `content_version` não substitui `sheet_revision`.
- Versão e histórico não determinam se uma condição pode ser automatizada. Os efeitos continuam conforme BOOK-052, COND-003 e automações aprovadas separadamente.

| Comportamento histórico | Requisito fechado | Pendência |
| --- | --- | --- |
| Atribuição | `created_by_user_id` e timestamp em cada snapshot histórico | Ator apagado/desabilitado e política de retenção/auditoria: SPEC-004/014; DECISION-013/020 |
| Retenção | Aproximadamente 30 dias | Prazo exato, cálculo da expiração, limpeza e tratamento de falha: DECISION-008 |
| Frequência | Há histórico por ficha | Gatilho/granularidade (save, lote, operação) e coalescência: DECISION-008 |
| Consulta | Histórico pertence à ficha; Owner e Editor podem consultar, Viewer não; acesso por link só pode consultar se o papel efetivo for Editor ou Owner. System Admin sem membership não tem acesso implícito. | Decisão do produto informada em 2026-10-26; aplicar matriz de SPEC-006/007 |
| Restauração | Cria nova SheetRevision e preserva revisões posteriores; existência de snapshot não concede permissão | CORE-HISTORY-005; quem pode restaurar, atomicidade/concorrência e efeitos offline: DECISION-008/007/009 |
| Fixação permanente | Proibida sem novo requisito | Mudança exige requisito e revisão de VERSION-003 |

## Entradas

VERSION-001–003, SAVE-002/004, TEMPLATE-002/003, CONTENT-003/004; SPEC-005/006/008/010/013/014/015/016; DECISION-006/007/008/013/020/021/030/036/037. Fontes datadas em [SOURCES](../SOURCES.md).

## Cenários de aceite futuros

- `template_version`, `sheet_revision`, `ruleset_version`, `schema_version` e `content_version` podem evoluir sem serem confundidos ou sobrescritos entre si.
- Ficha criada registra a versão de template selecionada e novas publicações não a alteram silenciosamente.
- Escrita baseada em revisão obsoleta é detectada e não sobrescreve a versão atual sem resolução definida.
- Snapshot histórico carrega ficha, revisão, ator e timestamp verificáveis e respeita retenção aprovada para a capacidade.
- Conteúdo inserido na ficha é distinto do snapshot histórico; fila offline não aparece no histórico confirmado até sincronização aceita.
- Adicionar, editar ou encerrar uma condição ativa aceita como mudança da ficha registra autoria e `sheet_revision`; não inventa revisão individual da condição nem altera a definição de origem.
- Leitura/restauração respeita papéis e estados; snapshots expirados/removidos seguem política documentada.
- Migração de template ou ruleset é ação explícita, rastreada e sujeita a política de compatibilidade; não ocorre em publicação.

## Dependências e critério de conclusão

Dependências: SPEC-005/006/008/010/013/014/015/016. Para cada RQ, definir os eixos utilizados, gatilho de revisão, autoria, retenção, autorização de leitura/restauração, compatibilidade e testes de conflito/expiração. DECISION-008 bloqueia retenção/frequência/restauração do histórico; DECISION-006 bloqueia migração de template; DECISION-021/036/037 bloqueiam suas capacidades de versão/conteúdo. Uma capacidade independente pode avançar sem fechar decisões que não alterem seu comportamento. Não escolher schema físico nesta SPEC.
