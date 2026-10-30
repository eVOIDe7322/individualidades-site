# Individualidades — primeiro módulo oficial

**Fonte atual:** [edição recebida em 2026-10-28 e limites de cobertura](CURRENT_RULESET.md). As descrições abaixo que citam Emissora/Transformação/Mutante como especializações ou Estilo de Domínio pertencem à edição histórica; o primeiro Template usa Ofensiva/Tática/Suporte e Enfoques.

Scope: SYSTEM/INDIVIDUALIDADES. Identificador conceitual estável: `individualidades`. O módulo é desenvolvido no código e não é plugin instalado pelo usuário.

O módulo conhece personagem (`sheet_type = character` como classificação conceitual inicial), atributos, perícias, Talentos, Técnicas, Individualidades/Base, equipamento, condições, progressão, PI/PT/PE/PV e regras específicas. Define conteúdo, templates internos, validações, cálculos aprovados e renderer da ficha; consome as APIs públicas do Core para operações genéricas.

| Responsabilidade | Fonte / destino |
| --- | --- |
| Mecânicas | [Livro preservado](../../../references/Individualidades.pdf), [mapa BOOK](../../book/README.md) |
| Domínio específico | [Mapa do módulo](DOMAIN_MODEL.md), SPEC-003/011; código futuro em packages/domain/src/systems/individualidades |
| Vocabulário | [Glossário do módulo](GLOSSARY.md) |
| Sheet UI | Penpot atual: RPG System Individualidades; Sheet UI Character Sheet; [notas formais](../../PENPOT_NOTES.md) |
| Tipos de conteúdo | Catálogos e prontidão em SPEC-009; não criar enum global |
| Automação | [CALCULATIONS](../../CALCULATIONS.md); fórmulas só com design/SPEC/CALC validados |
| Frontend futuro | apps/web/src/features/systems/individualidades; React fora do pacote domain |

O módulo não implementa Auth, sharing, RLS geral, histórico, lixeira ou fila offline próprios. Descrições como “PV 24 → 17” podem enriquecer uma revisão do Core, sem substituir identidade/autoria ou autorização.

As pastas legadas `docs/book/`, `docs/sources/` e `references/Individualidades.pdf` permanecem por compatibilidade com links, hashes, scripts e evidências; pertencem semanticamente a este módulo. Sua manutenção não coloca o livro no Core. A futura mudança física para references/individualidades deve ser uma operação rastreada, com atualização de referências e hash idêntico.
