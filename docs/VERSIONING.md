# Versionamento, salvamento e conflitos

Scope: CORE para histórico/revisões/snapshots; interpretação mecânica pertence ao módulo. Nomes atuais são sheet_id/sheet_revision. ruleset_version é contextualizada por system_id; TemplateVersion pertence ao sistema do Template. Módulos podem descrever mudanças; não alocam revisão ou autorização alternativas.

Regras VERSION-001–003, SAVE-001–004 e TEMPLATE-002/003. Proposta técnica sujeita a SPEC-012/013; sem schema implementado.

Direção UX explícita de 2026-10-26: restauração é não destrutiva — cria nova SheetRevision e preserva revisões posteriores (CORE-HISTORY-005). Quem pode restaurar, granularidade e retenção exata continuam em SPEC-006/012 e DECISION-008. A proposta visual está em [Core Design Architecture](CORE_UX_DESIGN_ARCHITECTURE.md).

| Identificador | Significado | Mudança |
| --- | --- | --- |
| template_version | Versão da estrutura/template da qual a ficha nasceu | Publicar template novo; migrar ficha apenas explicitamente |
| sheet_revision | Revisão concorrente da ficha, sem relação com nível RPG | Escrita atômica confirmada |
| ruleset_version | Edição das regras utilizadas | Nova edição aprovada; não migrar silenciosamente |
| schema_version | Versão do formato persistido/payload | Migração técnica compatível |
| content_version | Versão de uma definição de catálogo | Publicar alteração da definição |

Cada eixo tem escopo e semântica próprios. Não usar um deles como atalho para os demais; por exemplo, publicar template novo não incrementa `sheet_revision` das fichas existentes. Os formatos (inteiro/semver/identificador) e a política de compatibilidade ainda serão definidos. Migration timestamp do banco não substitui `schema_version` do payload.

Snapshots históricos guardam ao menos `sheet_id`, revisão, `created_at` e `created_by_user_id`. Autoria do usuário efetivo deve permanecer auditável. Retenção é aproximadamente 30 dias; frequência, limpeza, consulta, restauração, limite e definição de expiração estão pendentes de SPEC-012/DECISION-008. Não criar “fixar versão” permanente sem requisito novo.

Snapshot histórico, instância de conteúdo privado na ficha, materialização de versão de template e fila offline são artefatos diferentes com ciclo de vida e permissões próprias. A existência de um deles não substitui os outros.

### Condições ativas e conteúdo inserido

- Alteração aceita de condição ativa é alteração da ficha: participa de `sheet_revision` e autoria. Não existe versão independente da condição no modelo atual (COND-001/002; CHAR-002; SAVE-002/004).
- Definição privada inserida em ficha é instância/snapshot distinto da entrada na biblioteca privada e do snapshot histórico. Alterar a origem não reescreve a instância existente (CONTENT-003/004).
- Política para referências a versões de conteúdo oficial já inseridas e atualizações explícitas permanece pendente em DECISION-021/037; não deduzir migração a partir de `content_version`.
- `ruleset_version`, `content_version`, `template_version` e `sheet_revision` continuam eixos independentes; nenhum deles transforma uma regra descritiva em automação.

## Optimistic concurrency — proposta

Enviar baseRevision + commandId + alteração; servidor autentica/autoriza e compara revisão dentro da mesma transação que modifica e incrementa. Se divergir, retornar conflito sem sobrescrever. Gravar autoria e snapshot conforme política fechada. Retry com o mesmo commandId não deve aplicar compra/gasto duas vezes.
Não implementar UPDATE de todo estado sem controle. Realtime poderá avisar revisão nova, mas não resolve conflito nem substitui transação. Formato do comando/patch e merge são pendentes, não ADR aceito.

## Autosave e offline

Estados: clean, dirty, saving, offline, error. Mutação gera dirty. Enquanto houver pendência, tentar a cada 10 s. Sem dirty, nenhum request. Resposta bem-sucedida só confirma o que foi enviado; se houver nova edição durante saving, manter pendência.
Offline persiste em IndexedDB e sincroniza em ordem quando conexão retorna. Gravar fila durável antes de sinalizar proteção local. Sobreviver a fechamento é requisito; quotas/remoção do armazenamento pelo browser precisam ser comunicadas na implementação. Proteção local e falhas de persistência são DECISION-038.
Logout, troca de usuário, permissão revogada e conta desabilitada não podem reatribuir comandos. Política de fila, retenção local e resolução humana de conflito exigem DECISION-007/009/030/038. Escopo da ordenação e idempotência permanecem propostas até SPEC-013/016 fecharem os mecanismos.
