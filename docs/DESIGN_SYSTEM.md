# Design System e estado do Penpot

Separação arquitetural de 2026-10-26: o inventário legado abaixo é RPG System: Individualidades / Sheet UI: Character Sheet. Na tarefa posterior de Design Architecture foi criada a página separada **CORE PLATFORM / APP SHELL** (ef0556d9-3493-80a9-8008-d9db5e373f65), com 56 boards Core, incluindo login/recuperação, Foundations, componentes, Drive, editor e Admin. O usuário aprovou em 2026-10-27 as propostas visuais existentes do Core e das fichas de Individualidades, dentro dos viewports registrados em DECISION-015/016. [Relatório e acesso ao Core](CORE_UX_DESIGN_ARCHITECTURE.md), [comentários Core](core/PENPOT_NOTES.md) e [inventário](sources/core-platform-design-architecture-2026-10-26.json). As páginas anteriores foram preservadas. A aprovação visual não estabelece baseline nem aprova operação de backend.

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
Cada referência aprovada deve ter file/page/node, estado, viewport, densidade, fonte/carregamento e screenshot. Baselines determinísticas sem rede/dados voláteis; tolerância justificada por diferença, não aumentada para esconder regressão. A aprovação visual atual está registrada em DECISION-024; a baseline ainda não está pronta.
Radix para comportamento acessível, CSS Modules para componente, CSS Variables para tokens. Sem fontes/cores inventadas ou tema pronto.
Responsividade e viewports do Core foram aprovados para o escopo atual em DECISION-015/016; mobile completo continua fora do escopo visual. Formulário contextual de condição e catálogo funcional de Estilos permanecem pendentes. A extração completa de tokens e screenshots oficiais de baseline ainda não foram concluídas.

## Verificação MCP somente leitura — 2026-10-24

O MCP confirmou o arquivo `Novo arquivo 2` (`db879e1e-2a0e-810a-8008-d4337802dd47`), revisão observada 249, e página atual `04 — Experiments` (`ebd0af5f-910d-80f4-8008-d45c69a7c160`). As sete páginas retornadas correspondem ao inventário anterior. A revisão é uma observação desta consulta, não uma afirmação de que o arquivo permaneceu inalterado após a captura.

A biblioteca local expôs 32 componentes, sem entradas de cores ou tipografias e sem tokens retornados pela API consultada. Isso descreve a biblioteca local/API no momento da leitura, não prova ausência de cores ou tipografia aplicadas diretamente aos elementos dos boards. Não foi feita extração completa de estilos visuais. Nenhum dado ou elemento foi modificado.

O inventário do board `04 — Experiments` contém boards de ficha e componentes variados; páginas `01 — Foundations`, `02 — Components`, `03 — Page Templates`, `05 — Approved Pages` e `06 — Assets` permanecem fontes distintas por finalidade. As dimensões registradas são dimensões dos boards. A ficha e seus formulários continuam classificados como `REVIEW` até aprovação explícita por capacidade. Os JSON datados de 2026-10-23 preservam o inventário de boards da captura anterior; esta consulta não os substitui nem atualiza seus conteúdos.

Revalidação MCP somente leitura em 2026-10-24: página atual com 72 boards de nível superior; foram confirmados os boards de Ficha geral, Selecionar condição, Criar condição, Damage defenses e Resource temporary, todos com sufixo `Review`. As threads de condições seq. 19, 20 e 176–178 estão disponíveis e abertas na Ficha geral; detalhes e transcrições em [PENPOT_NOTES](PENPOT_NOTES.md). Arquivo, página e revisão observados estão registrados em [CONDITIONS](book/CONDITIONS.md). Nada foi modificado no Penpot.

## Decisões de documentação para SPEC-017

Aplicar estados `CAPTURED`, `REVIEW`, `PENDING` e `APPROVED` por capacidade/frame. Só `APPROVED` com evidência explícita pode originar baseline visual. Token observado não vira token oficial sem origem e aprovação; componente local existente também não significa componente pronto para o produto. Pendências e gates são detalhados em [SPEC-017](spec/SPEC-017.md) e [OPEN_DECISIONS](OPEN_DECISIONS.md).
