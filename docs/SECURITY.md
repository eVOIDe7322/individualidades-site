# Segurança

Fonte: Produto §35 para SEC-001–009. Demais controles são diretrizes técnicas propostas para SPEC-014; não ampliam permissões administrativas de produto.

| ID | Regra mínima aceita |
| --- | --- |
| SEC-001 | Autorização nunca depende somente do frontend. |
| SEC-002 | Dados privados devem utilizar RLS. |
| SEC-003 | owner_id deve ser validado no banco; nas fichas, validar relação de membros em vez de owner único. |
| SEC-004 | Senhas nunca são armazenadas em plaintext. |
| SEC-005 | Tokens persistentes devem ser revogáveis. |
| SEC-006 | Service Role Key nunca chega ao browser. |
| SEC-007 | Biblioteca privada não pode ser retornada a outro usuário sem regra explícita. |
| SEC-008 | APIs pagas nunca são chamadas diretamente pelo cliente. |
| SEC-009 | Operações privilegiadas passam por validação server-side. |

## Controles propostos

| ID | Controle | Verificação futura |
| --- | --- | --- |
| SEC-010 | Conta ACTIVE + allowlist válida conferidas em operações protegidas, inclusive com sessão anterior à revogação. | Conta desabilitada com JWT ainda válido não lê/escreve |
| SEC-011 | user_metadata editável não decide autorização; claims antigas não sustentam sozinhas revogação imediata. | Tentativa de autoelevação e token antigo |
| SEC-012 | RLS e grants explícitos em tabelas expostas; UPDATE valida linha antiga e nova. | IDOR, troca de dono, INSERT forjado, SELECT necessário |
| SEC-013 | Privilégio mínimo em RPC/views/functions; revisar search_path, EXECUTE, SECURITY DEFINER e acesso por anon. | Invocação direta e auditoria de privilégios |
| SEC-014 | Logs não contêm senhas, secrets ou tokens de sessão de links. | Revisão de erros, logs e telemetry |
| SEC-015 | Filas/cache locais separados por identidade; revogação impede sincronização não autorizada. | Troca de conta/offline/replay |
| SEC-016 | Exclusão e operações compostas são autorizadas novamente no servidor e auditadas atomicamente. | Nome forjado, caller sem papel, retry |
| SEC-017 | Quotas/rate limit e contabilidade de chamadas pagas ocorrem antes do provedor. | Sem permissão/quota não chama API externa |
| SEC-018 | Migrations/seeds/testes usam LOCAL; não resetar produção. | Guardas de ambiente e CI sem secrets produtivos |
| SEC-019 | Tokens de link com escopo/expiração/revogação e proteção contra tentativa de senha. | Revogado/expirado/senha errada falham |
| SEC-020 | Texto livre não vira HTML executável ou comando de regra; renderização segura. | Conteúdo hostil e XSS |

## Auth e allowlist

Before User Created Hook é candidato para barrar criação não autorizada; não basta para bloquear conta existente. Operações Data API, RPC e Edge devem respeitar allowlist e estado atual sem confiar só em claim desatualizada. Fluxo de email/senha, vínculo OAuth e normalização de email precisam de SPEC-004.
Não habilitar cadastro público para simplificar bootstrap. Primeiro admin e recuperação de acesso são pendências.

### Evidência do RQ-002

Auth local está desabilitada; `.env.example` não contém valores secretos; o bundle técnico não gera source maps nem contém service role/chaves pagas. `db:reset` e `db:types` exigem `project_id = individualidades-site`, ausência de `supabase/.temp/project-ref` e API URL `http://127.0.0.1:54321` ou `http://localhost:54321`; os comandos do CLI usam `--local`. Isso protege somente as operações do bootstrap local e não substitui autorização/RLS de produto.

Supabase Auth usa access tokens JWT curtos e refresh tokens. Revogar refresh token impede renovação futura, mas token já emitido pode continuar válido até expirar; verificar sessão atual em operações sensíveis se uma janela de acesso residual não for aceitável. Não usar user_metadata para papéis; conferir origem e atualidade de claims. As referências consultadas e opções estão em [SPEC-014](spec/SPEC-014.md), [SPEC-004](spec/SPEC-004.md) e [SOURCES](SOURCES.md).

## Limites e ameaça

Principais riscos: IDOR entre fichas, leitura da biblioteca alheia via snapshot/JOIN, owner removido indevidamente, link permanente após revogação, replay offline, sobrescrita concorrente e secrets em VITE_*. A matriz PERMISSIONS e testes negativos são pré-condição para RLS.
Remoção definitiva de conta com fichas de múltiplos owners, backups e retenção legal exigem política; não apagar cascatas por inferência.
