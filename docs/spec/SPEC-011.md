# SPEC-011 — Ruleset Mapping

Status: DRAFT — mapeamento incremental. Criação/progressão registrada em leitura textual e visual; Talentos tiveram somente varredura estrutural e continuam sem catálogo.

## Objetivo

Continuar inventário sistemático do livro por capítulo.

## Entradas

PDF/hash, book/README, CALCULATIONS. Fontes são datadas em [SOURCES](../SOURCES.md).

## Saídas

Inventário, catálogos e ambiguidades verificáveis.

## Dependências

SPEC-001; iterativa com SPEC-002/003.

## Critério de conclusão

Capítulos do RQ lidos e fontes/classificações revisadas; cobertura explícita.
Registrar evidências, decisões encerradas e testes/casos de aceite. Pendência não relacionada pode continuar aberta; pendência que muda comportamento desta capacidade bloqueia seu RQ.

## Base conhecida e trabalho restante

Decisões explícitas estão em [BUSINESS_RULES](../BUSINESS_RULES.md), com limites em [OPEN_DECISIONS](../OPEN_DECISIONS.md). O lote de criação e evolução está em [CHARACTER-PROGRESSION](../book/CHARACTER-PROGRESSION.md), com fontes por seção/página e ressalvas sobre visualização e automação. Isso cobre somente texto das páginas 8–19; não fecha catálogo, fórmulas, schema ou todo o capítulo.

### Lote textual concluído: criação e progressão inicial

- Páginas físicas 8–17, §§2.1–2.5: conceito de personagem, sete atributos e limites, distinção protagonista/NPC, alcance por atributo, seis Variantes, PV/PE, movimento, personalidade e Objetivo.
- Páginas físicas 18–19, §§3.1–3.4: níveis/XP/proficiência, progressão de escolhas e estrutura geral dos Talentos.
- Páginas físicas 20–29, §3.4: varredura textual estrutural confirma catálogo de 75 opções e subseção de 18 Talentos de Exploração e Convivência; não houve transcrição ou revisão individual das opções.
- Rastreabilidade já ligada a BOOK-007–018, PENPOT-002/003/004/005/006/008/009/015/018, CALC-101/102/104/107/111 e DECISION-026/028/033.
- Revisão visual das páginas renderizadas 8–19 confirmou fórmulas/tabela resumidas no mapa e eliminou a pendência de ordenação visual.
- Pendências: revisão visual das páginas 20–29 se um RQ depender do catálogo, extração detalhada somente para opções necessárias e mecânicas de NPC ausentes no Livro do Mestre.
- Limite da evidência: conferir a representação visual não equivale a validar mecanicamente todos os efeitos; cálculos continuam `NOT_IMPLEMENTATION_READY` conforme `CALCULATIONS.md`.

Nenhuma regra executável foi criada. Fórmulas descritas pelo livro só podem tornar-se cálculos automáticos após indicação visual/especificação explícita, resolução das ambiguidades e ficha CALC validada.
