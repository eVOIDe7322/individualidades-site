# Roadmap de alto nível

Candidatos, **não RQs funcionais fechados**. Nenhum número reserva sequência equivalente aos RQs externos do Penpot. Cada entrega será vertical e menor conforme SPEC; não dividir artificialmente frontend/backend.

| Épico | Capacidade provável | Gates e saídas esperadas |
| --- | --- | --- |
| EPIC-BOOTSTRAP | [RQ-002 técnico concluído na branch dedicada](rq/RQ-002-technical-bootstrap.md); integração/review ainda fora desta branch documental | Bootstrap concluído sem UI final; revisar/integrar pela governança Git antes de considerar disponível na main |
| EPIC-ACCESS | Login restrito, allowlist, estado e bootstrap administrativo; RQ depende do review/integrate do RQ-002 e da conclusão técnica de SPEC-004 | Recorte inicial candidato: criar/entrar em conta autorizada, validar allowlist e estado no servidor, procedimento controlado para primeiro admin e recuperação. Não incluir gestão de fichas/membros, exclusão definitiva da conta, compartilhamento ou fila offline sem ampliar o escopo e fechar seus gates. DECISION-018/019 foram fechadas em 2026-10-24; especificar/ensaiar em LOCAL OAuth/email-senha, revogação, reconciliação de identidade e falha segura, incluindo testes negativos. Criar RQ vertical após integração do bootstrap e SPEC-004 demonstrar os fluxos. DECISION-020 só bloqueia se exclusão definitiva entrar; DECISION-030 só bloqueia se o RQ alterar comportamento offline. |

## Gate detalhado do próximo RQ candidato

EPIC-ACCESS é uma capacidade candidata, não autorização para escolher uma das opções em aberto. Antes de criar o RQ, registrar evidência de cada item aplicável:

| Gate | Evidência de prontidão | Bloqueia o recorte inicial? |
| --- | --- | --- |
| Provisionamento e identidade (DECISION-018) | Política híbrida definida em AUTH-004/005 e ACCESS-005; compatibilidade técnica demonstrada em LOCAL, incluindo email com caixa/espaço, aliases não normalizados, conta existente, email não confirmado, revogação e falha fechada | Sim — gate técnico |
| Primeiro System Admin (DECISION-019) | Procedimento one-shot de operador definido em ACCESS-006; execução e recuperação ensaiadas em LOCAL, com validação de projeto/alvo/ator e auditoria | Sim — gate técnico |
| Matriz de acesso (SPEC-006) | Ações do RQ limitadas a autenticação, acesso ao app e bootstrap administrativo têm atores autorizados/negados explícitos; admin não recebe ownership por implicação | Sim |
| Falha e revogação | Indisponibilidade do verificador falha fechada; comportamento de sessões/tokens existentes corresponde à garantia decidida em DECISION-018 e aos controles de SPEC-014 | Sim |
| Desativação/exclusão (DECISION-020) | Definir efeito sobre ownership, dados e compartilhamentos | Não, se o RQ cobrir somente ACTIVE/DISABLED e excluir remoção definitiva |
| Dados offline (DECISION-030) | Definir limpeza/rejeição de fila após revogação, troca de conta ou remoção de membro | Não, se o RQ não persistir nem sincronizar edições offline |
| Template, Owner inicial e ficha | TEMPLATE-004/CHAR-006 resolvidas; aprovação visual (DECISION-024) e representação de versão (DECISION-036) fechadas no RQ de criação | Não para autenticação isolada; sim antes de incluir criação de ficha |

O resultado é um gate verificável para decompor o RQ sem incluir capacidades apenas por estarem próximas no produto. O RQ deve manter suas exclusões explícitas e vincular cada gate não aplicável à decisão que o desbloqueará em capacidade posterior.
| EPIC-TEMPLATES | Template oficial versionado e criação da ficha | SPEC-005/006/008/012; origem e owners iniciais fechados |
| EPIC-SHEET | Casca fiel e campos de ficha; persistência revisionada/offline | SPEC-005/012/013/017; CALCs específicos reconciliados; acesso seguro |
| EPIC-CONTENT | Biblioteca privada, oficial, editores e snapshots | SPEC-009/010/011; privacidade/RLS e sem propagação silenciosa |
| EPIC-ABILITIES | Base/Individualidade e recursos | SPEC-003/011/017; manual vs automático validado |
| EPIC-OPTIONS | Talentos, especialização, Estilos e habilidades | Catálogos verificados, escolhas/requisitos e escopo de automáticos fechados |
| EPIC-TECHNIQUES | Registro em etapas e orçamento de construção | Domínio Técnica validado, limites e fórmulas aprovados; não usar exemplos como regras |
| EPIC-SHARING | Membros/links protegidos e revogação | SPEC-006/007 e decisões de anônimo/cookies/lixeira |
| EPIC-HISTORY | Histórico, restauração, lixeira e exclusão | SPEC-005/012/014; auditoria/retenção/permissões fechadas |
| EPIC-RELEASE | Hardening visual/segurança e produção | SPEC-018/019, hosting por ADR, checks reproduzíveis e rollback |

IA paga, export/import e migração de template ficam fora dos primeiros RQs até especificação explícita. Admin de conteúdo usa os mesmos editores quando fizer sentido, não uma segunda implementação visual.
