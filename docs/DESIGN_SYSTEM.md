# Design System e estado do Penpot

Fonte visual: [Penpot Individualidades](https://design.penpot.app/#/workspace?team-id=8af72ccb-2daf-802c-8008-d373475639b9&file-id=db879e1e-2a0e-810a-8008-d4337802dd47&page-id=ebd0af5f-910d-80f4-8008-d45c69a7c160&layout=layers).
Arquivo “Novo arquivo 2”; página conectada “04 — Experiments”. Captura em 2026-10-23, sem mutações.

## Estado observado

7 páginas inventariadas. “01 — Foundations” contém fundação editorial 6x9; “02 — Components” contém dois boards editoriais aprovados por nome; “03 — Page Templates” tem 9 protótipos editoriais. “05 — Approved Pages” está sem boards de topo.
A ficha web e seus modais estão em Experiments, com sufixo Review. Isso não comprova aprovação. Não importar dimensões do livro 6x9 como breakpoints da SPA.

Inventário completo com IDs em [JSON de páginas](sources/penpot-pages-2026-10-23.json) e dimensões dos boards de Experiments em [captura](sources/penpot-inventory-2026-10-23.json). Comentários em [PENPOT_NOTES](PENPOT_NOTES.md).

## Referências centrais

| Área | Board ID | Dimensão do board; não viewport de browser |
| --- | --- | --- |
| Ficha geral | 1078c1b9-eb75-8020-8008-d56a0759c8bb | 1280 × 1920 |
| Individualidade | 1078c1b9-eb75-8020-8008-d56a0c158e46 | 1280 × 2000 |
| Evolução/equipamento | 1078c1b9-eb75-8020-8008-d56a1153f622 | 1280 × 1664 |
| Técnicas | 1078c1b9-eb75-8020-8008-d56d29be0382 | 1280 × 1136 |
| Talentos Emissora | 478b36c0-ebbf-80ef-8008-d576f5da5c6a | 1280 × 2576 |
| Talentos Transformação | 478b36c0-ebbf-80ef-8008-d576fac1633a | 1280 × 2576 |
| Talentos Mutante | 478b36c0-ebbf-80ef-8008-d576fff8ae98 | 1280 × 2576 |
| Handoff | 1078c1b9-eb75-8020-8008-d56a02a7ef7a | 1280 × 1960 |

## Entrega futura da SPEC-017

Extrair tokens, famílias/pesos/fontes licenciadas, cores, espaçamento, grids, bordas, estados, inputs, ícones/assets, componentes e breakpoints. Registrar token → node → CSS variable → componente React → teste visual.
Cada referência deve ter aprovação explícita, file/page/node, estado, viewport, densidade, fonte/carregamento e screenshot. Baselines determinísticas sem rede/dados voláteis; tolerância justificada por diferença, não aumentada para esconder regressão.
Radix para comportamento acessível, CSS Modules para componente, CSS Variables para tokens. Sem fontes/cores inventadas ou tema pronto.
Responsividade, viewports, formulário contextual de condição e catálogo funcional de Estilos permanecem pendentes. Não há extração completa de tokens nem screenshots oficiais aprovados nesta fase.
