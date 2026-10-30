# Mapeamento focado — criação e evolução de personagem

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Status: leitura textual e revisão visual das páginas físicas 8–19; varredura estrutural da extração textual das pp. 20–29. Fórmulas e tabela das pp. 8–19 foram conferidas nas páginas renderizadas. Catálogo de Talentos não foi transcrito nem revisado opção por opção.

Fontes primárias: [Individualidades.pdf](../../references/Individualidades.pdf), §§2.1–2.5 e 3.1–3.4, PDF pp. 8–19; hash/edição em [SOURCES](../SOURCES.md). Conceitos BOOK-007–018 em [INVENTORY](INVENTORY.md). Comentários Penpot associados em [PENPOT_NOTES](../PENPOT_NOTES.md).

## Criação do personagem — capítulo 2

| Seção / página | Conceito e dados identificados | Tipo e persistência candidata | Automação indicada | Relações e pendências |
| --- | --- | --- | --- | --- |
| 2.1 / 8 | Criação escolhe Variante Pessoal, distribui atributos e escolhe especialização primária: Emissora, Transformação ou Mutante. Nível 1 recebe primeira habilidade básica e Domínio Inicial de um Estilo daquela especialização; ficha é calculada, Base/Fonte/PI são registrados, há 25 PT iniciais, e definem-se personalidade e objetivo. | Entidade e escolhas estruturadas no personagem; identidade de usuário/ficha é domínio de produto separado. | Indicação de cálculo não torna todas as etapas automáticas. | BOOK-007/019/020/021/024/025/028/038; especialização deve ser compartilhada entre abas (PENPOT-004/018). NPCs dependem de Livro do Mestre ausente (DECISION-033). |
| 2.2 / 8–9 | Sete atributos: Força (FOR), Velocidade (VEL), Inteligência (INT), Carisma (CAR), Constituição (CON), Técnica (TEC), Poder (POD). Valor de atributo também é bônus nos testes correspondentes. Todos começam em 1; protagonistas recebem 18 pontos para distribuir. Máximo por atributo: 5 no nível 1 e 10 nos níveis seguintes, contando aumentos de Variante, Talentos e compras com PT; bônus apenas para testes não elevam o atributo. Limites independem de ranks de Individualidade. | Sete valores estruturados; classificação de personagem como protagonista/NPC ainda não é uma decisão de escopo/schema. | Comentário PENPOT-008 indica valores editáveis; não confirma algoritmo de validação/autocompra de bônus. | BOOK-008/009; PENPOT-008; validação e tipo de personagem precisam da SPEC-011/DECISION-033. |
| 2.2 / 9–10 | Alcance de habilidades usa o atributo indicado pela habilidade; fórmulas variam por categoria, mantêm frações, valores negativos contam como zero, e bônus de perícia não alteram alcance. Área e alcance são dimensões distintas. | Valor derivado ligado a habilidade e atributo de origem. | Fórmula do livro não autoriza automação geral. | BOOK-010; exemplos e exceções precisam de extração específica por catálogo; não pertence ao primeiro formulário básico. |
| 2.3 / 10–12 | Seis Variantes: Carismático (+1 CAR e efeito em Popularidade); Poderoso (bônus de PE máximo por nível); Combatente (+1 Luta e benefício de dano desarmado); Robusto (bônus de PV máximo por nível); Estratégico (+1 INT e Tática); Veloz (+2 Esquiva). | Escolha estruturada vinculada a uma definição catalogada/versionada; benefício correspondente é dado de regra, não necessariamente novo campo automático. | Efeitos de Variante devem ser aplicados manualmente conforme UX-002. Máximos PV/PE têm intenção explícita de cálculo no Penpot. | BOOK-011/012/014/016/039; PENPOT-005/006 e UX-002; arredondamento/etapa de cálculo PV/PE em DECISION-028. |
| 2.3 / 10–11 | PV máximos dependem de FOR, CON e nível; PE máximos dependem de CON, POD e nível. Aumentos permanentes são retroativos e ajustam o saldo atual pela mesma diferença do máximo, preservando dano/gasto; temporários são separados. O livro também diferencia PI de Estamina. | Máximo, atual e temporário são estados/dados distintos. | CALC-101/102 são explicitamente indicados pelo Penpot, porém NOT_IMPLEMENTATION_READY. | BOOK-012/024/025; PENPOT-005/006/007; DECISION-028; fórmula, limites e ajustes elegíveis precisam revisão completa e CALC validado. PI máximo bruto é manual no design; disponível desconta PI reservado uma vez (UX-007). |
| 2.3 / 11–12 | Deslocamento base é 9 m + 1,5 m por VEL, negativos contam como zero. Movimento concedido por habilidade é separado do deslocamento normal e pode ter limites por turno/rodada. | Deslocamento normal e movimento de turno são conceitos separados. | Há indicação de cálculo do deslocamento em PENPOT-015/CALC-107; isto não automatiza movimento concedido, terreno ou condições. | BOOK-013; limitações e reduções precisam SPEC-011/017; fora do primeiro recorte. |
| 2.3 / 12 | Personagem tem tamanho Médio e treinamentos de resistência escolhidos entre quatro opções, além da quantidade de perícias treinadas definida pela seção 6.1. | Enum/seleções estruturadas e relações com perícias. | Validação de escolhas depende do modelo de perícias e criação. | BOOK-013/039; detalhes do capítulo 6 pendentes nesta passagem. |
| 2.4 / 12–17 | Personalidade deve ter ao menos um traço comportamental relacionado à Individualidade e pode mudar conforme evolução do poder. Catálogo contém 17 personalidades: Agressivo, Altruísta, Cativante, Comum, Egoísta, Energético, Gentil, Intelectual, Líder, Orgulhoso, Tímido, Corajoso, Medroso, Apático, Derrotista, Impulsivo e Inocente. Cada opção tem efeitos/ações próprios. | Seleção de catálogo e relação conceitual com Individualidade; campos internos não foram extraídos como catálogo validado nesta etapa. | Comentários de Penpot descrevem efeitos de Talentos, Variante, Personalidade e escolhas como manuais; não converter texto livre em automação. | BOOK-014; UX-002; catálogo completo e casos por habilidade ficam para SPEC-009/011. |
| 2.5 / 17 | Objetivo do personagem pode orientar o Mestre a conceder XP, PT, dinheiro extra ou Pontos de Sucesso quando ações combinam com ele e personalidade. | Texto narrativo e decisão do Mestre; localização/persistência digital não definida. | GM_DECISION; sem concessão automática de recompensa. | BOOK-015; PENPOT-002 remove o campo; DECISION-026 aberta. |

## Evolução — capítulo 3

### Nível, XP e proficiência (3.1–3.2, PDF p. 18)

| XP necessário | Nível | Proficiência |
| ---: | ---: | ---: |
| 0 | 1 | +2 |
| 300 | 2 | +2 |
| 1.200 | 3 | +3 |
| 3.750 | 4 | +3 |
| 8.400 | 5 | +3 |
| 18.300 | 6 | +3 |
| 38.400 | 7 | +4 |
| 80.000 | 8 | +4 |
| 162.500 | 9 | +5 |
| 325.500 | 10 | +5 |
| 660.000 | 11 | +6 |
| 1.350.000 | 12 | +6 |

O Penpot define nível como entrada numérica e proficiência como resultado da tabela. Isso indica nível manual e resultado de proficiência calculado; não autoriza conversão automática de XP em nível (PENPOT-003/009; CALC-104). Exceções de aplicação da proficiência em perícias/efeitos devem ser preservadas.

### Progressão e escolhas (3.3, PDF p. 19)

- Ao avançar, atualizar ficha, receber habilidade básica prevista e, a partir do nível 2, escolher habilidade de especialização; habilidades de especialização não consomem PT.
- Habilidades básicas: níveis 1, 3, 5, 7, 9 e 12. Opções de especialização iniciais/intermediárias/avançadas ficam disponíveis nos níveis 2, 6 e 10.
- Estilo principal: Domínio Inicial no nível 1, Avançado no 6 e Máximo no 12.
- A lista de liberadas pode ser exibida/validada conforme nível/especialização (CALC-111), mas escolhas continuam explícitas e seus efeitos não são aplicados só por selecionar uma opção.
- Penpot informa que mudar nível não escolhe Grau de Técnica; grau é informado pelo jogador conforme treinamentos (PENPOT-003).

### Talentos (3.4, PDF pp. 19–29)

O personagem começa com dois Talentos; ao evoluir, escolhe um e, nos níveis 3, 7, 9 e 11, escolhe dois, totalizando 17 escolhas até o nível 12. A regra geral restringe repetir Talento, exceto quando a descrição permitir; algumas opções definem condições próprias de repetição. O livro declara 75 opções.

Na página 26 começa a subseção **Talentos de Exploração e Convivência**, com 18 opções, cada uma selecionável uma vez; essa subseção descreve competências gerais sem alterar a Base. Custos em PE e recargas seguem suas regras gerais. As 57 opções anteriores não são classificadas por categoria nesta SPEC: não inferir categoria pelo nome ou efeito aparente.

Entradas do catálogo podem apresentar pré-requisitos, ação/ativação, custo em PE, frequência/recarga, alvo/alcance, efeito, exceções e repetibilidade. Esses elementos são observados na extração das pp. 20–29; a estrutura não implica que todo Talento tenha os mesmos campos nem determina um esquema. Nesta passagem não se transcrevem nem validam as 75 entradas, seus pré-requisitos ou efeitos. Amostras do Penpot não são catálogo completo. Tratar aquisições como dado estruturado e efeitos como manuais salvo indicação explícita aprovada (UX-002).

## Lote seguinte — catálogo de Talentos

O texto extraído das pp. 20–29 foi inspecionado apenas para confirmar contagem, regra de escolha/repetição e início da subseção de 18 opções. A extração mistura colunas e não serve para validar cada texto individual. Para um futuro RQ de catálogo, mapear cada opção com BOOK-ID, fonte/página, pré-requisito, custo/frequência, repetição, efeito e indicação de automação; não é necessário popular as 75 nesta fase de bootstrap.

## Classificação para o primeiro fluxo

| Conceito | Classe candidata | Estado de automação |
| --- | --- | --- |
| Nome/campanha | STRUCTURED_DATA | Manual/editável (PENPOT-001/002). |
| Nível | STRUCTURED_DATA | Entrada manual; serve de entrada a cálculos indicados (PENPOT-003). |
| Sete atributos | STRUCTURED_DATA | Manual/editável; aumentos e limite precisam validação separada (PENPOT-008). |
| XP | STRUCTURED_DATA / GM_DECISION para concessão | Sem conversão automática para nível aprovada. |
| Proficiência por nível | AUTOMATIC_CALCULATION indicada | CALC-104; não pronta para implementação até revisão de tabela/exceções. |
| Máximos PV e PE | AUTOMATIC_CALCULATION indicadas | CALC-101/102; pendentes DECISION-028 e validação de entradas/ajustes. |
| Habilidades básicas liberadas | AUTOMATIC_CALCULATION indicada | CALC-111; liberar é distinto de escolher/aplicar efeito. |
| Variante/Personalidade/Talentos | STRUCTURED_DATA | Benefícios manuais conforme UX-002; não inferir efeitos executáveis. |
| Objetivo e recompensas | GM_DECISION | DECISION-026; sem execução automática. |

## Pendências e limites desta passagem

- DECISION-026: onde registrar o Objetivo sem recriar silenciosamente o campo removido ou eliminar a regra do livro.
- DECISION-028: momento de arredondar as fórmulas PV/PE em divisão de atributos e progressão.
- DECISION-033: Livro do Mestre ausente; não há base para completar geração de NPCs e requisitos delegados.
- A revisão visual confirmou layout, ordem das colunas e valores resumidos aqui; ainda não foi feita validação mecânica independente de todas as fórmulas/efeitos nem aprovação de cálculos.
- O capítulo 3 segue parcialmente lido: tabela de nível/proficiência e progressão das pp. 18–19 foram mapeadas; pp. 20–29 tiveram somente varredura estrutural, sem catalogação das 75 opções.

## Próximo lote sugerido

Antes de catalogar Talentos, decidir se algum RQ próximo realmente depende de opções específicas; caso não, preservar o mapa estrutural. Se houver RQ de catálogo, extrair somente as opções do seu escopo com requisitos, repetição, efeito manual/automático indicado e BOOK-ID. Para fórmulas PV/PE, resolver DECISION-028 e revisar casos-limite antes de aprovar os CALCs.
