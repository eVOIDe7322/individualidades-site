# SPEC-005 — Fichas/personagens

Status: DRAFT — ciclo inicial descrito; decisões de ownership e campos ainda limitam implementação.

## Objetivo

Definir o ciclo de uma ficha como arquivo versionado, criado somente a partir de template e acessível conforme associação e papel.

## Ciclo no primeiro fluxo proposto

`template version selecionada → ficha ACTIVE criada → membros autorizados consultam/alteram campos permitidos → alterações persistidas com revisão e autoria`.

`ACTIVE` e `TRASHED` são estados principais; não há arquivamento (CHAR-005). Lixeira, restauração, expiração de 30 dias e exclusão permanente pertencem à especificação posterior do ciclo completo.

## Invariantes

- Uma ficha pode ter mais de um OWNER; não modelar `owner_id` único como toda a autorização (CHAR-001).
- OWNER edita e pode excluir; EDITOR edita e não pode excluir; VIEWER só visualiza (CHAR-002). Não acrescentar diferenças não especificadas (CHAR-003).
- Operação administrativa não torna automaticamente o admin OWNER (CHAR-004).
- A ficha guarda `template_id` e `template_version`; publicação posterior não altera ficha existente (TEMPLATE-002/003).
- Mudanças têm autor e revisão; edição concorrente deve detectar revisão divergente, sem sobrescrever estado cegamente (SAVE-002/004, VERSION-001/002).
- Dados privados adicionados à ficha viram snapshot/instância; isso não concede acesso à biblioteca privada de origem (CONTENT-001/002).
- Nome e campanha são editáveis e compartilhados entre abas (PENPOT-001/002). Não reintroduzir Identidade/Objetivo de versões antigas.

## Decisões ainda abertas

- DECISION-001/002/003: múltiplos Owners, saída/remoção do último Owner e autoridades de gestão de membros.
- DECISION-022: template oficial e responsáveis por sua publicação.
- DECISION-034: Owner(s) inicial(is), inclusive criação administrativa em nome de terceiro.
- DECISION-026: campo Objetivo em conflito entre fonte mecânica e comentário de remoção.
- DECISION-030: sincronização offline depois de revogação.

## Cenários de aceite futuros

- Ficha só pode ser criada a partir de uma versão de template disponível e aprovada.
- Versão escolhida permanece registrada após novas publicações.
- Alteração aceita registra ator e revisão conforme protocolo de SPEC-012/013.
- Revisão desatualizada não substitui silenciosamente alteração concorrente.
- Usuário sem vínculo não descobre nem lê a ficha; editor não exclui; viewer não altera.

## Limites

Esta SPEC é conceitual; não escolhe tabela/JSON, coluna ou RPC. Campos mecânicos, obrigatoriedade, validação e cálculos dependem do mapeamento do livro e comentários Penpot pertinentes. Ver [DOMAIN_MODEL](../DOMAIN_MODEL.md), [CONTENT_MODEL](../CONTENT_MODEL.md) e SPEC-011/015.

## Critério de conclusão

Modelo de estados e comandos; vínculo de membros e papéis; autoria/revisão; validações dos campos dentro do escopo; decisões que alteram o fluxo encerradas. Casos negativos definidos antes de SQL/RLS.
