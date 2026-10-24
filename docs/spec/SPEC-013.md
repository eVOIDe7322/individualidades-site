# SPEC-013 — Autosave e offline

Status: DRAFT — estados exigidos registrados; protocolo de sincronização e conflitos pendente.

## Objetivo

Especificar persistência de edições, fila offline durável, revisão otimista, retentativas e experiência de conflito antes de implementar edição de ficha.

## Contrato já definido

- Estados: `clean`, `dirty`, `saving`, `offline`, `error` (SAVE-001).
- Com alterações pendentes, tentar autosave a cada 10 segundos; sem alteração, nenhuma request de autosave.
- Sucesso só limpa alterações efetivamente enviadas; edição durante um save continua dirty (SAVE-002).
- Offline: persistir alterações estruturadas em IndexedDB até sincronização, inclusive após fechar navegador; manter ordem (SAVE-003).
- Verificar revisão antes de sobrescrever dado concorrente (SAVE-004); não substituir cegamente o estado integral.
- Histórico registra ator, data e revisão; snapshots têm retenção aproximada de 30 dias (VERSION-002/003).

## Proposta técnica a validar, não decisão de produto

Usar comandos com `base_revision`, identificador idempotente e payload limitado ao escopo alterado; aplicar somente se a revisão atual coincidir. Em divergência, manter cópia local recuperável e apresentar opções de resolução. Política de merge/precedência não está aprovada: não mesclar automaticamente campos ou operações do domínio sem regra explícita.

## Decisões pendentes

- DECISION-007: UX e política após divergência de revisão; DECISION-008: granularidade/frequência/retenção dos snapshots; DECISION-009/030: fila offline diante de revogação e troca de conta.
- DECISION-030: operações enfileiradas quando a permissão é revogada enquanto cliente está offline.
- Definir retentativas, deduplicação, falha permanente, ordenação por entidade e cópia local em conflito.
- Definir expiração/limpeza da fila e proteção de dados local após logout/desabilitação.

## Cenários de aceite futuros

- Nenhuma alteração: nenhum autosave.
- Edição pendente: tentativa no intervalo exigido; erro mantém dados recuperáveis.
- Nova edição durante save: sucesso da request anterior não apaga a edição nova.
- Dois clientes com mesma revisão: gravação obsoleta não sobrescreve silenciosamente a primeira.
- Offline/fechamento/reabertura: fila é recuperada e enviada em ordem quando autorizada.
- Revogação não é contornada por fila preexistente; resultado segue DECISION-030.

## Critério de conclusão

Protocolo de escrita/revisão, idempotência, retentativas, conflito, revogação e ciclo IndexedDB decididos; testes de dois clientes, edição durante save, offline e autorização definidos. Bloqueia qualquer RQ que persista edição de ficha.
