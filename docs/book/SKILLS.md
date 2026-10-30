# Mapeamento focado — perícias

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Status: extração textual e conferência visual das páginas físicas 96–97 (seção 6.1), cruzadas com os comentários PENPOT-010–013. O lote cobre §6.1 e não certifica o capítulo 6 para implementação.

Fonte primária: [Individualidades.pdf](../../references/Individualidades.pdf), seção 6.1, pp. 96–97; edição/hash em [SOURCES](../SOURCES.md). Conceito de catálogo em BOOK-039 ([INVENTORY](INVENTORY.md)). Comportamento de interface nos comentários [PENPOT-010–013](../PENPOT_NOTES.md).

## Conceito e relação

O livro define perícia como capacidade desenvolvida pelo personagem. Para uma perícia treinada, soma-se Proficiência ao atributo correspondente. O total exibido não inclui o d20; rolar dado é parte de um teste quando a ação exigir. Uma perícia permanece uma linha/registro conceitual com estado de treinamento próprio e bônus manual `Outros` conforme Penpot.

O texto extraído das duas páginas traz 23 nomes distintos. “Acrobacia” aparece novamente no topo da página 97 como continuação visual da lista; não é uma 24ª perícia. O próprio comentário PENPOT-011 exige 23 controles independentes.

## Lista extraída

| Perícia | Atributo indicado | Definição resumida pelo livro | Página física | Referência |
| --- | --- | --- | ---: | --- |
| Acrobacia | VEL | Equilíbrio, fuga de agarrões/amarras e manobras para evitar quedas; redução de dano depende de habilidades aplicáveis. | 96–97 | BOOK-039; PENPOT-010 |
| Atletismo | FOR | Corrida, escalada, natação e saltos. | 96 | BOOK-039; PENPOT-010 |
| Atuação | CAR | Representação, performance e expressão artística. | 96 | BOOK-039; PENPOT-010 |
| Diplomacia | CAR | Influência social e controle de multidões. | 96 | BOOK-039; PENPOT-010 |
| Enganação | CAR | Mentiras, falsificações e disfarces. | 96 | BOOK-039; PENPOT-010 |
| Esquiva | VEL | Desvio de ataques. | 96 | BOOK-039; PENPOT-010/011 |
| Fortitude | CON | Vigor e resistência física. | 96 | BOOK-039; PENPOT-010/011 |
| Furtividade | VEL | Ocultação, movimento silencioso e perseguição discreta. | 96 | BOOK-039; PENPOT-010 |
| História | INT | Conhecimento do passado e atual do mundo. | 96 | BOOK-039; PENPOT-010 |
| Iniciativa | VEL | Velocidade de reação no início do combate. | 96 | BOOK-039; PENPOT-010/011 |
| Inspiração | CAR | Atos que motivam outras pessoas. | 96 | BOOK-039; PENPOT-010 |
| Intimidação | CAR | Ameaças, medo e coerção. | 96 | BOOK-039; PENPOT-010 |
| Investigação | INT | Dedução e obtenção de informações. | 96 | BOOK-039; PENPOT-010 |
| Luta | TEC | Capacidade de combate. | 96 | BOOK-039; PENPOT-010 |
| Medicina | INT | Tratamento de ferimentos, doenças e venenos. | 97 | BOOK-039; PENPOT-010 |
| Percepção | INT | Detecção de pessoas, objetos etc. | 97 | BOOK-039; PENPOT-010 |
| Previsão | TEC | Antecipação de ações de oponentes. | 97 | BOOK-039; PENPOT-010 |
| Provocação | CAR | Provocações e ofensas. | 97 | BOOK-039; PENPOT-010 |
| Reflexo | VEL | Reação a técnicas, explosões e ameaças súbitas. | 97 | BOOK-039; PENPOT-010 |
| Sobrevivência | INT | Orientação, caça e identificação de perigos naturais. | 97 | BOOK-039; PENPOT-010 |
| Tática | INT | Planejamento e decisões em combate. | 97 | BOOK-039; PENPOT-010 |
| Tecnologia | INT | Uso de máquinas e mecanismos. | 97 | BOOK-039; PENPOT-010 |
| Vontade | POD | Concentração e força de vontade. | 97 | BOOK-039; PENPOT-010 |

## Regras e comportamento indicado

- O número de perícias treinadas na criação é `5 + Inteligência`, além das duas escolhas de resistências feitas conforme seção 2.3. As demais opções da lista de resistências podem ser escolhidas normalmente entre as perícias iniciais. Fonte: Livro §6.1, p. 96; BOOK-039. A regra foi conferida visualmente aqui; o requisito de criação ainda deve manter rastreabilidade cruzada com §2.3.
- Treinamento vale para todos os usos daquela perícia; recebê-lo novamente não soma Proficiência uma segunda vez. Fonte: Livro §6.1, p. 96; BOOK-039.
- PENPOT-010 declara o atributo uma referência ao valor atual, não outro número independente; também aponta Resistências e Iniciativa como perícias.
- PENPOT-011 indica um controle de treinamento independente por cada uma das 23 perícias.
- PENPOT-012 indica entrada numérica assinada `Outros` por linha; agrega o total manual pertinente, sem origem editável nem repetir bônus já computados.
- PENPOT-013 indica total exibido como atributo atual + Proficiência se treinada + bônus automáticos aplicáveis + `Outros`. O total é leitura, não inclui 1d20, e não aplica efeitos manuais automaticamente.
- A intenção do Penpot para calcular total está registrada em CALC-105, mas o cálculo permanece `DESIGN_INDICATED / NOT_IMPLEMENTATION_READY` até validar arredondamento, exceções, bônus aplicáveis, condições e casos-limite.

## Persistência candidata e limites

Conceitos estruturados: catálogo das 23 perícias, vínculo da perícia ao atributo, estado de treinamento por personagem e `Outros` manual por perícia. Isso é análise conceitual, não modelo físico. Não há base aqui para criar tabela, enum de banco ou catálogo executável.

O texto do livro não estabelece automação de todos os usos de perícia, testes, rolagens ou efeitos situacionais. O Livro do Mestre é citado para criação de NPC em outro trecho, não utilizado para completar esta lista. Habilidades, Talentos ou condições podem alterar usos; somente fonte individual validada e automação explicitamente indicada podem ser consideradas por cálculo.

## Pendências e evidência

- Para um RQ de criação, cruzar as escolhas de resistências e atributos com §2.3 nas páginas 8–12, sem presumir contagem ou seleção além do texto confirmado.
- Revisar exceções de treinamento concedidas por opções/efeitos apenas nos lotes pertinentes ao RQ.
- CALC-105 precisa de entradas/saída e casos-limite validados antes de implementação.

Evidência visual: pp. 96–97 confirmam a tabela em duas páginas, o cabeçalho de continuação “Acrobacia” no alto da p. 97 e os atributos/descrições das 23 linhas distintas. A p. 96 confirma o treinamento `5 + Inteligência`, duas escolhas de resistência conforme §2.3, treinamento sem duplicação de Proficiência e texto de opções restantes. A conferência visual valida transcrição/layout, mas não fecha `CALC-105` nem automatiza rolagens ou efeitos.
