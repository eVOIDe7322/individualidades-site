# Roadmap de alto nível

Candidatos, **não RQs funcionais fechados**. Nenhum número reserva sequência equivalente aos RQs externos do Penpot. Cada entrega será vertical e menor conforme SPEC; não dividir artificialmente frontend/backend.

| Épico | Capacidade provável | Gates e saídas esperadas |
| --- | --- | --- |
| EPIC-BOOTSTRAP | [RQ-002 técnico em DRAFT](rq/RQ-002-technical-bootstrap.md), ambiente reproduzível | BOOTSTRAP_PLAN, SPEC-014/018 fechadas para este escopo; SPA técnica/strict/lint/testes/CI/Supabase local sem UI final |
| EPIC-ACCESS | Login restrito, allowlist, estado e administração inicial | SPEC-004/006/014/015/016; primeiro admin; enforcement e casos negativos |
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
