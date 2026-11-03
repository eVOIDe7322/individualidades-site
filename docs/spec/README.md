# SPEC roadmap

Mudança prioritária de 2026-10-26: [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md) formaliza Core + módulos. Antes do próximo bootstrap usar [prompt AI First](../BOOTSTRAP_AI_FIRST_PROMPT.md). SPECs conservam IDs e maturidade; Scope explícito delimita o que é Core, sistema ou transversal. O mapa de prioridade abaixo especializa a sequência anterior.

Todas as SPECs permanecem em **DRAFT** em nível geral; maturidade parcial de uma capacidade não aprova as demais. Ciclos de consulta não impedem ordem: SPEC-011 é incremental e realimenta glossário/domínio.

## Estado atual

- RQ-001 de fundação documental está concluído. RQ-002 de bootstrap técnico foi integrado em `main` (`9b83dcc`); este worktree documental continua sem runtime executável. Ver [índice de RQs](../rq/README.md) e [plano de bootstrap](../BOOTSTRAP_PLAN.md).
- SPEC-011 mapeia capítulos 1–10 por lotes, com limites de cobertura e fontes em [book/README](../book/README.md). Isso não valida todo item de catálogo nem fecha automação mecânica para qualquer RQ.
- SPEC-015 contém mapa conceitual de dados e identificadores/relações; modelo físico, tabelas e políticas continuam fora de escopo até o RQ afetado fechar gates.
- SPEC-016 define critérios de seleção de fronteiras, sem endpoints de produto. As propostas visuais atuais de Core e Individualidades estão aprovadas em DECISION-024; SPEC-017 ainda precisa de handoff de tokens, acessibilidade e referência determinística. SPEC-018/019 são critérios planejados, não suites ou pipeline executáveis neste worktree.
- Próxima capacidade preparada: gestão autoral de grants e versões de Template em [SPEC-008](SPEC-008.md). DECISION-062/068–072 foram fechadas; o usuário aprovou visualmente os frames 55–58 somente para desktop 1440×960. RQ-024 está READY FOR IMPLEMENTATION; executar em branch/worktree própria, sem usar a branch RQ-015 ativa.
- EPIC-ACCESS é a próxima capacidade candidata, não um RQ READY: DECISION-018/019 foram resolvidas; permanecem evidências técnicas locais e o recorte pertinente de SPEC-004/006. SPEC-004 registra probes parciais de email/senha e bootstrap de primeiro admin; OAuth, recuperação/revogação administrativa, verificação de operador/projeto e controles de sessão/estado seguem pendentes. [ROADMAP](../ROADMAP.md#gate-detalhado-do-próximo-rq-candidato).

Sequência recomendada: 001 → 002 + primeiro lote 011 → 003 → 004/005/008 → 006 → 007/009/010 → 012 → 013/014 → 015 → 016; 017 e 018 amadurecem junto às capacidades; 019 fecha reprodução/deploy. Implementação só exige subconjunto suficientemente fechado da capacidade, não todas as páginas do livro.

| ID | Nome | Dependências | Critério de conclusão |
| --- | --- | --- | --- |
| [SPEC-001](SPEC-001.md) | Product Scope | Nenhuma | Cada capacidade tem incluído/excluído e fonte; pendências com gate. |
| [SPEC-002](SPEC-002.md) | Glossary | SPEC-001 | Termos de cada capacidade definidos sem sinônimos conflitantes. |
| [SPEC-003](SPEC-003.md) | Domain Map | SPEC-002; SPEC-011 iterativa | Cada entidade/regra tem fonte, relação e classificação de execução. |
| [SPEC-004](SPEC-004.md) | Accounts and Access | SPEC-001/002 | Não autorizado/desabilitado bloqueado no servidor; identidade/vínculo fechados. |
| [SPEC-005](SPEC-005.md) | Sheets | SPEC-003; entrada de SPEC-008 | Criação, edição, lixeira/restauração/exclusão têm invariantes sem owner único. |
| [SPEC-006](SPEC-006.md) | Permissions | SPEC-004/005 | Nenhum ? nas células da capacidade a implementar; cenários negativos definidos. |
| [SPEC-007](SPEC-007.md) | Sharing (histórica; fora do escopo atual) | SPEC-006 | Proposta preservada para referência; não autoriza implementação sem nova decisão de produto (DECISION-017). |
| [SPEC-008](SPEC-008.md) | Templates | SPEC-003/005 | Criação por versão autorizada; grants individuais e autoria exclusiva; publicação imutável e retirada preservando fichas existentes. |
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

## Sequência revisada para multi-RPG

| Ordem | SPECs / saída | Scope / gate |
| --- | --- | --- |
| 1 | SPEC-001/002/003: vocabulário, Sheet, RpgSystem, matriz de fronteiras | CROSS-CUTTING; direção aprovada por ADR-018, funcionalidades DRAFT |
| 2 | SPEC-005/008/009/010/012: proveniência por sistema e isolamento de conteúdo | Core + estrutura específica; sem payload/tabela inventados |
| 3 | SPEC-014/015/016: integridade cruzada, agregados e validação confiável | DECISION-057 seleciona estratégia híbrida; DECISION-058 e o RQ fecham compatibilidade/campos/SQL |
| 4 | Revisar RQ técnico e executar bootstrap AI First adequado à base existente | Sem funcionalidade final; checks de imports/runtimes/contratos conforme RQ READY |
| 5 | SPEC-004/006/007/013: acesso, colaboração e sincronização genéricos | CORE; gates anteriores continuam por capacidade |
| 6 | SPEC-011 + partes específicas de SPEC-003/009/017: primeiro módulo Individualidades | Livro/Penpot apenas do módulo; CALCs e visual aprovados por capacidade |
| Contínua | SPEC-017/018/019: shell visual separado, validação e reprodução | Sem baseline ou pipeline multi-RPG alegados como concluídos |

Não iniciar novo RPG ou engine para comprovar extensibilidade. RQ-004 executou o bootstrap multi-RPG. RQ-003 segue no fluxo de acesso. RQ-005 alcançou READY para criação por Template em 2026-10-28; [contrato](../core/SHEET_CREATION_CONTRACT.md), DECISION-063 e fonte atual fecham o recorte. A execução começa no domínio/contratos e depende de integrar RQ-003 para persistência e UI.

Execução em 2026-10-28: RQ-005 IN PROGRESS com domínio/contratos e CALC-122 implementados e base de acesso incorporada por snapshot. Persistência, RLS, operação idempotente e UI de criação ainda não foram implementados.

## Implementação consolidada — 2026-10-29

O roteiro acima conserva a sequência histórica. Acesso local RQ-003 e recortes RQ-005 a RQ-013 estão implementados, incluindo criação/edição, catálogos e apresentação de cálculos. As suites técnicas e locais existem e foram exercitadas; SPECs futuras e operação hospedada não são promovidas por essas provas. Status/evidências atuais no [índice de RQs](../rq/README.md) e [integração](../INTEGRATION_MAIN.md).
