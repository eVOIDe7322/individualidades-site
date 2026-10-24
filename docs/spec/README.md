# SPEC roadmap

Todas as SPECs estão em **DRAFT**; a tarefa atual apenas estabelece estrutura e entradas conhecidas. Não alegar aprovação de escopo ainda pendente. Ciclos de consulta não impedem ordem: SPEC-011 é incremental e realimenta glossário/domínio.

Sequência recomendada: 001 → 002 + primeiro lote 011 → 003 → 004/005/008 → 006 → 007/009/010 → 012 → 013/014 → 015 → 016; 017 e 018 amadurecem junto às capacidades; 019 fecha reprodução/deploy. Implementação só exige subconjunto suficientemente fechado da capacidade, não todas as páginas do livro.

| ID | Nome | Dependências | Critério de conclusão |
| --- | --- | --- | --- |
| [SPEC-001](SPEC-001.md) | Product Scope | Nenhuma | Cada capacidade tem incluído/excluído e fonte; pendências com gate. |
| [SPEC-002](SPEC-002.md) | Glossary | SPEC-001 | Termos de cada capacidade definidos sem sinônimos conflitantes. |
| [SPEC-003](SPEC-003.md) | Domain Map | SPEC-002; SPEC-011 iterativa | Cada entidade/regra tem fonte, relação e classificação de execução. |
| [SPEC-004](SPEC-004.md) | Accounts and Access | SPEC-001/002 | Não autorizado/desabilitado bloqueado no servidor; identidade/vínculo fechados. |
| [SPEC-005](SPEC-005.md) | Characters | SPEC-003; entrada de SPEC-008 | Criação, edição, lixeira/restauração/exclusão têm invariantes sem owner único. |
| [SPEC-006](SPEC-006.md) | Permissions | SPEC-004/005 | Nenhum ? nas células da capacidade a implementar; cenários negativos definidos. |
| [SPEC-007](SPEC-007.md) | Sharing | SPEC-006 | Senha/expiração/confiança/revogação e relação com allowlist especificadas. |
| [SPEC-008](SPEC-008.md) | Templates | SPEC-003/005 | Criar somente de versão selecionada; versão nova não altera ficha antiga. |
| [SPEC-009](SPEC-009.md) | Official Content | SPEC-003/011 | Itens implementados têm fonte e política de versão; exemplos não viram catálogo. |
| [SPEC-010](SPEC-010.md) | Custom Content | SPEC-006/009 | Membro vê snapshot sem acessar origem privada; edição não propaga. |
| [SPEC-011](SPEC-011.md) | Ruleset Mapping | SPEC-001; iterativa com SPEC-002/003 | Capítulos do RQ lidos e fontes/classificações revisadas; cobertura explícita. |
| [SPEC-012](SPEC-012.md) | Versioning | SPEC-005/008/010 | Todos os eixos independentes; gatilho e retenção fechados para capacidade. |
| [SPEC-013](SPEC-013.md) | Autosave and Offline | SPEC-006/012 | Edição durante save e dois clientes/offline têm resultado seguro especificado. |
| [SPEC-014](SPEC-014.md) | Security | SPEC-004/006; detalhar por capacidade | Sem autorização só UI; secrets e dados privados com fronteiras demonstráveis. |
| [SPEC-015](SPEC-015.md) | Data Model | SPEC-003/006/012/014 | Cada campo/constraint justificado; nenhuma tabela por inferência de formulário. |
| [SPEC-016](SPEC-016.md) | API Boundaries | SPEC-013/014/015 | Autorização/revisão/idempotência claras; contratos não duplicados. |
| [SPEC-017](SPEC-017.md) | Design System | SPEC-001; SPEC-003/011 para automação | Frames da capacidade aprovados, comentários conciliados e viewport conhecido. |
| [SPEC-018](SPEC-018.md) | Test Strategy | SPEC-001; detalhamento após SPEC-006/017 | Testes positivos/negativos e visual aplicáveis identificados; N/A justificado. |
| [SPEC-019](SPEC-019.md) | Deployment | SPEC-014/018; decisão 010 | Checkout limpo reproduz checks; testes não alcançam produção; hosting por ADR. |

Épicos e gates posteriores: [ROADMAP](../ROADMAP.md). RQ-001 cobre apenas a fundação documental desta tarefa.
