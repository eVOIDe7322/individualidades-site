# SPEC-011 — Ruleset Mapping

**Reconciliação 2026-10-28:** a [fonte atual](../systems/individualidades/CURRENT_RULESET.md) substitui a taxonomia antiga nos recortes novos. O primeiro estado vazio segue DECISION-063; apenas CALC-122 está liberado para derivar nível/proficiência por XP no RQ-005. Inventários abaixo são históricos quando citam páginas da edição de 152 páginas.

Scope: SYSTEM/INDIVIDUALIDADES. Revisão arquitetural de 2026-10-26 — [ADR-018](../adr/ADR-018-multi-rpg-platform-architecture.md).

Individualidades.pdf e BOOK-IDs são fonte do módulo Individualidades, sem autoridade mecânica sobre Core ou outros RPGs. A cobertura anterior é preservada; nenhum catálogo extra é inventado.

Status: DRAFT — inventário e revisão por lotes dos capítulos 1–10 registrados em [mapeamento do livro](../book/README.md) e nesta SPEC. §§1.1–1.8, criação/progressão pertinente, Individualidades, treinamentos, perícias, combate, equipamento, interpretação e condições têm conferência visual registrada por lote. §10.1 (pp. 147–152) identifica 37 condições. Catálogos de opções não foram todos validados item a item; exceções devem ser verificadas no escopo de cada RQ. Nenhum registro do livro autoriza automaticamente execução pelo sistema.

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

Decisões explícitas estão em [BUSINESS_RULES](../BUSINESS_RULES.md), com limites em [OPEN_DECISIONS](../OPEN_DECISIONS.md). [CHARACTER-PROGRESSION](../book/CHARACTER-PROGRESSION.md) cobre criação de personagem (pp. 8–17) com revisão textual/visual e evolução (pp. 18–29) com regras de progressão em pp. 18–19 e varredura estrutural das páginas restantes para localizar Talentos e opções. Essa cobertura não equivale à validação item a item do catálogo de Talentos, não fecha fórmulas pendentes, schema ou todo requisito de progressão.

### Lotes parciais: tipos, progressão, especializações e Estilos (§§4.1–4.3, pp. 30–56)

- [SPECIALIZATIONS](../book/SPECIALIZATIONS.md) registra os três tipos e suas fronteiras, a progressão comum, as seis Básicas de cada tipo, índices das 27 escolhíveis por faixa para cada especialização e os três estágios de cada Estilo; pp. 30–56 foram conferidas visualmente, incluindo tabelas e continuações.
- Índices de Emissora, Transformação e Mutante registram nomes/faixas, mas não validam cada efeito, custo, pré-requisito e exceção individual. Tabelas das 18 habilidades básicas foram resumidas com ativação, custo/frequência e estrutura de efeito.
- Liberação automática das Básicas por especialização/nível está indicada em PENPOT-053/058 e mapeada em CALC-111. Isso não autoriza selecionar habilidades escolhíveis nem aplicar automaticamente seus efeitos. UX-002/006 e DECISION-029 governam esse limite.
- Pendências: seguir para §4.7 Técnicas, Grau e aquisição; detalhar efeitos/requisitos de escolhíveis se um RQ exigir e validar regras referidas. A automação explícita de Estilos indicada em PENPOT-035/052 está sujeita a escopo/calculabilidade de DECISION-029. Não generalizar motor de efeitos.

### Lote parcial: construção da Base (§4.4, pp. 56–59)

- [BASE](../book/BASE.md) mapeia Conceito, Limites Fundamentais, Qualidades, Defeitos, relação contextual de Qualidade com custo de Modificação e orçamento/saldo de Potencial.
- Conferência visual confirma tabelas de classificação, Graus Q1–Q5/D1–D5, custos/retornos e desconto em Espaços.
- PENPOT-036 explicita PI Máximo bruto manual definido com o Mestre; não calcular a partir do saldo de Potencial. PENPOT-046/047 e 048/049 descrevem módulos de Qualidades/Defeitos e seus campos, ainda em frames Review.
- Pendências: decisão de persistência/automação do saldo de Potencial, validação humana dos Graus/compatibilidade, imutabilidade estrutural e regras excepcionais do Livro do Mestre ausente (DECISION-033). Ver lote §4.5 abaixo.

### Lote parcial: Fonte, Reserva e PI (§4.5, pp. 60–62)

- [ENERGY](../book/ENERGY.md) mapeia Fonte/Recuperação, Reserva/PI e Conversão Corporal, com graus, valores, ajustes de Potencial, durações e limites.
- A leitura visual confirma as três tabelas e o exemplo de Reserva 4. O livro contém fórmulas de criação e estado, mas Penpot determina PI Máximo bruto manual e limita cálculos exibidos a PI disponível (bruto − reservado); recuperação e conversão são registros consultáveis/manuais, não transações automáticas.
- Referências Penpot: PENPOT-036/039–041, PENPOT-007, PENPOT-078–080; respeitar a separação entre Reserva de criação, PI reservado, PI atual e PI temporário.
- Pendências: persistência/concorrência de saldos, convenção de gatilhos de descanso e transação de conversão não são fechadas neste lote. Ver lote §4.6 abaixo.

### Lote concluído: Manifestação Instintiva e Trivial (§4.6, p. 63)

- [MANIFESTATIONS](../book/MANIFESTATIONS.md) distingue domínio natural (uma Instintiva G0/0 PT) de relevância mecânica (Trivial), registra a fronteira com Técnicas e a regra de anatomia natural.
- Conferência visual de p. 63 confirma que a seção termina antes de §4.7 na mesma página; não há tabela nem campos de ficha explicitados.
- Não há comentário Penpot localizado pedindo cálculo/execução destas categorias. Não inferir Classificação automática de texto livre nem conceder dano/cura/RD/bônus/controle a uso trivial.
- Ver lote §4.7 abaixo.

### Lote parcial: Técnicas, Grau e aquisição (§4.7, pp. 63–64)

- [TECHNIQUES](../book/TECHNIQUES.md) mapeia Técnica como aplicação aprendida da Base, tabela G0–G5 com PT/Espaços-base, fluxo de aquisição e ficha de Técnica.
- Conferência visual confirma a continuação da tabela na p. 64, campos da ficha e instruções de uso. Grau não aumenta automaticamente dano/alcance/duração; quantidade disponível para criar é metadado separado.
- Cruzamento Penpot: PENPOT-077/081–084 e PENPOT-108/112. Cadastro e orçamento não executam efeito nem pagam PI de uso; seleção do Grau é manual, conforme treinamento/Mestre, e não deriva do nível.
- DECISION-033 permanece bloqueadora para critérios de Grau/requisitos referidos ao Livro do Mestre ausente. Ataque/CD usam cálculos separados e DECISION-027; não se resolve Técnica em jogo nesta especificação.
- Ver lote §4.8 abaixo.

### Lote parcial: Arquétipos, DP e Maestria (§4.8, pp. 64–68)

- [ARCHETYPES](../book/ARCHETYPES.md) resume os 13 Arquétipos, tabelas de DP/Maestria, regras de dano por forma de resolução e fórmulas de alcance/área.
- Conferência visual confirma tabela DP 1–10, limiares de Maestria, colunas dos Arquétipos e tabela de alcance/área. O atributo é coerente por aplicação e aprovado com o Mestre; não selecionar o maior valor da ficha automaticamente.
- Penpot PENPOT-128/129/131 define Arquétipo, atributo e separação alcance/área, mas não especifica execução automática de dano, cura, RD ou efeitos completos. CALC de Ataque/CD não é motor de Arquétipos.
- Pendências: CALCs próprios e casos-limite seriam necessários para automação dos efeitos; validar regras cruzadas §§1.3, 2.2, 4.7, 7.4, 7.6, 7.12 etc. DECISION-033 bloqueia critérios referidos ao Livro do Mestre. Ver lote §4.9 abaixo.

### Lote parcial: Modificações (§4.9, pp. 68–71)

- [MODIFICATIONS](../book/MODIFICATIONS.md) registra custos Menor/Maior/Excepcional (1/2/3), capacidade por Grau, catálogo das 24 referências (9/9/6) e restrições transversais de custo/efeitos.
- Conferência visual confirma quebra da tabela entre páginas 69–71 e a ordem/faixas. O catálogo é referência completa do livro nesta seção; Limitações e Aprimoramentos estão apenas referidos, não detalhados.
- Penpot PENPOT-114/119, 095/097 define catálogo, registro personalizado e validação do saldo/capacidade. CALC-118–121 especificam custo bruto/final, ocupados/livres como cálculos de design, todos `NOT_IMPLEMENTATION_READY`; validade de desconto por Qualidade exige relação real, avaliação e regra correspondente.
- Efeitos da Modificação em sessão não são executados pelo formulário de construção. Fontes de capacidade adicional e desconto permanecem sujeitas às regras próprias; não inferir capacidade por texto/nome.
- Ver lote §4.10 abaixo.

### Lote parcial: Limitações de Técnica (§4.10, pp. 72–73)

- [LIMITATIONS](../book/LIMITATIONS.md) mapeia as 13 limitações em três níveis de impacto (+1/+2/+3 Espaços), critérios de avaliação contextual e regras transversais/autodano/concentração.
- Conferência visual confirma a divisão da tabela entre páginas 72–73 e as exceções. Causas em cadeia são agrupadas; recarga/mão ocupada sem prejuízo real não concedem extras automaticamente.
- PENPOT-142/149 exige valor aprovado pelo Mestre e fonte identificada; não inferir Espaços pelo nome da Limitação. CALC-117 soma capacidade-base e extras aprovados/registrados e segue `NOT_IMPLEMENTATION_READY`.
- Defeitos/Limites da Base e consequência obrigatória de Intensidade Extrema não concedem novamente Espaços; PE/PI adicionais exigem pagamento real. Aplicação do prejuízo em sessão segue contexto/manual.
- Ver lote §4.11 abaixo.

### Lote parcial: Intensidade (§4.11, pp. 73–74)

- [INTENSITY](../book/INTENSITY.md) mapeia custo PI por modo, tipos de benefício escaláveis, ordem de aplicação, arredondamentos, efeitos não escalados e consequência de Extrema.
- Conferência visual confirma tabela 2/4/8 PI e a quebra de seção entre pp. 73–74. Exemplo numérico foi tratado como exemplo; dano/resistência/arma seguem §4.8 e sem duplicar reduções.
- PENPOT-140 define descrição livre e proíbe extrair automaticamente bônus, ações ou descontos do texto. Não foi localizado comentário para automatizar resolução de Intensidade; seleção e custo durante uso ficam manuais/estado de sessão nesta fase.
- Consequência de Extrema é registrada concretamente antes do uso, não excede Base e não libera Espaços.

### Lote concluído: Reações, duração e pagamento (§4.12, pp. 74–76)

- [REACTIONS-DURATION](../book/REACTIONS-DURATION.md) mapeia o orçamento compartilhado de Reações, repetição, Automática, requisitos de 2/3 Reações, Rajada, duração e formas Consumo/Reserva/Consumo Contínuo.
- Conferência visual das páginas 74–76 confirma a transição de seção, exemplos, tabela de pagamentos e subtítulo §4.13 na p. 76. A regra de Reação do livro não foi promovida a cálculo automático da ficha.
- PENPOT-134–138 especificam campos de cadastro e distinção entre duração, pagamento, recarga, gatilho e frequência. PENPOT-135/086/101 dizem que cadastrar/consultar não executa o pagamento.
- Estado de uso, pagamentos e reações são candidatos a `SESSION_STATE`; a definição de cadastro é `STRUCTURED_DATA`. Automação continua pendente de SPEC/RQ de execução em sessão.
- Limite: §7.2 e condições que podem interagir com a resolução não foram revalidados neste lote.

### Lote concluído: Passivas, criações e invocações (§4.13, pp. 76–77)

- [PASSIVES-CREATIONS-SUMMONS](../book/PASSIVES-CREATIONS-SUMMONS.md) mapeia cinco funcionamentos de passiva, limites de ajudantes/ações independentes e regras para estruturas.
- Conferência visual das páginas 76–77 confirma a tabela dividida entre páginas, a definição de Automática, requisitos de Espaços e transição para §4.14 na p. 77.
- PENPOT-079/135 registram reserva e pagamento; PENPOT-082/086 distinguem cadastro/consulta da execução; PENPOT-153 exclui Automática e Ação Independente do desconto de Espaços. Threads são evidência de comportamento de construção/cadastro, não de fluxo completo de invocação em sessão.
- Parâmetros de cadastro são candidatos `STRUCTURED_DATA`; estado de pagamentos, gatilhos e ações fica em `SESSION_STATE`. A fração da passiva Reserva, ativações e ações não foram aprovadas como cálculos automáticos gerais.
- Limite: modelo de Barreira, resolução de ações e estado persistente de invocações não foram revalidados/fechados.

### Lote concluído: Aprimoramentos e desenvolvimento (§4.14, pp. 77–78)

- [UPGRADES-DEVELOPMENT](../book/UPGRADES-DEVELOPMENT.md) liga o enquadramento de evolução da Técnica e PT de §4.14 à tabela detalhada e limites de §5.4–5.5 já mapeados em [TRAINING](../book/TRAINING.md).
- Conferência visual de pp. 77–78 confirma o orçamento regular de PT, limite de compra de atributo, revisão do resultado final de Técnica, avaliação do Mestre e preservação da Base/Defeitos/Reserva.
- PENPOT-066/070 distinguem PT recebidos, gastos confirmados, seleção e compra. PENPOT-141/143 e 153/154 tratam de Grau e Espaços de construção; não aprovam compra automática nem substituem custos da §5.4.
- Custos e progressões seguem `STRUCTURED_DATA`/`VALIDATION`, sem execução aprovada. Histórico de aquisição depende de SPEC/RQ e decisões em aberto; DECISION-033 mantém ausente o Livro do Mestre para classificações e equivalências.
- Limite do lote §4.13: modelo de Barreira, resolução de ações e estado persistente de invocações não foram revalidados/fechados.

### Lote concluído: Criação e exemplos (§4.15, pp. 78–88)

- [CREATION-EXAMPLES](../book/CREATION-EXAMPLES.md) registra os nove passos de criação e indexa cinco exemplos completos, a tabela de aplicações diversas e os casos de uma rodada.
- Todas as páginas 78–88 foram lidas e conferidas visualmente. O roteiro foi separado dos casos ilustrativos; números, custos e adaptações não são catálogo, seed, defaults ou automações do produto.
- PENPOT-036/046–049 registram entradas e módulos da Base; não aprovam um wizard de criação nem permitem calcular PI máximo a partir da narrativa.
- BOOK-037 deixa registrada como pendente uma eventual decisão futura de reaproveitar exemplos como demonstração/template. Regras mecânicas usadas pelos exemplos continuam rastreadas às seções normativas correspondentes.
- Limite: exemplos não revalidam todas as regras de capítulos citados. Capítulo 4 está mapeado por este processo; páginas de outros capítulos permanecem em seus lotes próprios.

### Lote concluído: regras gerais (§§1.1–1.8, pp. 4–7)

- Revisão de texto e layout de páginas físicas 4–7, com validação da hierarquia visual/tabelas e dos exemplos do capítulo.
- BOOK-001–006 revisados em [INVENTORY](../book/INVENTORY.md): dado adicional de dano, passos de teste/CD, fontes e acúmulo de vantagem, arredondamento/unidade, teste oposto/morte e resistência/queda.
- Classificações permanecem candidatas: exibição/referência, estado de sessão ou validação contextual. O capítulo descreve regras de mesa; não indica que a ficha deve rolar testes, resolver morte, calcular queda ou aplicar dano automaticamente.
- Nenhuma regra ou cálculo executável foi criada. O exemplo de queda foi transcrito apenas como evidência mecânica: CON 4, altura segura 9 m; 12 m resulta em 4d6. Não generalizar para um motor de combate.
- Limite: o lote não reconcilia todas as habilidades referidas em outras seções, nem aprova qualquer CALC. Para futura capacidade, conferir regras específicas de cada fonte e exceção.

### Lote textual concluído: criação e progressão inicial

- Páginas físicas 8–17, §§2.1–2.5: conceito de personagem, sete atributos e limites, distinção protagonista/NPC, alcance por atributo, seis Variantes, PV/PE, movimento, personalidade e Objetivo.
- Páginas físicas 18–19, §§3.1–3.4: níveis/XP/proficiência, progressão de escolhas e estrutura geral dos Talentos.
- Páginas físicas 20–29, §3.4: varredura textual estrutural confirma catálogo de 75 opções e subseção de 18 Talentos de Exploração e Convivência; não houve transcrição ou revisão individual das opções.
- Rastreabilidade já ligada a BOOK-007–018, PENPOT-002/003/004/005/006/008/009/015/018, CALC-101/102/104/107/111 e DECISION-026/028/033.
- Revisão visual das páginas renderizadas 8–19 confirmou fórmulas/tabela resumidas no mapa e eliminou a pendência de ordenação visual.
- Pendências: revisão visual das páginas 20–29 se um RQ depender do catálogo, extração detalhada somente para opções necessárias e mecânicas de NPC ausentes no Livro do Mestre.
- Limite da evidência: conferir a representação visual não equivale a validar mecanicamente todos os efeitos; cálculos continuam `NOT_IMPLEMENTATION_READY` conforme `CALCULATIONS.md`.

### Lote concluído: perícias (§6.1, pp. 96–97)

- Os trechos extraídos registram 23 perícias distintas, seus atributos e descrições resumidas em [SKILLS](../book/SKILLS.md); a linha “Acrobacia” repetida no topo da p. 97 é continuação, não um item adicional.
- Regra mapeada: perícia treinada soma Proficiência ao atributo; treinamento repetido não duplica Proficiência. Quantidade inicial é `5 + Inteligência`, além das duas escolhas de resistência da seção 2.3; demais opções de resistência podem integrar as perícias iniciais. Criação deve manter rastreabilidade entre §6.1 e §2.3.
- PENPOT-010–013 cruzados: atributo aponta para valor atual, treinamento é independente por linha, `Outros` é entrada manual assinada e o total indicado exclui o d20. CALC-105 segue `NOT_IMPLEMENTATION_READY`; bônus de opções manuais não são aplicados automaticamente.
- Conferência visual confirmou a tabela de duas páginas, a continuação de Acrobacia no alto da p. 97 e a correspondência atributo/descrição das 23 perícias. [SKILLS](../book/SKILLS.md) registra a evidência.
- **Limite:** criação ainda cruza com as escolhas da §2.3 quando seu RQ for especificado. CALC-105 permanece `NOT_IMPLEMENTATION_READY`; nenhum motor de teste/rolagem ou efeito situacional foi aprovado.

### Lote concluído: início do combate (§7.1, pp. 98–99)

- [COMBAT-OPENING](../book/COMBAT-OPENING.md) mapeia participantes/posições, Iniciativa e desempate, turno/rodada, durações em rodadas e regras de surpresa/emboscada.
- Conferência visual de pp. 98–99 confirma sequência numerada, texto de duração, ausência de rodada extra de surpresa e transição para §7.2 na p. 99.
- PENPOT-011 identifica Iniciativa como perícia, mas não há nota de interface para resolver/ordenar combate. A fórmula do livro não foi transformada em automação; a sessão permanece estado manual/candidato.
- Rastreia às §§4.2 (Recarga), 7.3 (Procurar) e 7.18 (alvo não visto/Desprevenido), ainda sem revalidá-las neste lote.
- Não implementar motor de combate com base neste mapa.

### Lote concluído: Esquiva, Bloqueio e Previsão (§7.2, pp. 99–101)

- [DEFENSES](../book/DEFENSES.md) mapeia regra compartilhada, defesa passiva, três escolhas de defesa, críticos e contra-ataques.
- Conferência visual de pp. 99–101 confirma a transição de §7.1, caixas/títulos de defesa, exemplo de Bloqueio, penalidade de Previsão e transição para §7.3.
- PENPOT-014/021, 016/023 e 017/024 descrevem valores de Defesa Passiva, Esquiva e Bloqueio; não descrevem rolagem ou efeitos em sessão. CALC-106/108/109 seguem `DESIGN_INDICATED / NOT_IMPLEMENTATION_READY`.
- A RD de Bloqueio é condicional à Reação; resistências/RD e efeitos não são um cálculo permanente genérico. Execução de defesa e contra-ataque permanece `SESSION_STATE`, sem automação aprovada.
- Limite: críticos/falhas críticas, dano, condições e alcance referidos precisam ser consultados nos próprios lotes.

### Lote concluído: Tipos de ações (§7.3, pp. 101–112)

- [ACTION-TYPES](../book/ACTION-TYPES.md) mapeia orçamento do turno, ação completa, tarefas com custo em metros, ação padrão, ações bônus/livres e Reações, incluindo opções e limites descritos.
- Conferência visual de pp. 101–112 confirma títulos/custos, sequência dos tipos, exemplos e transição para §7.4 na p. 112.
- PENPOT-015/022 indicam deslocamento normal como valor da ficha, sem misturar movimento extra do turno; CALC-107 continua `DESIGN_INDICATED / NOT_IMPLEMENTATION_READY`. Não há indicação Penpot para automatizar os custos e sequência do combate.
- Ações, metros disponíveis, ataques e pagamentos são estado/resolução de sessão. Fórmulas e testes referidos não foram autorizados como motor executável; ver seções normativas ligadas no documento.
- Não implementar motor de combate com base neste mapa.

### Lote concluído: Manobras (§7.4, pp. 112–116)

- [MANEUVERS](../book/MANEUVERS.md) mapeia quatro manobras que substituem o dano, Movimento Forçado, Atropelar, Fintar e Preparar, com custos, testes, empates e limites conforme cada caso.
- Leitura textual e conferência visual de pp. 112–116; p. 117 conferida para confirmar início de §7.5. Exemplos não substituem regras normativas referidas.
- Não foi localizado comentário Penpot específico para manobras ou execução de controle/condições; regras de Esquiva/Bloqueio não foram estendidas além do texto de suas próprias threads.
- Resultados, Reações, movimento forçado, estados e reordenação da Iniciativa são candidatos `SESSION_STATE`; nenhuma execução automática aprovada.
- Dependências para RQ futuro: §§7.1–7.3, §1.8, §10.1 e regras de terreno/condições. Próximo lote: §7.5 Tamanho de criaturas.

### Lote concluído: Tamanho de criaturas (§7.5, p. 117)

- [CREATURE-SIZES](../book/CREATURE-SIZES.md) mapeia as seis categorias de porte, bônus/penalidades, RD passiva e áreas corporais conforme tabela do livro.
- Página 117 conferida visualmente; confirma também a transição para §7.6 na página seguinte.
- A tabela deixa lacunas entre 90–100 cm, 140–150 cm, 200 cm–2,2 m, 5–6 m e 10–11 m, além de não cobrir abaixo de 30 cm/acima de 25 m. Não preencher por arredondamento ou porte mais próximo.
- DECISION-043 registra como pendência a regra de conversão/limites; não há comentário Penpot específico para porte, e nenhum cálculo/efeito automático é aprovado.
- Não implementar automação de combate com base neste mapa.

### Lote concluído: Acertos críticos (§7.6, pp. 118–119)

- [CRITICAL-HITS](../book/CRITICAL-HITS.md) distingue 20 natural de crítico por margem ampliada e resume os resultados 1–20 da tabela, incluindo os limites de PI, ações, Reações e efeitos temporários.
- Leitura textual e conferência visual de pp. 118–119 confirmam a tabela contínua e a transição para §7.7 na p. 119.
- Não foi localizado comentário Penpot para rolagem/tabela de críticos. Resultados são estado de sessão; nenhum cálculo/rolagem/benefício automático foi aprovado para ficha.

### Lote concluído: Falhas críticas (§7.7, pp. 119–120)

- A tabela da §7.7 (pp. 119–120) foi mapeada em [CRITICAL-FAILURES](../book/CRITICAL-FAILURES.md): falha automática em 1 natural, rolagem para ataques/defesas em combate, nova rolagem quando um efeito não se aplica e resultados 1–20 com condições/limites preservados.
- A conferência visual de pp. 119–120 confirma a divisão da tabela e a transição para §7.8 Ferimentos Brutais na p. 120. Não há comentário Penpot identificado para rolagem/tabela de falhas críticas.
- Efeitos, rolagens, alvos, durações, Reações e dano permanecem resolução de sessão (`SESSION_STATE`); nenhuma execução automática foi aprovada. Dependências: §§1.1, 4.2, 7.2, 7.3, 7.6, 8.4 e 10.1.
- Próximo lote: §7.8 Ferimentos Brutais.

### Lote concluído: Ferimentos brutais (§7.8, pp. 120–122)

- [BRUTAL-INJURIES](../book/BRUTAL-INJURIES.md) registra o gatilho de perda superior à metade dos PV máximos numa única execução, acumulação de golpes da mesma execução, teste de Fortitude e progressão de CD por Cena, exceção para testes de Defeitos/Técnicas, resultados da tabela e tratamento/recuperação.
- Conferência visual de pp. 120–122: p. 120 contém o gatilho e a regra de teste, p. 121 a tabela “Ferimento Extremo”, p. 122 tratamento/recuperação e início de §7.9. A progressão é por Cena; ao fim dela, a CD volta a 15, mas os ferimentos permanecem.
- PENPOT-005 indica apresentação de PV atuais/máximos e cálculo do máximo; não especifica disparo de teste de ferimento, rastreamento de cenas/lesões, rolagem ou tratamento. Nenhuma automação deste subsistema foi aprovada.
- Penalidades de lesão, efeitos de Sangrando, perda de membros e recuperação dependem de §§6.1, 7.2, 7.3, 7.7, 8.4 e 10.1, além de decisões do Mestre explicitamente previstas no livro.
- Próximo lote: §7.9 Flanqueamento.

### Lote concluído: Flanqueamento (§7.9, p. 122)

- [FLANKING](../book/FLANKING.md) registra a condição de combate corpo a corpo por lados opostos, o bônus +2 para ambos contra o alvo e a exclusão de ataques à distância.
- P. 122 conferida visualmente; confirma a regra e a transição imediata para §7.10 Estamina, PI e Exaustão. Não foi localizado comentário Penpot específico para flanqueamento ou aplicação do bônus.
- Posicionamento e bônus são contexto de sessão; sem mapa/grade ou indicação de automação no design, não há cálculo ou validação automática aprovada.
- Próximo lote: §7.10 Estamina, PI e Exaustão.

### Lote concluído: Estamina, PI e Exaustão (§7.10, pp. 122–124)

- [STAMINA-PI-EXHAUSTION](../book/STAMINA-PI-EXHAUSTION.md) mapeia distinção PE/PI, limiares de Exaustão/Inconsciência, gasto de PI, Conversão Corporal, descansos e recuperação via Fonte, incluindo exceções e arredondamento expressos.
- Conferência visual de pp. 122–124 confirma regras de PE, uso de PI/conversão, descansos e continuidade da recuperação de PI; p. 124 inicia §7.11 Ataque em Conjunto.
- PENPOT-006/026 indicam PE atual editável e máximo com ajustes manuais; PENPOT-007 indica PI atual/disponível e reserva; CALC-102/103 seguem `DESIGN_INDICATED / NOT_IMPLEMENTATION_READY`. PENPOT-040/041 pedem registrar e consultar opções de recuperação e taxa de conversão, sem executar recuperação/conversão. Nenhum comentário autoriza executor de recursos, consumo automático ou resolução de descansos.
- Dependências: §§2.3, 4.5, 4.11, 4.12, 7.2, 7.8 e 10.1; CALC-001/002 e UX-007. PI bruto, temporários, reserva e saldo livre mantêm semânticas distintas.
- Próximo lote: §7.11 Ataque em Conjunto.

### Lote concluído: Ataque em Conjunto (§7.11, pp. 124–125)

- [COMBINED-ATTACK](../book/COMBINED-ATTACK.md) mapeia participantes e anúncio prévio, reserva de ação padrão, turno de execução do último participante, testes/custos, condição de sucesso completo, bônus único 2d6, bônus individual +2 e reação possível do alvo em caso de falha.
- Conferência visual de pp. 124–125 confirma os blocos de preparação, execução, sucesso/falha, exemplo de Iniciativa 18/10 e transição para §7.12 Tipos de Dano.
- Não foi localizado comentário Penpot específico para executar manobras em grupo. Ações, ordem, custos, rolagens e reações permanecem `SESSION_STATE`; bônus de dano remete a Intensidade/crítico/resistência/RD, sem cálculo automático aprovado por este lote.
- “Se a combinação não puder ocorrer” não enumera casos nem descreve custo além da expiração das ações reservadas ao fim da rodada. A avaliação permanece contextual; se houver futura automação, tratar casos e custos como `DECISION-REQUIRED` antes do RQ.
- Próximo lote: §7.12 Tipos de Dano.

### Lote concluído: Tipos de Dano (§7.12, pp. 125–126)

- [DAMAGE-TYPES](../book/DAMAGE-TYPES.md) mapeia ordem resistência→RD, acúmulo condicional, Reforço, barreira, aumentos percentuais e os 13 tipos listados, preservando as exceções de Interno e Verdadeiro.
- Conferência visual de pp. 125–126 confirma os exemplos e a lista completa; p. 126 inicia §7.13 Sufocamento.
- MCP Penpot confirmou a página ativa `04 — Experiments` e as threads 164–169: linhas repetíveis/contextuais, RD manual não negativa, toggles independentes de resistência/imunidade, estados desligados por padrão, adicionar linhas e acessibilidade de teclado. Thread 166 define resistência como metade seguida de RD, com gatilho/duração da origem. PENPOT-027 (resolvida) é histórico do campo RD removido, substituído pela tabela contextual.
- Os comentários definem registro e semântica dos toggles, mas não um fluxo genérico de receber dano/calcular PV final. Não interpretar texto livre nem transformar esta seção em resolvedor de dano. Aumentos percentuais do livro não têm cômputo automático explicitamente indicado.
- Dependências: §§4.8, 4.13, 7.2, 7.6, 7.11, 7.16 e 7.17; CALC-001/002 e UX-005.
- Próximo lote: §7.13 Sufocamento.

### Lote concluído: Sufocamento (§7.13, p. 126)

- [SUFFOCATION](../book/SUFFOCATION.md) registra turnos sem respirar iguais à Constituição; depois, dano verdadeiro inicial de 1d10 com mais um dado a cada turno e teste de Fortitude CD 10, +5 por turno, para evitar inconsciência.
- P. 126 conferida visualmente; confirma o texto e a transição para §7.14 Terrenos. O dano verdadeiro segue exceção de §7.12 e ignora resistência/redução.
- Busca de comentários no MCP da página ativa `04 — Experiments` não encontrou thread sobre sufocamento, respirar ou fôlego. Sem indicação visual para contador, rolagem ou acompanhamento automatizado.
- DECISION-044 registra a ordem/turno exatos de primeiro dano e teste e a recuperação da inconsciência; não preencher essas lacunas por inferência nem implementar controle de turnos enquanto pendente.
- Dependências: Constituição, Fortitude (§6.1), teste geral (§1.1), dano verdadeiro (§7.12) e condições (§10.1). Próximo lote: §7.14 Terrenos.

### Lote concluído: Terrenos (§7.14, pp. 126–127)

- [TERRAIN](../book/TERRAIN.md) registra categorias de ambiente, teste de Fortitude CD 15 a cada hora em embarcação e quatro efeitos dentro d’água: desvantagem em ataques, −5 em testes de Força/Velocidade, deslocamento pela metade e teste após dano submerso; falha consome um turno de fôlego.
- Conferência visual de pp. 126–127 confirma os quatro itens e a transição para §7.15 Dor. O item de fôlego refere-se a dano submerso, não a qualquer dano recebido dentro d’água.
- Busca de comentários no MCP da página ativa `04 — Experiments` não encontrou thread sobre terreno/embarcação/regras aquáticas. Não há indicação de seletor, relógio ou aplicação automática de penalidades na ficha.
- Aplicação dos modificadores permanece contextual; teste e condição Enjoado dependem de Fortitude/§10.1. O consumo de fôlego conecta-se a §7.13 e DECISION-044 se houver automação.
- Próximo lote: §7.15 Dor.

### Lote concluído: Dor (§7.15, p. 127)

- [PAIN](../book/PAIN.md) registra o gatilho textual — dano igual a um terço dos PV em um ataque —, teste de Fortitude CD 15 e desvantagem em rolagens até o início do próximo turno se falhar.
- P. 127 conferida visualmente; confirma a regra e a transição para §7.16 Disparos e Escudos. Busca no MCP da página ativa `04 — Experiments` não encontrou comentário sobre dor, esse limiar ou a penalidade.
- DECISION-045 registra as bases não especificadas (PV, igualdade/limiar, dano bruto/líquido e alcance das rolagens penalizadas). Não implementar gatilho/penalidade automática sem decisão explícita.
- Dependências: §§1.1, 6.1, 7.2 e 7.12. Próximo lote: §7.16 Disparos e Escudos.

### Lote concluído: Disparos e Escudos (§7.16, p. 127)

- [SHOTS-AND-SHIELDS](../book/SHOTS-AND-SHIELDS.md) registra faixas/empilhamento de disparos por §§7.3/1.3, ausência de penalidade automática à Esquiva/Defesa Passiva, RD condicional de Bloqueio e RD adicional do escudo.
- P. 127 conferida visualmente; confirma os dois parágrafos e a transição para §7.17 Cobertura.
- MCP Penpot confirmou PENPOT-017: modificador de Bloqueio considera Técnica, treinamento em Luta e bônus aplicáveis sem duplicação; RD de Constituição é condicional à reação, não permanente. PENPOT-165/166 distinguem RD manual contextual de resistência por tipo, que reduz pela metade antes da RD e respeita gatilho/duração da origem.
- CALC-109 permanece `DESIGN_INDICATED / NOT_IMPLEMENTATION_READY` para o modificador de Bloqueio; não cobre rolagem, Reação, mitigação ou dano final. Nenhum motor de combate é aprovado.
- Dependências: §§1.3, 7.2, 7.3 e 7.12; [DEFENSES](../book/DEFENSES.md), [DAMAGE-TYPES](../book/DAMAGE-TYPES.md); PENPOT-017/024/165/166.
- Próximo lote: §7.17 Cobertura.

### Lote concluído: Cobertura (§7.17, pp. 127–128)

- [COVERAGE](../book/COVERAGE.md) registra cobertura parcial (+2), forte (+4) e total (bloqueia ataques diretos salvo capacidade), avaliadas da posição do atacante; bônus soma uma vez à defesa utilizada, só o maior se aplica, sem alterar RD/resistência nem afetar testes de resistência automaticamente.
- Conferência visual de pp. 127–128 confirma critérios/tabela, aplicação, exemplo da mureta e transição para §7.18. Fumaça/escuridão são ocultação, sem bônus de cobertura física.
- Busca local nos comentários capturados não encontrou nota específica. MCP Penpot estava suspenso nesta consulta, então a existência de comentário pertinente ficou `NOT_VERIFIED_IN_MCP`; conferir antes de RQ que altere esta área de design/comportamento.
- Os critérios de categoria são qualitativos e dependem da cena; sem geometria/validação automática aprovada. Nenhuma regra executável foi criada.
- Próximo lote: §7.18 Ocultação e Alvos Não Vistos.

### Lote concluído: Ocultação e Alvos Não Vistos (§7.18, pp. 128–129)

- [CONCEALMENT](../book/CONCEALMENT.md) registra os três estados por observador (visibilidade prejudicada; alvo não visto/localização conhecida; localização desconhecida), a não duplicação da mesma desvantagem, custos/testes de Esconder-se e Procurar, distinção localizar/enxergar e exceção por sentido especial conforme descrição.
- Conferência visual de pp. 128–129 confirma tabela, regra de acúmulo, ações, exemplos e encerramento do capítulo 7 na p. 129.
- Busca local nos comentários capturados não encontrou nota específica. MCP Penpot continuava suspenso, então comentários pertinentes estão `NOT_VERIFIED_IN_MCP`; conferir threads/boards antes de RQ de UI/comportamento relativo a ocultação ou alvos não vistos.
- Observação e posição são contextuais e podem variar por observador. Não automatizar detecção, localização, sentidos especiais, ações ou condição Desprevenido sem fontes/escopo aprovados. Dependências: §§1.3, 6.1, 7.3, 7.17 e 10.1.
- Capítulo 7 concluído no mapeamento. Prosseguir para Capítulo 8 apenas quando priorizado por SPEC/RQ.

### Lote concluído: Treinamentos (§§5.1–5.6, pp. 89–95)

- Regras de aquisição, PT recebidos, custos por Grau de Técnica/Aprimoramento, melhoria por aspecto, Eficiência, Administração de Defeitos e Expansão de Reserva foram mapeadas em [TRAINING](../book/TRAINING.md); tabelas foram conferidas visualmente.
- Quatorze treinamentos da seção 5.6 estão identificados com BOOK-053–066, custos e pré-requisitos resumidos. “Concentrado” ocupa a quebra p. 93/94 e é uma entrada, não duas.
- PENPOT-066 explicita PT recebidos manualmente e saldo calculado por histórico de gastos confirmados. PENPOT-070 separa criar opção personalizada de efetuar a compra; ambos são evidência comportamental, frame permanece REVIEW.
- CALC-112 segue `DESIGN_INDICATED / NOT_IMPLEMENTATION_READY`: confirmar estados de compra, histórico, reembolso, saldo negativo, concorrência e permissões no RQ/SPEC antes da implementação. Demais efeitos de treinamento não foram classificados como automáticos.
- Limite: Livro do Mestre §1.3, necessário para algumas classificações de Aprimoramento, não está no workspace (DECISION-033). Este lote não fecha catálogo de produção, estrutura de banco ou política de aquisição personalizada.

Nenhuma regra executável foi criada. Fórmulas descritas pelo livro só podem tornar-se cálculos automáticos após indicação visual/especificação explícita, resolução das ambiguidades e ficha CALC validada.

### Lotes concluídos: Equipamentos e economia (§§8.1–8.7, pp. 130–144)

- [SUPPORT-EQUIPMENT](../book/SUPPORT-EQUIPMENT.md) registra a frase introdutória de §8.1 e os benefícios/operações descritos em §8.2: aquisição conforme campanha/Mestre, definição de funções com o Mestre e quatro opções de benefício. P. 130 foi conferida visualmente.
- PENPOT-012/022 descrevem entradas manuais genéricas para bônus de perícia/deslocamento, mas não associam explicitamente o traje a esses valores. Consulta direta atual ao MCP não retornou; conteúdo capturado permanece evidência a revalidar antes de RQ.
- DECISION-046 registra a ambiguidade do alcance por tipo da redução de 1d6; DECISION-047 registra o escopo do bônus de deslocamento e sua relação com o teto de §2.3. Não automatizar nem escolher interpretação até resolver.
- §§8.3–8.4 registrados em [SUPPORT-EQUIPMENT](../book/SUPPORT-EQUIPMENT.md): três exemplos de suporte; tabelas de armas, escudos, uniformes, munições e itens gerais; estados de conservação, ameaças, reparos, uso detalhado de kit médico/antídoto/cura rápida/algemas.
- PENPOT-072/073/089/109 vinculam inventário e modais: preservar campos próprios e dados ausentes; seleção adiciona registro ao inventário sem compra, equipar, uso ou consumo automáticos. Notas estão capturadas em `PENPOT_NOTES.md`; revalidar diretamente no MCP antes do RQ.
- Dano ao equipamento, carga, reparo, ataques/efeitos, gasto de recursos, estados e itens consumíveis permanecem manuais/resolução de sessão. DECISION-048 registra unidade de peso/carga; DECISION-049 registra asterisco sem nota de Escudo Grande. BOOK-046 está revisado para §§8.1–8.4; BOOK-047/048 e §§8.5–8.7 são registrados abaixo.

### Lote concluído: Dinheiro e Equipamento Inicial (§8.5, pp. 136–139)

- [SUPPORT-EQUIPMENT](../book/SUPPORT-EQUIPMENT.md) registra pacote inicial, requisitos para conjunto de ferramentas, regras de compra/venda e tabelas completas de preços de referência. Os preços podem ser ajustados pelo Mestre e não garantem disponibilidade.
- PENPOT-068 especifica saldo manual e separação entre dinheiro, preço e item no inventário. PENPOT-073/109 dizem que criar/selecionar item não compra nem debita o saldo; PENPOT-076 mantém Popularidade como valor manual, sem derivar automaticamente bônus de equipamento.
- O livro descreve pagar preço e vender item elegível, mas o fluxo transacional do produto não está definido. DECISION-050 registra como conciliar compra/venda, saldo/inventário, preço de campanha e auditoria; DECISION-051 registra se/how aplicar o pacote inicial ao criar ficha.
- Não automatizar compra, venda, ajuste de saldo, disponibilidade, conversão de valores ou grant de inventário sem resolver decisões e especificar operação. O mapeamento seguinte cobre §8.6.

### Lote concluído: Aprimoramentos e Reparos (§8.6, pp. 139–140)

- [SUPPORT-EQUIPMENT](../book/SUPPORT-EQUIPMENT.md) registra sete melhorias e seus custos, instalação/teste, limites de acumulação/compatibilidade, apoio a Defeitos e valores de reparo (10% Danificado; 25% Quebrado reparável; base de referência incluindo melhorias, arredondamento para baixo, mínimo `$ 1`). A conferência visual confirma a tabela, exemplo e transição para §8.7.
- O livro descreve efeitos e cálculo, mas o Penpot capturado não indica aplicação automática nem interface de melhorias/reparo. Notas genéricas de inventário/formulário preservam propriedades/uso/conservação sem estruturar melhoria instalada.
- DECISION-052 registra como representar melhorias instaladas e o valor de referência por instância antes de implementar cálculo/aplicação; as regras e valores literais do livro permanecem evidência, sem reinterpretação.
- Mestre define compatibilidade, prazos, materiais especiais, riscos/dificuldades e viabilidade conforme texto. Não implementar transação de instalação/reparo nem motor de efeitos nesta SPEC.
- BOOK-047 está revisado para §§8.5–8.6; DECISION-050/051/052 permanecem abertas para transações e registro de melhorias.

### Lote concluído: Propriedades Especiais de Armas e Equipamentos (§8.7, pp. 141–144)

- [EQUIPMENT-PROPERTIES](../book/EQUIPMENT-PROPERTIES.md) registra propriedades de armas corpo a corpo/à distância, munições especiais, escudos/uniformes, acesso rápido, contenção, condução/suporte e modelos personalizados, preservando exceções e dependências de §§7.3/7.4/7.12/8.3–8.6.
- A p. 141 confirma propriedades de armas corpo a corpo; p. 142, armas à distância e flecha perfurante; p. 143, arpão/borracha e equipamentos/suporte; p. 144, modelos personalizados e transição para capítulo 9.
- Comentários capturados PENPOT-072/073/089/109 definem inventário/seleção sem equipar ou usar automaticamente. PENPOT-017/165/166 definem valores/contexto de Bloqueio, RD e resistência, sem resolver ataque ou dano final. MCP direto não foi verificado neste lote; revalidar estado/substituição das threads antes de RQ.
- Efeitos permanecem regras de sessão. Fórmulas, consumo, ataque, teste, alvos, condição, alcance, bônus, RD e uso de equipamento não se tornam automáticos por estarem estruturados em catálogo. DECISION-053 deixa pendente o fluxo de item carregado/guardado versus empunhado/preparado/em uso.
- Capítulo 8 (§§8.1–8.7) concluído no mapeamento do livro. O primeiro lote de capítulo 9 é registrado abaixo; continuar seção por seção sem tratar a extração integral como revisão semântica.

### Lote concluído: Aprovação Pública (§9.1, p. 145)

- [POPULARITY](../book/POPULARITY.md) registra significado e sinais do saldo: aprovação/rejeição pública contextual, positivo/negativo, que não representa profissão, cargo, classificação ou moralidade absoluta.
- PENPOT-075 define o valor da campanha como entrada manual e proíbe derivá-lo de Carisma, personalidade ou inventário sem regra explícita. Comentário capturado localmente; estado atual da thread não revalidado no MCP neste lote.
- §9.1 não define concessão/perda nem consequências (isso pertence a §§9.2–9.3); não mudar saldo automaticamente. §§9.2–9.3 também estão mapeadas nesta SPEC.

### Lote concluído: Como Receber ou Perder Pontos (§9.2, p. 145)

- O livro condiciona a avaliação a pelo menos dez pessoas presenciarem ou saberem da ação; o Mestre avalia a reação; `1d4 × Carisma` serve de referência, soma-se por aprovação e subtrai-se por rejeição, aplicando modificadores.
- Ação pode gerar reação diferente por público; ação desconhecida não altera Popularidade automaticamente. PENPOT-075 mantém saldo manual; não converter fórmula de referência em débito/crédito automático.
- DECISION-054 registra que agrupamento de públicos e consolidação de reações opostas não foram definidos, caso o produto passe a modelar lançamentos por ação/público. Resolução contextual manual do Mestre não fica bloqueada.
- §9.3 Consequências da Aprovação Pública também está mapeada nesta SPEC.

### Lote concluído: Consequências da Aprovação Pública (§9.3, p. 145)

- [POPULARITY](../book/POPULARITY.md) registra possibilidades qualitativas: apoio pode facilitar contatos, cooperação, informação e recursos; rejeição pode gerar desconfiança ou oposição; o Mestre decide conforme a situação.
- Não há número, teste, efeito permanente ou consequência obrigatória associado a cada saldo. Não criar catálogo nem aplicar consequência automaticamente.
- BOOK-049 está revisado para §§9.1–9.3; PENPOT-075 conserva Popularidade como campo manual. DECISION-054 se aplica apenas caso o produto modele alterações separadas por público.

### Lote concluído: Ponto de Sucesso (§9.4, p. 146)

- [SUCCESS-POINTS](../book/SUCCESS-POINTS.md) registra concessão pelo Mestre por interpretação coerente/interações marcantes, gasto de 1 ponto para passar automaticamente em teste e expiração de saldo não usado no fim da sessão.
- PENPOT-076 mantém saldo manual e registra concessões/gastos conforme a regra usada; não confundir com XP, PT, PE ou PI. O comentário não define momento do gasto ou fluxo digital de sessão/expiração.
- DECISION-055 registra momento e escopo do gasto (por exemplo, relação com rolagem/tipos de teste) antes de qualquer resolvedor. Não automatizar concessão, consumo, aprovação do teste ou expiração.
- Concessão, saldo e expiração não são automatizados.

### Lote concluído: Morte de Aliado (§9.5, p. 146)

- [ALLY-DEATH](../book/ALLY-DEATH.md) registra os benefícios para cada personagem que presencia a morte de um aliado: 1d10 PV temporários, +2 nos ataques e recuperação de 1d8 PE limitada à Estamina máxima.
- A duração difere: PV temporários restantes e bônus de ataque acabam no fim da Cena; PE recuperados permanecem até serem gastos. PV temporários de outra fonte não se acumulam: conserva-se apenas o maior total; o bônus de ataque não acumula consigo mesmo.
- PENPOT-028 mantém PV temporários como saldo manual separado. Não automatizar gatilho, rolagens, bônus, recuperação ou expiração.
- DECISION-056 registra repetição/renovação de concessões para eventual estado digital; a regra de PV temporários não se estende por inferência a ataques ou PE.
- BOOK-051 está revisado; §10.1 está mapeada na seção consolidada abaixo.

### Condições (§10.1, pp. 147–152) — estado consolidado

- [CONDITIONS](../book/CONDITIONS.md) mapeia as regras gerais e 37 entradas. O texto das seis páginas foi conferido com renderizações visuais em 2026-10-24; não foi identificada divergência de associação entre títulos e blocos de regra. Avaliação registrada em BOOK-052.
- Registros de progresso que descreviam a seção como apenas textual ou páginas pendentes foram consolidados e substituídos por esta avaliação final; não são o estado corrente.
- PENPOT-019/020/176–178 descrevem uma lista de instâncias ativas repetível, origem/duração por registro e operações individuais. A validação MCP somente leitura de 2026-10-24 confirmou as threads no board Ficha geral; o board continua `Review`, sem aprovação visual.
- COND-001–003 registram invariantes de instância e o limite contra generalização de efeitos. Definição de catálogo e instância ativa seguem separadas em [DOMAIN_MODEL](../DOMAIN_MODEL.md); nenhum esquema físico foi decidido.
- Resultado atual: mapeamento da fonte `REVIEWED`; automação de efeitos, aplicação contextual, estrutura final dos campos e aprovação visual continuam pendentes. RQ que usar condições deve validar a capacidade específica e comentários pertinentes, sem transformar o catálogo em motor universal.
