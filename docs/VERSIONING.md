# Versionamento, salvamento e conflitos

Regras VERSION-001–003, SAVE-001–004 e TEMPLATE-002/003. Proposta técnica sujeita a SPEC-012/013; sem schema implementado.

| Identificador | Significado | Mudança |
| --- | --- | --- |
| template_version | Versão da estrutura/template da qual a ficha nasceu | Publicar template novo; migrar ficha apenas explicitamente |
| character_revision | Revisão concorrente da ficha, sem relação com nível RPG | Escrita atômica confirmada |
| ruleset_version | Edição das regras utilizadas | Nova edição aprovada; não migrar silenciosamente |
| schema_version | Versão do formato persistido/payload | Migração técnica compatível |
| content_version | Versão de uma definição de catálogo | Publicar alteração da definição |

Os formatos (inteiro/semver/identificador) ainda serão definidos. Migration timestamp do banco não substitui schema_version do payload.
Snapshots guardam character_id, revisão, created_at e created_by_user_id. Autoria do usuário efetivo deve permanecer auditável. Retenção de aproximadamente 30 dias; frequência, limpeza, restauração e limites pendentes. Sem “fixar versão” permanente.

## Optimistic concurrency — proposta

Enviar baseRevision + commandId + alteração; servidor autentica/autoriza e compara revisão dentro da mesma transação que modifica e incrementa. Se divergir, retornar conflito sem sobrescrever. Gravar autoria e snapshot conforme política fechada. Retry com o mesmo commandId não deve aplicar compra/gasto duas vezes.
Não implementar UPDATE de todo estado sem controle. Realtime poderá avisar revisão nova, mas não resolve conflito nem substitui transação. Formato do comando/patch e merge são pendentes, não ADR aceito.

## Autosave e offline

Estados: clean, dirty, saving, offline, error. Mutação gera dirty. Enquanto houver pendência, tentar a cada 10 s. Sem dirty, nenhum request. Resposta bem-sucedida só confirma o que foi enviado; se houver nova edição durante saving, manter pendência.
Offline persiste em IndexedDB e sincroniza em ordem por ficha quando conexão retorna. Gravar fila durável antes de sinalizar proteção local. Sobreviver a fechamento é requisito; quotas/remoção do armazenamento pelo browser precisam ser comunicadas na implementação.
Logout, troca de usuário, permissão revogada e conta desabilitada não podem reatribuir comandos. Política de fila, retenção local e resolução humana de conflito exigem DECISION-REQUIRED.
