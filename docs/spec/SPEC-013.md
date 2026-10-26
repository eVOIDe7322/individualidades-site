# SPEC-013 — Autosave e offline

Scope: CORE. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

Dirty state, autosave, IndexedDB, ordem e conflito são Core. Módulos fornecem dados/validação, sem mecanismo paralelo. Comandos preservam contexto sistema/versão e revalidam autorização e revisão no servidor; envelope final depende do RQ.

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

### Invariantes observáveis

| Situação | Resultado exigido |
| --- | --- |
| Ficha sem mudança local | Estado `clean`; não enviar request de autosave. |
| Campo/documento alterado | Estado `dirty`; começa a janela de tentativa de salvamento de 10 segundos. |
| Tentativa em andamento | Estado `saving`; manter separada a revisão local enviada da edição corrente. |
| Edição ocorre durante `saving` | Resposta só confirma o conjunto/revisão efetivamente enviada; edição posterior permanece `dirty`. |
| Perda de conectividade | Estado `offline`; manter alteração em fila durável local até sincronização autorizada. |
| Falha de request | Estado `error`; não descartar a edição nem reportar persistência confirmada. Retentativa segue política a especificar. |
| Sucesso aceito pelo servidor | Atualizar base local para revisão retornada e limpar apenas alterações cobertas pela resposta. |
| Revisão-base desatualizada | Não sobrescrever; preservar cópia local e entrar em resolução de conflito não destrutiva. |

O estado visual de salvamento não é, sozinho, prova de durabilidade. Em particular, indicar proteção contra fechamento só depois que a gravação local em IndexedDB tiver sucesso. Se IndexedDB estiver indisponível, sem quota ou rejeitar escrita, não sinalizar falsamente que a edição está protegida; aviso e alternativa de recuperação dependem de DECISION-038.

### Fronteira da fila

- Fila contém alterações estruturadas ainda não confirmadas pelo servidor; ela não é revisão/histórico confirmado.
- Cada comando deve permanecer associado à identidade e à ficha que o originaram; nunca reatribuir comando ao usuário de uma sessão posterior.
- Fila só sincroniza após reconectar e revalidar identidade, conta, allowlist, membership e estado da ficha no servidor.
- Servidor compara revisão esperada na mesma operação lógica que aceita a alteração; sucesso precisa devolver a revisão confirmada.
- Ordenação exigida pelo produto está registrada, mas o escopo (global, por ficha, dependências entre comandos), deduplicação e reordenação segura precisam de especificação. Não paralelizar/reordenar dependências por conveniência.
- Comando repetido após timeout pode ter sido aceito antes da resposta perdida; idempotência ou consulta de resultado é necessária para não duplicar operações, especialmente compras/gastos, sem definir agora o formato técnico.
- Realtime pode avisar que existe revisão nova, mas não substitui autorização, comparação de revisão ou resolução de conflito.

## Proposta técnica a validar, não decisão de produto

Usar comandos com `base_revision`, identificador idempotente e payload limitado ao escopo alterado; aplicar somente se a revisão atual coincidir. Em divergência, manter cópia local recuperável e apresentar opções de resolução. Política de merge/precedência não está aprovada: não mesclar automaticamente campos ou operações do domínio sem regra explícita. O formato de patch, chave de ordenação, retentativas e confirmação de comando precisam ser comparados durante SPEC-016.

## Decisões pendentes

- DECISION-007: UX e política após divergência de revisão; DECISION-008: granularidade/frequência/retenção dos snapshots; DECISION-009/030: fila offline diante de revogação e troca de conta.
- DECISION-030: operações enfileiradas quando a permissão é revogada enquanto cliente está offline.
- DECISION-038: proteção/confidencialidade local, falha de persistência/quota e a mensagem de durabilidade apresentada ao usuário.
- Definir retentativas, backoff compatível com tentativa a cada 10 segundos enquanto dirty, deduplicação, falha permanente, escopo de ordenação e cópia local em conflito.
- Definir expiração/limpeza da fila e proteção após logout/troca de conta/desabilitação; DECISION-009/030.
- Fechar política UX depois de revision mismatch (DECISION-007) e granularidade de snapshot/retention (DECISION-008).

## Cenários de aceite futuros

- Nenhuma alteração: nenhum autosave.
- Edição pendente: tentativa no intervalo exigido; erro mantém edição recuperável e não informa save confirmado.
- Nova edição durante save: sucesso da request anterior não apaga a edição nova.
- Dois clientes com mesma revisão: gravação obsoleta não sobrescreve silenciosamente a primeira.
- Offline/fechamento/reabertura: após persistência local confirmada, fila é recuperada e enviada na ordem aprovada quando autorizada; quota/indisponibilidade de IndexedDB não produz falso estado de proteção.
- Revogação não é contornada por fila preexistente; resultado segue DECISION-030.
- Logout/troca de conta não reatribui fila; comandos antigos não são enviados como outro usuário.
- Timeout após aceitação do servidor não duplica operação em retry.
- Falha ou token antigo nunca resulta em escrita fora da permissão atual.
- Realtime concorrente pode notificar divergência, mas não autoriza gravação nem merge.

## Critério de conclusão

Para a capacidade do RQ: protocolo de escrita/revisão, idempotência, retentativas, ordenação, conflito, revogação, logout/troca de conta, retenção/proteção IndexedDB e falhas de armazenamento decididos; testes de dois clientes, edição durante save, offline e autorização definidos. SPEC-007/014/016 podem fechar mecanismos partilhados. Bloqueia qualquer RQ que persista edição de ficha enquanto política essencial estiver aberta.
