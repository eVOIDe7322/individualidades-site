# Inventário inicial por capítulo

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: PDF/hash em [SOURCES](../SOURCES.md), páginas físicas 1-based. **Mapeamento inicial, não catálogo completo.** Definições resumem conceitos; intervalos podem abranger seção ainda não lida integralmente. Cobertura por capítulo em README. Persistência é hipótese de modelagem, não schema aprovado.

Classificações são candidatas. AUTOMATIC_CALCULATION só aparece quando comentário formal indica automação; mesmo assim mecânica/inputs/exceções exigem CALC validado antes de código. Fórmulas não indicadas ficam descritivas. Cada registro abaixo preserva todos os campos pedidos para continuação.

## BOOK-001 — Dados e notação

- Capítulo / Categoria: 1 / resolução e dano.
- Definição: Notação registra quantidade e faces; dado de dano adicional sem faces usa o dado normal da arma, dano desarmado atual ou +1 DP do atributo registrado na Técnica. O bônus entra depois da Intensidade/reduções técnicas, uma vez por uso; bônus expresso como +1d4 permanece explícito. Não repete atributos ou modificadores fixos.
- Seção / Página PDF: 1.1 / 4.
- Tipo: regra, notação e exceção de dano.
- Persistência provável: Expressão/dado final descritivo da arma/Técnica (não decisão de schema).
- Classificação candidata: DISPLAY_ONLY.
- Automação indicada?: Não. Instrução para registrar o dado final na ficha não especifica que o sistema calcule ou role esse dano.
- Dependências: Arma, dano desarmado, atributo/DP, Técnica e Intensidade.
- Observações: Exemplos da página: 2d8 recebe +1d8; 1d6 + Força recebe +1d6; Técnica com DP d8 recebe +1d8.
- Ambiguidades: Nenhuma automação indicada; seleção do dado em cenários fora dos exemplos depende da regra específica da arma/Técnica.
- Status: REVISED, texto e layout conferidos visualmente em PDF p. 4; não autoriza regra executável.

## BOOK-002 — Teste e CD

- Capítulo / Categoria: 1 / resolução.
- Definição: CD é definida pelo Mestre ou pelo efeito. Teste: rolar 1d20, somar o bônus indicado (incluindo Proficiência em perícia treinada) e obter total igual ou maior que a CD para sucesso.
- Seção / Página PDF: 1.2 / 4–5.
- Tipo: regra de resolução e comparação.
- Persistência provável: CD/contexto do teste quando a capacidade exigir (não decisão de schema).
- Classificação candidata: DISPLAY_ONLY; pode ser referência de regra em fluxo futuro.
- Automação indicada?: Não. A regra descreve resolução de mesa e não designa a ficha para rolar ou resolver testes.
- Dependências: Atributo, perícia, treinamento, Proficiência, efeito/Mestre.
- Observações: Etapas 2 e 3 da resolução continuam na p. 5; p. 4 começa o procedimento.
- Ambiguidades: Nenhuma para o sucesso básico descrito; não define qual bônus se aplica em todo tipo de teste.
- Status: REVISED, pp. 4–5 texto/layout conferidos; não autoriza motor de testes.

## BOOK-003 — Vantagem e desvantagem

- Capítulo / Categoria: 1 / resolução e modificadores.
- Definição: Uma fonte líquida de vantagem rola 2d20 e usa o maior; uma de desvantagem usa o menor. Cada fonte adicional líquida aplica +2 ou −2, mantendo apenas dois dados. Fontes opostas cancelam uma a uma; repetições da mesma fonte não acumulam, salvo exceção explícita. Bônus de habilidades diferentes podem acumular quando aplicáveis; o mesmo benefício não acumula consigo mesmo. Regras específicas prevalecem.
- Seção / Página PDF: 1.3 / 5.
- Tipo: regra condicional/estado de resolução.
- Persistência provável: Fontes contextuais do teste se escopo futuro exigir (não decisão de schema).
- Classificação candidata: SESSION_STATE.
- Automação indicada?: Não. O livro descreve como resolver rolagem; a ficha não indica processamento automático.
- Dependências: Teste d20, fontes de modificador, habilidades, exceções de alcance/equipamento.
- Observações: Exemplos da p. 5 cobrem cancelamento e acúmulo (+1 + +1 = +2; repetição da mesma orientação não duplica).
- Ambiguidades: A elegibilidade de cada fonte depende da regra específica; não presumir catálogo nem aplicar modificadores globalmente.
- Status: REVISED, texto e layout conferidos visualmente em PDF p. 5; não autoriza regra executável.

## BOOK-004 — Arredondamento

- Capítulo / Categoria: 1 / matemática e unidades.
- Definição: Arredondar resultados fracionários para baixo salvo indicação específica. Distâncias de alcance, movimento e salto preservam as frações previstas; regra que determine incremento de 1,5 m segue esse incremento.
- Seção / Página PDF: 1.4 / 6.
- Tipo: regra transversal de arredondamento/unidade.
- Persistência provável: Regra de interpretação por cálculo (não decisão de schema).
- Classificação candidata: VALIDATION.
- Automação indicada?: Não por si só; cada cálculo precisa indicação explícita do design e CALC aprovado.
- Dependências: Fórmula e unidade de cada regra/CALC.
- Observações: Não aplicar truncamento genérico a distâncias.
- Ambiguidades: DECISION-028 define a etapa do arredondamento para fórmulas PV/PE específicas; esta passagem não decide outras fórmulas.
- Status: REVISED, texto e layout conferidos visualmente em PDF p. 6; não autoriza regra executável.

## BOOK-005 — Morte e estabilização

- Capítulo / Categoria: 1 / resolução e estado de combate.
- Definição: Teste oposto vence pelo maior resultado; empate favorece o atacante; iniciativa usa maior Velocidade. Ao chegar a 0 PV, personagem fica inconsciente e morrendo; em cada turno faz Fortitude contra CD 15. Três falhas causam morte; três sucessos estabilizam a 0 PV; cada ataque recebido enquanto morrendo soma uma falha. Recuperar PV até pelo menos 1 restaura consciência e ação normal.
- Seção / Página PDF: 1.5–1.6 / 6.
- Tipo: regra de resolução e estado.
- Persistência provável: Estado de sessão, se o escopo exigir (não decisão de schema).
- Classificação candidata: SESSION_STATE.
- Automação indicada?: Não. O trecho descreve resolução de mesa, sem indicação de controle automático na ficha.
- Dependências: Papel de atacante/defensor, Velocidade, PV, Fortitude, turno e ataques sofridos.
- Observações: A regra de morte pode depender de outras condições/efeitos fora deste trecho.
- Ambiguidades: UX e persistência desse estado não definidas; não assumir iniciativa além do desempate descrito.
- Status: REVISED, texto e layout conferidos visualmente em PDF p. 6; não autoriza motor de combate.

## BOOK-006 — Resistência e queda

- Capítulo / Categoria: 1 / resistência e dano ambiental.
- Definição: Resistência reduz à metade o dano do tipo correspondente. Altura segura de queda = 5 + Constituição em metros, contando Constituição negativa como 0. Acima dela, dano normal é 1d6 de Contusão por cada 3 m da altura total da queda, arredondando a quantidade de dados para baixo. Acrobacia pode evitar a queda/alcançar apoio quando houver oportunidade; reduções aplicáveis seguem regras específicas e redução à metade ocorre antes da RD conforme os exemplos citados. Arremesso horizontal não adiciona dano automaticamente; queda considera altura vertical real sem duplicar impacto já incluído.
- Seção / Página PDF: 1.7–1.8 / 6–7.
- Tipo: regra condicional, dano e ordem de aplicação.
- Persistência provável: Descrição/estado contextual ou defesa por tipo (não decisão de schema).
- Classificação candidata: DISPLAY_ONLY.
- Automação indicada?: Não. Não implementar resolvedor de dano/queda sem indicação explícita de design e escopo.
- Dependências: Tipo de dano, Constituição, altura vertical, oportunidade de Acrobacia, habilidade de redução e RD.
- Observações: Exemplo do livro: CON 4 dá altura segura de 9 m; queda de 9 m não causa dano normal, de 12 m causa 4d6. Fontes Pouso Controlado/Instinto de Queda são exemplos de habilidade; efeitos individuais devem ser consultados em suas entradas.
- Ambiguidades: A regra do exemplo usa altura total nos dados após ultrapassar a altura segura; não generalizar ordem/efeito de reduções além da referência explícita. Nenhuma automação indicada.
- Status: REVISED, texto e layout conferidos visualmente em PDF pp. 6–7; não autoriza regra executável.

## BOOK-007 — Personagem

- Capítulo / Categoria: 2 / identidade.
- Definição: Criação liga escolhas, atributos, Base, personalidade e objetivo.
- Seção / Página PDF: 2.1 / 8.
- Tipo: entidade/relação.
- Persistência provável: Ficha (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Template e membros separados.
- Observações: Conceito RPG não é conta.
- Ambiguidades: Fronteira de agregado na SPEC-003.
- Status: INITIAL; não autoriza regra executável.

## BOOK-008 — Sete atributos

- Capítulo / Categoria: 2 / atributos.
- Definição: Força, Velocidade, Inteligência, Carisma, Constituição, Técnica, Poder; valor é bônus.
- Seção / Página PDF: 2.2 / 8–9.
- Tipo: valor/enum.
- Persistência provável: Sete valores da ficha (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Limites e escolhas.
- Observações: Negativos têm tratamento específico em distâncias.
- Ambiguidades: Não automatizar aquisição de bônus.
- Status: INITIAL; não autoriza regra executável.

## BOOK-009 — Limites de atributos

- Capítulo / Categoria: 2 / criação.
- Definição: Valores iniciais e limites diferem de bônus somente em testes.
- Seção / Página PDF: 2.2 / 9.
- Tipo: regra/pré-requisito.
- Persistência provável: Validação candidata (não decisão de schema).
- Classificação candidata: VALIDATION.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Nível e atributo.
- Observações: Não confundir com ranks.
- Ambiguidades: Validação de edição manual a especificar.
- Status: INITIAL; não autoriza regra executável.

## BOOK-010 — Alcance por atributo

- Capítulo / Categoria: 2 / distância.
- Definição: Fórmula própria e atributo único; alcance/área distintos.
- Seção / Página PDF: 2.2 / 9–10.
- Tipo: cálculo/valor.
- Persistência provável: Fórmula e unidade se estruturada (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Atributo/efeito.
- Observações: Frações preservadas.
- Ambiguidades: Automação por campo exige indicação.
- Status: INITIAL; não autoriza regra executável.

## BOOK-011 — Variante Pessoal

- Capítulo / Categoria: 2 / opções.
- Definição: Escolha com benefícios próprios além da base comum.
- Seção / Página PDF: 2.3 / 10–12.
- Tipo: catálogo/entidade.
- Persistência provável: Definição e escolha/snapshot (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Atributos/recursos.
- Observações: Seis opções e seus benefícios resumidos em CHARACTER-PROGRESSION.md; catálogo de Variante não requer transcrição integral nesta etapa.
- Ambiguidades: Efeitos manuais conforme UX-002.
- Status: INITIAL; não autoriza regra executável.

## BOOK-012 — PV e PE

- Capítulo / Categoria: 2 / recursos.
- Definição: Atual/máximo e ganhos retroativos definidos na base de criação.
- Seção / Página PDF: 2.3 / 10.
- Tipo: cálculo/estado.
- Persistência provável: Valores atuais e entradas aprovadas (não decisão de schema).
- Classificação candidata: AUTOMATIC_CALCULATION.
- Automação indicada?: Sim, somente a parte explicitada na observação; restante não confirmado.
- Dependências: FOR/CON/POD/nível e ajustes.
- Observações: Indicação explícita PENPOT-005/006; CALC-101/102.
- Ambiguidades: Arredondamento DECISION-028; sem código.
- Status: INITIAL; não autoriza regra executável.

## BOOK-013 — Movimento

- Capítulo / Categoria: 2 / distância.
- Definição: Deslocamento normal e movimento concedido são distintos.
- Seção / Página PDF: 2.3 / 11.
- Tipo: cálculo/regra.
- Persistência provável: Valor/modalidade e ajustes (não decisão de schema).
- Classificação candidata: AUTOMATIC_CALCULATION.
- Automação indicada?: Sim, somente a parte explicitada na observação; restante não confirmado.
- Dependências: VEL, modalidade.
- Observações: PENPOT-015 indica deslocamento calculado.
- Ambiguidades: Limites por modalidade a validar.
- Status: INITIAL; não autoriza regra executável.

## BOOK-014 — Personalidade

- Capítulo / Categoria: 2 / opções.
- Definição: Traço/passivos e habilidade vinculada; relação com poder.
- Seção / Página PDF: 2.4 / 12–17.
- Tipo: catálogo/relação.
- Persistência provável: Escolha e campos estruturados/textuais (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Habilidade e Individualidade.
- Observações: 17 entradas no outline; sem catálogo completo.
- Ambiguidades: Bônus/contadores manuais no Penpot.
- Status: INITIAL; não autoriza regra executável.

## BOOK-015 — Objetivo

- Capítulo / Categoria: 2 / narrativa.
- Definição: Objetivo orienta recompensas concedidas pelo Mestre.
- Seção / Página PDF: 2.5 / 17.
- Tipo: texto narrativo/regra.
- Persistência provável: Provável texto; local indefinido (não decisão de schema).
- Classificação candidata: GM_DECISION.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Personalidade/recompensas.
- Observações: Campo removido do design.
- Ambiguidades: DECISION-026.
- Status: INITIAL; não autoriza regra executável.

## BOOK-016 — Nível, XP e proficiência

- Capítulo / Categoria: 3 / progressão.
- Definição: Tabela relaciona XP, nível e bônus de proficiência.
- Seção / Página PDF: 3.1–3.2 / 18.
- Tipo: catálogo/cálculo.
- Persistência provável: Nível/XP; tabela versionada (não decisão de schema).
- Classificação candidata: AUTOMATIC_CALCULATION.
- Automação indicada?: Sim, somente a parte explicitada na observação; restante não confirmado.
- Dependências: Nível → proficiência.
- Observações: Só proficiência automática indicada PENPOT-009; XP manual.
- Ambiguidades: Não automatizar subida de nível pelo XP.
- Status: INITIAL; não autoriza regra executável.

## BOOK-017 — Progressão de escolhas

- Capítulo / Categoria: 3 / progressão.
- Definição: Básicas, escolhidas e Estilo têm faixas de liberação.
- Seção / Página PDF: 3.3; 4.2 / 19; 31.
- Tipo: regra/relação.
- Persistência provável: Escolhas e requisitos (não decisão de schema).
- Classificação candidata: VALIDATION.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Especialização/nível.
- Observações: Básicas por nível explicitadas; CALC-111.
- Ambiguidades: Escolhas internas exigem decisão/entrada.
- Status: INITIAL; não autoriza regra executável.

## BOOK-018 — Talentos

- Capítulo / Categoria: 3 / opções.
- Definição: Catálogo de opções com requisitos e exceções de repetição.
- Seção / Página PDF: 3.4 / 19–29.
- Tipo: catálogo/pré-requisito.
- Persistência provável: Definições e registros na ficha (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Nível, atributos.
- Observações: Livro declara 75 opções; não extraídas nesta entrega.
- Ambiguidades: Bônus permanecem manuais; não popular catálogo.
- Status: INITIAL; não autoriza regra executável.

## BOOK-019 — Tipos/especializações

- Capítulo / Categoria: 4 / Individualidade.
- Definição: Emissora, Transformação e Mutante definem a especialização primária e catálogo de progressão; seis básicas liberadas nos níveis 1,3,5,7,9,12 e onze escolhidas do nível 2 ao 12 em faixas 2/6/10, sem Rank. Habilidades liberadas e efeitos aplicados são coisas distintas.
- Seção / Página PDF: 4.1–4.2 / 30–52.
- Tipo: enum/catálogo/relação.
- Persistência provável: Escolha compartilhada (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Apenas liberação/contagem de Básicas por nível/especialização está indicada por PENPOT-053/058 (CALC-111). Efeitos das habilidades não são automaticamente autorizados; UX-002/006 e DECISION-029 separam liberação de aplicação.
- Dependências: Base e nível.
- Observações: [SPECIALIZATIONS](SPECIALIZATIONS.md) mapeia pp. 30–56: Tipos/progressão geral, básicas e índices das 27 escolhíveis para Emissora, Transformação e Mutante, além dos estágios dos nove Estilos. Efeitos individuais das escolhíveis aguardam extração específica; automação dos Estilos permanece sujeita à DECISION-029.
- Ambiguidades: DECISION-029; limites de troca; gatilhos e efeitos aplicáveis exigem regra/design específicos; restante do capítulo não lido integralmente.
- Status: REVISED parcialmente por leitura textual/visual de pp. 30–56; não autoriza regra executável sem decisão explícita de escopo.

## BOOK-020 — Estilos de Domínio

- Capítulo / Categoria: 4 / Individualidade.
- Definição: Progressão de Estilo principal por estágios.
- Seção / Página PDF: 4.3 / 53–56.
- Tipo: catálogo/regra.
- Persistência provável: Escolha e escolhas internas (não decisão de schema).
- Classificação candidata: AUTOMATIC_CALCULATION.
- Automação indicada?: Sim, somente a parte explicitada na observação; restante não confirmado.
- Dependências: Nível/gatilho/alternativas.
- Observações: Automáticos explicitados PENPOT-035/052; catálogo incompleto.
- Ambiguidades: DECISION-029 antes de efeitos executáveis.
- Status: INITIAL; não autoriza regra executável.

## BOOK-021 — Base

- Capítulo / Categoria: 4 / construção.
- Definição: Base fixa após criação: Conceito, Limites Fundamentais, Qualidades e Defeitos. Qualidades consomem e Defeitos concedem Potencial; saldo de criação mínimo 0, com até +5 no PI Máximo conforme livro, mas Penpot determina PI Máximo bruto manual e proíbe derivação por Potencial/Q/D.
- Seção / Página PDF: 4.4 / 56–59.
- Tipo: entidade/composto.
- Persistência provável: Texto e módulos (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA; VALIDATION para saldo/compatibilidade. AUTOMATIC_CALCULATION do saldo não aprovada.
- Automação indicada?: PENPOT-036 explicita entrada manual de PI Máximo bruto; não calcular a partir de Potencial/Qualidades/Defeitos. PENPOT-046/047 estruturam os registros, sem aplicação automática de bônus.
- Dependências: Individualidade, Estilo, Especialização, Modificações/Técnicas e escolhas de Fonte/Reserva/Recuperação/Conversão.
- Observações: [BASE](BASE.md) contém rastreio das regras; distinta da Técnica e imutável estruturalmente após criação. Qualidade reduz custo somente de Modificação diretamente relacionada, sem custo duplicado.
- Ambiguidades: critérios/aprovação contextual de Graus; cálculo/persistência do saldo; relação direta com Modificação; alterações excepcionais remetem ao Livro do Mestre ausente (DECISION-033).
- Status: REVISED por leitura textual/visual de pp. 56–59; regras sem aprovação automática de produto.

## BOOK-022 — Qualidades e Defeitos

- Capítulo / Categoria: 4 / construção.
- Definição: Módulos graduados com benefício/prejuízo real.
- Seção / Página PDF: 4.4 / 57–59.
- Tipo: entidade/enum/regra.
- Persistência provável: Nome/grau/descrição/gatilho (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Base e compatibilidade.
- Observações: Q1–Q5 e D1–D5, sem gerar PI máximo na UI.
- Ambiguidades: Compatibilidade exige avaliação do Mestre.
- Status: INITIAL; não autoriza regra executável.

## BOOK-023 — Potencial e Saldo

- Capítulo / Categoria: 4 / orçamento.
- Definição: Orçamento inicial da Base distinto de PI/PT.
- Seção / Página PDF: 4.4 / 59.
- Tipo: cálculo/valor.
- Persistência provável: Possível registro descritivo (não decisão de schema).
- Classificação candidata: DISPLAY_ONLY.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Gastos da criação.
- Observações: [BASE](BASE.md) mapeia Potencial/saldo de criação. Fórmula existe, mas PI bruto é manual no design (PENPOT-036); não derivar PI Máximo de saldo/Qualidades/Defeitos.
- Ambiguidades: Persistência/uso do saldo de Potencial não definida; não confundir regra de criação com cálculo de PI Máximo.
- Status: REVISED por leitura textual/visual de p. 59; não autoriza cálculo de PI Máximo.

## BOOK-024 — Fonte e Recuperação

- Capítulo / Categoria: 4 / energia.
- Definição: Condição/recurso e ritmo de reabastecimento PI.
- Seção / Página PDF: 4.5 / 60–61.
- Tipo: valor/regra.
- Persistência provável: Descrição e taxa quando aplicável (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Fonte disponível e capacidade.
- Observações: [ENERGY](ENERGY.md) mapeia tipos, percentuais, fonte, durações e custos. PENPOT-039/040 registra Fonte/Recuperação para consulta; sem execução automática.
- Ambiguidades: Sem regra de Produto para registrar/completar descansos, transações de recuperação ou automatizar janelas de sessão.
- Status: REVISED por leitura textual/visual de pp. 60–61; não autoriza motor de recuperação.

## BOOK-025 — Reserva e PI

- Capítulo / Categoria: 4 / energia.
- Definição: Capacidade Base e PI máximo; disponível desconta comprometido.
- Seção / Página PDF: 4.5 / 61–62.
- Tipo: valor/cálculo/estado.
- Persistência provável: PI bruto/atual/reservado (não decisão de schema).
- Classificação candidata: AUTOMATIC_CALCULATION.
- Automação indicada?: Sim, somente a parte explicitada na observação; restante não confirmado.
- Dependências: PI bruto manual e reservado.
- Observações: [ENERGY](ENERGY.md) separa Reserva de criação, PI máximo bruto, reservado, disponível, atual e temporário. PI bruto manual (PENPOT-036/080); somente disponível = bruto − reservado é calculado no design (PENPOT-007/079); o saldo livre não subtrai reserva novamente.
- Ambiguidades: Não confundir Reserva de criação com PI reservado.
- Status: REVISED por leitura textual/visual de pp. 61–62; não autoriza cálculo de PI bruto.

## BOOK-026 — Conversão Corporal

- Capítulo / Categoria: 4 / energia.
- Definição: Taxa de PE pagos para PI, respeitando capacidade livre.
- Seção / Página PDF: 4.5 / 62.
- Tipo: regra/relação.
- Persistência provável: Taxa/registro (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: PE disponível, PI reservado.
- Observações: [ENERGY](ENERGY.md) mapeia graus D1/Padrão/Q1–Q5, taxa e regras de pagamento/capacidade. Sem conversão universal inversa.
- Ambiguidades: Fluxo executável de converter não aprovado.
- Status: REVISED por leitura textual/visual de p. 62; taxa é registro, execução/transação não aprovada.

## BOOK-027 — Instintiva e Trivial

- Capítulo / Categoria: 4 / manifestação.
- Definição: Instintiva G0 e Trivial sem efeito mecânico relevante são dimensões distintas.
- Seção / Página PDF: 4.6 / 63.
- Tipo: regra/estado.
- Persistência provável: Registro se necessário (não decisão de schema).
- Classificação candidata: DISPLAY_ONLY.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Base/Arquétipo.
- Observações: [MANIFESTATIONS](MANIFESTATIONS.md) mapeia a única Instintiva (G0/0 PT), uso Trivial sem efeito mecânico gratuito, anatomia natural e fronteira com Técnicas (§4.7).
- Ambiguidades: Não oferecer Técnica gratuita nem classificar automaticamente prosa livre como uso trivial/instintivo.
- Status: REVISED por leitura textual/visual de p. 63; não autoriza regra executável.

## BOOK-028 — Técnica e Grau

- Capítulo / Categoria: 4 / construção.
- Definição: Aplicação aprendida; Grau define desenvolvimento/PT e Espaços-base.
- Seção / Página PDF: 4.7 / 63–64.
- Tipo: entidade/enum/relação.
- Persistência provável: Registro composto (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Base, treinamento e requisitos.
- Observações: [TECHNIQUES](TECHNIQUES.md) mapeia G0–G5, referência, PT e Espaços-base. Penpot confirma seleção manual de G1–G5; Grau não deriva do nível nem aumenta dano/alcance/duração.
- Ambiguidades: Critérios de classificação e requisitos dependem do Livro do Mestre §1.3 ausente (DECISION-033); custo PT é regra do livro, fluxo de transação ainda não especificado.
- Status: REVISED por leitura textual/visual de pp. 63–64; não autoriza execução de Técnica.

## BOOK-029 — Ficha da Técnica

- Capítulo / Categoria: 4 / estrutura.
- Definição: Campos de identidade, aplicação, parâmetros, efeito e construção.
- Seção / Página PDF: 4.7 / 64.
- Tipo: entidade/composto.
- Persistência provável: Composto; não tabela única (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Arquétipo, Modificações, Limitações.
- Observações: [TECHNIQUES](TECHNIQUES.md) enumera os campos; reativas/automáticas incluem Gatilho, Momento e Frequência. Penpot separa criação em rascunho/etapas e não executa nem paga PI no cadastro.
- Ambiguidades: DECISION-027 Ataque/CD; conteúdo detalhado das etapas futuras 4.8–4.14 e aprovação visual pendente.
- Status: REVISED por leitura textual/visual de pp. 63–64; não define schema nem motor de execução.

## BOOK-030 — Arquétipos e DP/Maestria

- Capítulo / Categoria: 4 / resolução.
- Definição: Modelos de ação, resolução e efeito com propriedades incluídas; DP depende do atributo, Maestria da Proficiência, com referências por Arquétipo e alcance/área.
- Seção / Página PDF: 4.8 / 64–68.
- Tipo: catálogo/cálculo.
- Persistência provável: Definição/seleção e parâmetros da Técnica (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA + VALIDATION; fórmulas de efeito sem CALC autorizado.
- Automação indicada?: Penpot PENPOT-128/129/131 orienta estrutura/atributo/alcance-área; não indica execução automática de dano/cura/RD. CALC-110/113–115 cobrem Ataque/CD em escopo próprio.
- Dependências: Atributo, Proficiência/Maestria, Arquétipo, Técnica, Intensidade e regras referidas de combate.
- Observações: [ARCHETYPES](ARCHETYPES.md) resume os 13 Arquétipos, DP/Maestria, dano, alcance e área; conferido visualmente pp. 64–68.
- Ambiguidades: Efeitos completos dependem de seções cruzadas e Livro do Mestre (§1.3, ausente, DECISION-033); nenhuma fórmula de efeito automatizada por mera presença no livro.
- Status: REVISED por leitura textual/visual de pp. 64–68; não autoriza motor de resolução.

## BOOK-031 — Modificações e Espaços

- Capítulo / Categoria: 4 / construção.
- Definição: Menor/Maior/Excepcional custam 1/2/3; finais compõem ocupados.
- Seção / Página PDF: 4.9 / 68–71.
- Tipo: catálogo/cálculo.
- Persistência provável: Registros de construção (não decisão de schema).
- Classificação candidata: AUTOMATIC_CALCULATION.
- Automação indicada?: Sim, somente a parte explicitada na observação; restante não confirmado.
- Dependências: Grau/Qualidade/desconto aprovado.
- Observações: [MODIFICATIONS](MODIFICATIONS.md) resume o catálogo completo de 24 referências (9 Menores/9 Maiores/6 Excepcionais). PENPOT-114 e CALC-118–121 mapeiam custos brutos/finais, soma de ocupados e livres; todas as CALCs seguem NOT_IMPLEMENTATION_READY.
- Ambiguidades: Avaliação de Qualidade diretamente compatível e capacidade extra dependem de fonte/validação; DECISION-025 permanece para validar referências editoriais externas já localizadas e snapshot.
- Status: REVISED por leitura textual/visual de pp. 68–71; não autoriza executar efeitos das Modificações.

## BOOK-032 — Limitações

- Capítulo / Categoria: 4 / construção.
- Definição: Prejuízo específico real da Técnica, adicional à Base, pode conceder +1/+2/+3 Espaços por avaliação Leve/Relevante/Severa; causas em cadeia e equivalentes são julgados juntos.
- Seção / Página PDF: 4.10 / 72–73.
- Tipo: regra/enum.
- Persistência provável: Descrição/fonte/extras informados (não decisão de schema).
- Classificação candidata: GM_DECISION + STRUCTURED_DATA; capacidade total tem cálculo indicado separadamente em CALC-117.
- Automação indicada?: PENPOT-142/149 exige extras avaliados/aprovados e fonte identificada; não conceder pelo nome. Aplicação em sessão não automatizada.
- Dependências: Impacto real, Mestre, capacidade-base/Grau, outras limitações em cadeia, Defeitos/Base, consequência Extrema, Aprimoramentos.
- Observações: [LIMITATIONS](LIMITATIONS.md) lista 13 tipos e regras de concentração, autodano, PE/PI e auditoria. Defeitos/Limites da Base e consequência obrigatória Extrema não concedem Espaços novamente.
- Ambiguidades: Critérios humanos/contextuais e regras de sessão; Livro do Mestre ausente para critérios referidos (DECISION-033). CALC-117 `NOT_IMPLEMENTATION_READY`.
- Status: REVISED por leitura textual/visual de pp. 72–73; não autoriza resolver efeitos em jogo.

## BOOK-033 — Intensidade

- Capítulo / Categoria: 4 / uso.
- Definição: Modos Básica/Potencializada/Extrema custam 2/4/8 PI e escalam apenas benefício numérico principal indicado (normal/+metade/dobro), com consequência concreta obrigatória na Extrema.
- Seção / Página PDF: 4.11 / 73–74.
- Tipo: enum/regra/cálculo/estado de sessão.
- Persistência provável: Modo escolhido em uso e descrição/consequência registrada (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA + SESSION_STATE; cálculo de efeitos não aprovado.
- Automação indicada?: Não foi localizado comentário para executar efeito por Intensidade. PENPOT-140 proíbe extrair automaticamente bônus, ações ou descontos do texto livre.
- Dependências: Arquétipo, Maestria, Modificações, arma/golpe, forma de resolução, consequência Extrema, PI e Limites da Base.
- Observações: [INTENSITY](INTENSITY.md) registra os tipos escaláveis e campos que não aumentam automaticamente; consequências de Extrema não geram Espaços.
- Ambiguidades: Modelos equivalentes para funções não numéricas e execução de sessão precisam de especificação/RQ. Fórmulas referidas a outras seções devem ser validadas no escopo próprio.
- Status: REVISED por leitura textual/visual de pp. 73–74; não autoriza motor de execução.

## BOOK-034 — Reações, duração e pagamento

- Capítulo / Categoria: 4 / uso.
- Definição: Reações compartilham um limite por rodada; gatilho/momento/frequência, duração/encerramento, recarga e forma de pagamento de PI são dimensões distintas.
- Seção / Página PDF: 4.12 / 74–76.
- Tipo: regra/estado/valor.
- Persistência provável: Campos de Técnica (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Ação, recurso e evento.
- Observações: Rajada distribui golpes sem duplicar dano de arma/bônus; Consumo, Reserva e Consumo Contínuo têm efeitos distintos. Cadastro/consulta não paga PI (PENPOT-135/086/101).
- Ambiguidades: Sem RQ fechado para estado/resolução de sessão, concorrência de eventos e persistência de recursos.
- Status: REVISED por leitura textual e conferência visual de pp. 74–76; não autoriza regra executável.

## BOOK-035 — Passivas, criações e invocações

- Capítulo / Categoria: 4 / uso.
- Definição: Passivas têm formas de pagamento/ativação próprias; ajudantes e estruturas não recebem ações autônomas só por aparência ou quantidade.
- Seção / Página PDF: 4.13 / 76–77.
- Tipo: regra/relação.
- Persistência provável: Prováveis registros específicos (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA + SESSION_STATE.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Reserva, ações e potência.
- Observações: Passivas usam PT/Aprimoramentos de Técnicas; Ação Independente ocupa 3 Espaços para uma ação por rodada da manifestação; reserva para manter criatura pode ser separada; estrutura começa RD 0 e PV do modelo de Barreira.
- Ambiguidades: Especificação de execução em sessão, controle e persistência de invocações/criações pendente; sem concessão de turnos independentes implícitos.
- Status: REVISED por leitura textual e conferência visual de pp. 76–77; não autoriza regra executável.

## BOOK-036 — Aprimoramentos

- Capítulo / Categoria: 4 / progressão.
- Definição: Desenvolvimento de uma Técnica avaliando a mudança aprendida, com custo por Grau, progressão por mesmo aspecto, limites de Espaços/eficiência e preservação da Base. Espaços-base já incluídos no Grau da Técnica não são cobrados novamente.
- Seção / Página PDF: 4.14; 5.4 / 77–78; 90–92.
- Tipo: relação/regra.
- Persistência provável: Registro de melhoria (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Técnica e PT.
- Observações: Enquadramento de mudança aprendida em [UPGRADES-DEVELOPMENT](UPGRADES-DEVELOPMENT.md), §4.14 pp. 77–78; catálogo e progressão em [TRAINING](TRAINING.md), §5.4, PDF 90–92. Grau do Aprimoramento não substitui Grau da Técnica; eficiência tem piso e progressão própria.
- Ambiguidades: Mestre classifica dificuldade; Livro do Mestre §1.3 ausente (DECISION-033). Compra/modelo de histórico não fechado.
- Status: REVISED por leitura textual/visual de pp. 77–78 e 90–92; não autoriza regra executável.

## BOOK-037 — Exemplos de criação

- Capítulo / Categoria: 4 / exemplos.
- Definição: Roteiro de criação seguido por adaptações demonstrativas; seus números e escolhas pertencem aos respectivos casos.
- Seção / Página PDF: 4.15 / 78–88.
- Tipo: texto narrativo.
- Persistência provável: Referência, não catálogo nem seed (não decisão de schema).
- Classificação candidata: NOT_RELEVANT_TO_SHEET.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Regras precedentes.
- Observações: Cinco exemplos completos e tabela de aplicações em [CREATION-EXAMPLES](CREATION-EXAMPLES.md). Seções normativas citadas continuam sendo fontes primárias; exemplos não criam defaults/templates.
- Ambiguidades: Eventual reutilização como conteúdo de demonstração/template exige decisão explícita de produto.
- Status: REVISED após leitura textual e conferência visual de pp. 78–88; não autoriza regra executável nem seed.

## BOOK-038 — Treinamento e PT

- Capítulo / Categoria: 5 / evolução.
- Definição: Treinamentos requerem pré-requisitos e uma semana de treino; PT é moeda de desenvolvimento, com recebimento regular, extraordinário, saldo não gasto e custos de Técnicas, atributos, Aprimoramentos, Expansão de Reserva e outros treinamentos. A seção 5.6 possui 14 entradas catalogadas em [TRAINING](TRAINING.md).
- Seção / Página PDF: 5.1–5.6 / 89–95.
- Tipo: entidade/regra/catálogo/recurso.
- Persistência provável: Registro de PT recebido e compras efetivadas; formato e histórico são decisão futura, não schema aprovado.
- Classificação candidata: STRUCTURED_DATA para entradas/custos; VALIDATION para requisitos e limites.
- Automação indicada?: Somente saldo disponível está indicado em PENPOT-066; cálculos de efeitos não estão confirmados. Consultar [CALCULATIONS](../CALCULATIONS.md) — CALC-112 continua não pronto.
- Dependências: Nível, treinamento, Técnica, atributos, requisitos, Grau, Base, compra/histórico, RESERVA/PI.
- Observações: Custos da seção 5 e entradas específicas em [TRAINING](TRAINING.md). Exemplo PENPOT 25 − 8 = 17 é ilustrativo, não valor inicial de produto.
- Ambiguidades: Reembolso/estorno, correção de compra, saldo negativo e concorrência não fechados; treinamento de uma semana é regra de mesa, sem automação indicada.
- Status: REVISED por leitura textual/visual de pp. 89–95; não autoriza regra executável.

## BOOK-039 — Perícias e treino

- Capítulo / Categoria: 6 / testes.
- Definição: Atributo + proficiência se treinada, sem duplicar treino.
- Seção / Página PDF: 6.1 / 96–97.
- Tipo: catálogo/relação/cálculo.
- Persistência provável: Treino e Outros por perícia (não decisão de schema).
- Classificação candidata: AUTOMATIC_CALCULATION.
- Automação indicada?: Sim, somente a parte explicitada na observação; restante não confirmado.
- Dependências: Atributos/proficiência/automáticos.
- Observações: PENPOT-010–013; 23 distintas, Acrobacia repetida na continuação.
- Ambiguidades: Acrobacia repete no cabeçalho no início da p. 97 como continuação, não criar 24ª linha. CALC-105 ainda não pronto.
- Status: REVISED por leitura textual e conferência visual das pp. 96–97; não autoriza regra executável.

## BOOK-040 — Defesa passiva/Esquiva/Bloqueio/Previsão

- Capítulo / Categoria: 7 / defesas.
- Definição: Três defesas reativas, defesa passiva quando não há Reação e contra-ataques condicionais.
- Seção / Página PDF: 7.2 / 99–101.
- Tipo: regra/cálculo.
- Persistência provável: Entradas e resultados indicados (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA para entradas; cálculos de modificador indicados pelo design, execução em sessão.
- Automação indicada?: Penpot indica leituras de Defesa Passiva/Esquiva/Bloqueio, não rolagem ou resolução de efeitos.
- Dependências: VEL/TEC/treino/ajustes.
- Observações: [DEFENSES](DEFENSES.md); PENPOT-014/016/017/021/023/024; CALC-106/108/109 permanecem `NOT_IMPLEMENTATION_READY`.
- Ambiguidades: Validação de bônus aplicáveis, ordem/limites e automação dos valores pendentes; resolução de Reação/contra-ataque não aprovada.
- Status: REVISED por leitura textual e conferência visual de pp. 99–101; não autoriza resolução automática em sessão.

## BOOK-041 — Ações e manobras

- Capítulo / Categoria: 7 / combate.
- Definição: Categorias de ação e custo de turno/movimento (§7.3), seguidas de manobras (§7.4).
- Seção / Página PDF: 7.3–7.4 / 101–117.
- Tipo: catálogo/regra.
- Persistência provável: Texto consultável se escopo exigir (não decisão de schema).
- Classificação candidata: SESSION_STATE.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Turno/reação/movimento.
- Observações: §7.3 em [ACTION-TYPES](ACTION-TYPES.md), pp. 101–112; §7.4 em [MANEUVERS](MANEUVERS.md), pp. 112–116.
- Ambiguidades: Sem comentário Penpot específico para a resolução de manobras; as consequências e regras referidas devem ser consultadas por seção.
- Status: REVISED por leitura textual/visual de §§7.3–7.4, pp. 101–116; não autoriza execução automática em sessão.

## BOOK-042 — Críticos e estados de combate

- Capítulo / Categoria: 7 / combate.
- Definição: Tamanho, críticos, falhas, ferimentos e flanqueamento.
- Seção / Página PDF: 7.5–7.9 / 117–122.
- Tipo: regra/estado.
- Persistência provável: Provável contexto da sessão (não decisão de schema).
- Classificação candidata: SESSION_STATE.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Ataque e defesas.
- Observações: §7.5 em [CREATURE-SIZES](CREATURE-SIZES.md); §7.6 em [CRITICAL-HITS](CRITICAL-HITS.md); §7.7 em [CRITICAL-FAILURES](CRITICAL-FAILURES.md); §7.8 em [BRUTAL-INJURIES](BRUTAL-INJURIES.md); §7.9 em [FLANKING](FLANKING.md).
- Ambiguidades: DECISION-043 sobre intervalos/limites de altura. Críticos permanecem resolução de sessão sem interface Penpot indicada.
- Status: REVIEWED — §§7.5–7.9 lidas e conferidas textualmente/visualmente; DECISION-043 permanece aberta para porte por altura; não autoriza regra executável.

## BOOK-043 — Estamina/PI/exaustão

- Capítulo / Categoria: 7 / recursos.
- Definição: Custos de esforço e manifestações, estados em limiares de PE, Conversão Corporal e recuperação por descanso/Fonte.
- Seção / Página PDF: 7.10 / 122–124.
- Tipo: regra/estado.
- Persistência provável: Saldo e efeitos contextuais (não decisão de schema).
- Classificação candidata: SESSION_STATE; dados de máximo/registro de recuperação podem ser estruturados.
- Automação indicada?: Penpot indica cálculos de máximo PE/PI disponível (CALC-102/103), ainda `NOT_IMPLEMENTATION_READY`; registro de conversão/recuperação é consultável, sem execução pelo design.
- Dependências: §§2.3, 4.5, 4.11, 4.12, 7.2, 7.8 e 10.1; PENPOT-006/007/026/040/041.
- Observações: [STAMINA-PI-EXHAUSTION](STAMINA-PI-EXHAUSTION.md) mapeia pp. 122–124; saldos/consumo/descansos permanecem contexto de sessão. PI temporário separado; reserva não é gasto duplicado.
- Ambiguidades: Não assumir recuperação/consumo universal; execução de pagamentos, conversão e descanso não foi indicada no design. Limites e sincronização de edição de saldos ficam para SPEC/RQ.
- Status: REVIEWED — leitura textual e visual de §7.10, pp. 122–124; não autoriza implementar executor de recursos.

## BOOK-068 — Ataque em Conjunto

- Capítulo / Categoria: 7 / combate.
- Definição: Manobra com ações padrão reservadas por participantes, execução no turno do último na Iniciativa e benefícios condicionados a todos acertarem.
- Seção / Página PDF: 7.11 / 124–125.
- Tipo: regra/estado de sessão.
- Persistência provável: Estado temporário de combate (não decisão de schema).
- Classificação candidata: SESSION_STATE.
- Automação indicada?: Não confirmada; sem comentário Penpot sobre execução/manobra.
- Dependências: §§1.1, 4.11, 7.1–7.4, 7.6 e 7.12; Reações.
- Observações: [COMBINED-ATTACK](COMBINED-ATTACK.md) registra preparação, reserva, execução, sucesso/falha e o exemplo.
- Ambiguidades: A elegibilidade do caso “combinação não puder ocorrer” e o tratamento dos custos nesse caso não são especificados; permanecem decisão contextual do Mestre, sem automatização presumida.
- Status: REVIEWED — leitura textual e visual de §7.11, pp. 124–125; não autoriza regra executável.

## BOOK-044 — Dano, resistência, RD e barreira

- Capítulo / Categoria: 7 / dano.
- Definição: Tipos de dano, ordem de resistência/RD, barreira, exceções de acúmulo e aumentos percentuais.
- Seção / Página PDF: 7.12 / 125–126.
- Tipo: regra/enum.
- Persistência provável: Linhas por tipo/contexto (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA para registros por tipo/contexto; resolução de dano é SESSION_STATE e não está especificada como motor.
- Automação indicada?: Penpot formaliza resistência por linha e sua semântica (metade, depois RD); não define fluxo genérico de cálculo/aplicação de dano. Aumentos percentuais do livro não têm automação indicada.
- Dependências: §§1.1, 4.8, 4.13, 7.2, 7.6, 7.11, 7.16 e 7.17; PENPOT-164–169; CALC-001/002.
- Observações: [DAMAGE-TYPES](DAMAGE-TYPES.md) mapeia tipos, ordem e exceções; PENPOT-164–169 especifica tabela repetível/toggles. PENPOT-027 é histórico resolvido: antigo campo RD foi retirado.
- Ambiguidades: Escopo de um resolvedor automático de dano não especificado; tipos/contextos são editáveis e o texto não deve ser interpretado automaticamente. Toggle não concede imunidade universal.
- Status: REVIEWED — leitura textual/visual de §7.12, pp. 125–126, e comentários pertinentes lidos no MCP; sem motor de dano aprovado.

## BOOK-045 — Terreno e visibilidade

- Capítulo / Categoria: 7 / ambiente.
- Definição: Sufocamento, terrenos, dor, disparos/escudos e condições de visibilidade/cobertura interferem em testes e uso.
- Seção / Página PDF: 7.13–7.18 / 126–129.
- Tipo: regra/estado.
- Persistência provável: Descrição contextual (não decisão de schema).
- Classificação candidata: SESSION_STATE / GM_DECISION.
- Automação indicada?: Não confirmada; §7.13 não tem comentário Penpot específico para execução ou contador de fôlego.
- Dependências: Constituição, Fortitude, dano verdadeiro (§7.12), condições (§10.1), ambiente/alvo.
- Observações: §7.13 em [SUFFOCATION](SUFFOCATION.md), p. 126; §7.14 em [TERRAIN](TERRAIN.md), pp. 126–127; §7.15 em [PAIN](PAIN.md), p. 127; §7.16 em [SHOTS-AND-SHIELDS](SHOTS-AND-SHIELDS.md), p. 127; §7.17 em [COVERAGE](COVERAGE.md), pp. 127–128; §7.18 em [CONCEALMENT](CONCEALMENT.md), pp. 128–129.
- Ambiguidades: DECISION-044 para sufocamento automatizado; DECISION-045 para gatilho/escopo da Dor; duração/encerramento de Enjoado depende de §10.1; modificadores ambientais e visibilidade permanecem contextuais.
- Status: REVIEWED — §§7.13–7.18 lidas/conferidas textualmente e visualmente; DECISION-044/045 permanecem abertas; comentários Penpot de cobertura/ocultação ainda não verificados diretamente no MCP; nenhuma regra executável autorizada.

## BOOK-046 — Equipamento e conservação

- Capítulo / Categoria: 8 / inventário.
- Definição: Traje, suporte, armas e estado próprio do item.
- Seção / Página PDF: 8.1–8.4 / 130–135.
- Tipo: entidade/catálogo.
- Persistência provável: Inventário quantidade/peso/estado (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Catálogo/snapshot.
- Observações: §§8.1–8.4 em [SUPPORT-EQUIPMENT](SUPPORT-EQUIPMENT.md), pp. 130–136: traje/equipe, exemplos de suporte, armas corpo a corpo/à distância, escudos, uniformes, munições, itens gerais, conservação e reparo. PENPOT-072/073/089/109 orientam registro, criação e seleção; adicionar ao inventário não equipa, usa, consome ou compra automaticamente.
- Ambiguidades: Redução 1d6 do traje e aplicação aos tipos de dano (DECISION-046); escopo/teto para +1,5 m do traje (DECISION-047); unidade do Peso e relação com capacidade de carga (DECISION-048); asterisco em Escudo Grande sem nota encontrada (DECISION-049); valores ausentes “?” preservados, sem tratá-los como zero.
- Status: REVIEWED — §§8.1–8.4, pp. 130–136, mapeadas textualmente e conferidas visualmente; ambiguidades listadas permanecem abertas e nenhum catálogo de produção/regra executável está aprovado.

## BOOK-047 — Dinheiro, preços e reparo

- Capítulo / Categoria: 8 / economia.
- Definição: Compra/venda, munição, melhorias e reparos.
- Seção / Página PDF: 8.5–8.6 / 136–140.
- Tipo: regra/catálogo.
- Persistência provável: Saldo e itens separados (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Item/campanha.
- Observações: §§8.5–8.6 em [SUPPORT-EQUIPMENT](SUPPORT-EQUIPMENT.md), pp. 136–140: preços de referência, pacote inicial, compra/venda, sete melhorias de equipamento e custos/condições de reparo. PENPOT-068 separa saldo manual de preço/registro; PENPOT-109 não debita ao consultar/selecionar; não há notas Penpot capturadas que indiquem automatizar melhorias/reparos.
- Ambiguidades: Compra/venda como transação, ajuste de preço, auditoria e disponibilidade (DECISION-050); aplicação do pacote inicial à ficha (DECISION-051); representação das melhorias instaladas e base de valor de referência na instância (DECISION-052).
- Status: REVIEWED — §§8.5–8.6, pp. 136–140, mapeadas textualmente e conferidas visualmente; operações de produto e automação não aprovadas; nenhuma regra executável criada.

## BOOK-048 — Propriedades especiais

- Capítulo / Categoria: 8 / equipamento.
- Definição: Funções especiais de armas/munições/suporte e modelos.
- Seção / Página PDF: 8.7 / 141–144.
- Tipo: catálogo/regra.
- Persistência provável: Propriedades do item (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Item/requisitos.
- Observações: §8.7 em [EQUIPMENT-PROPERTIES](EQUIPMENT-PROPERTIES.md), pp. 141–144: propriedades de armas corpo a corpo/à distância, munições especiais, proteção, acesso, contenção, condução e modelos personalizados. Aplicações já integram preço dos modelos comuns de §8.4. PENPOT-072/073/089/109 delimitam registro/seleção, sem uso/equipamento automático; PENPOT-017/165/166 especificam contexto de Bloqueio/RD/resistência sem motor de combate.
- Ambiguidades: Estados de item carregado/guardado versus empunhado/preparado/em uso não estão definidos no fluxo de produto (DECISION-053); comentários específicos de propriedade não verificados diretamente no MCP.
- Status: REVIEWED — §8.7, pp. 141–144, mapeada textualmente e conferida visualmente; sem catálogo de produção ou regra executável aprovada.

## BOOK-049 — Popularidade

- Capítulo / Categoria: 9 / campanha.
- Definição: Aprovação pública contextual avaliada pelo Mestre.
- Seção / Página PDF: 9.1–9.3 / 145.
- Tipo: estado/regra.
- Persistência provável: Saldo manual (não decisão de schema).
- Classificação candidata: GM_DECISION.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Público e ação.
- Observações: §§9.1–9.3 em [POPULARITY](POPULARITY.md), p. 145: significado/sinais do saldo; avaliação pelo Mestre quando pelo menos dez pessoas presenciarem/souberem da ação; referência `1d4 × Carisma`, modificadores, reações por público; apoio pode facilitar contatos/cooperação/informação/recursos e rejeição pode gerar desconfiança/oposição, com consequência definida pelo Mestre. PENPOT-075: saldo manual.
- Ambiguidades: consolidação de reações diferentes e agrupamento de públicos para limiar de dez pessoas (DECISION-054 se virar operação do produto). Consequências seguem contextuais; não há efeito quantitativo fixo.
- Status: REVIEWED — §§9.1–9.3, p. 145, mapeadas textualmente e conferidas visualmente; avaliação e consequências permanecem manuais/contextuais; nenhuma regra executável autorizada.

## BOOK-050 — Pontos de Sucesso

- Capítulo / Categoria: 9 / campanha.
- Definição: Recurso concedido pelo Mestre; expira ao fim da sessão.
- Seção / Página PDF: 9.4 / 146.
- Tipo: estado/regra.
- Persistência provável: Saldo manual (não decisão de schema).
- Classificação candidata: SESSION_STATE.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Sessão/concessão.
- Observações: §9.4 em [SUCCESS-POINTS](SUCCESS-POINTS.md), p. 146: concessão pelo Mestre por interpretação coerente/interação marcante; gastar 1 permite passar automaticamente em teste; saldo não gasto expira ao fim da sessão. PENPOT-076: saldo manual, concessões/gastos conforme regra; não confundir com XP/PT/PE/PI.
- Ambiguidades: Momento relativo à rolagem e escopo de testes elegíveis para sucesso automático (DECISION-055); expiração no livro é fim da sessão, sem fluxo de sessão digital definido.
- Status: REVIEWED — §9.4, p. 146, mapeada textualmente e conferida visualmente; regra de concessão e expiração não automatizada.

## BOOK-051 — Morte de aliado e temporários

- Capítulo / Categoria: 9 / campanha.
- Definição: Três benefícios a cada personagem que presencia a morte de um aliado: PV temporários, +2 nos ataques e recuperação de PE, com duração/acúmulo próprios.
- Seção / Página PDF: 9.5 / 146.
- Tipo: regra/estado.
- Persistência provável: Efeitos temporários separados por duração/origem; não é decisão de schema.
- Classificação candidata: SESSION_STATE.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Personagem testemunha, Cena, PV temporários, ataques e Estamina/PE.
- Observações: §9.5 em [ALLY-DEATH](ALLY-DEATH.md), p. 146: PV temporários 1d10 absorvem dano antes dos PV normais e terminam no fim da Cena, conservando apenas o maior total entre fontes; +2 em ataques até o fim da Cena, sem acumular consigo; recuperação de 1d8 PE limitada à Estamina máxima, persistente até gasto. PENPOT-028 indica saldo manual de PV temporários, separado de PV atuais/máximos.
- Ambiguidades: Renovação de duração do bônus de ataque e concessões repetidas dos efeitos (DECISION-056); não extrapolar regra de maior total para PE/ataques.
- Status: REVIEWED — §9.5, p. 146, mapeada textualmente e conferida visualmente; sem automação aprovada.

## BOOK-052 — Condição e instância ativa

- Capítulo / Categoria: 10 / condições.
- Definição: Catálogo de condições e instâncias ativas, com aplicação, tipo/severidade, resistência, duração, efeito, agravamento e encerramento conforme a condição.
- Seção / Página PDF: 10.1 / 147–152.
- Tipo: catálogo/entidade/estado.
- Persistência provável: Definição e registros independentes (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Técnica/origem/duração.
- Observações: [CONDITIONS](CONDITIONS.md) mapeia textualmente §10.1, pp. 147–152 e identifica 37 condições, incluindo Sangrando, Sonolento, Surdo, Terreno Difícil e Vulnerável na p. 152. PENPOT-019/020/176–178 documentam instâncias ativas repetíveis e operações por registro; texto do livro não é motor universal.
- Ambiguidades: Aplicação contextual e detalhes estruturados devem ser validados no escopo de cada RQ; não inferir automação nem generalizar acúmulo/agravamento entre condições.
- Status: REVIEWED — §10.1, pp. 147–152 extraídas, mapeadas e conferidas visualmente; nenhum efeito executável aprovado.

## BOOK-067 — Início do combate, rodada e surpresa

- Capítulo / Categoria: 7 / combate.
- Definição: Iniciativa organiza turnos; rodada agrupa os participantes; surpresa depende de detecção, não cria turno extra.
- Seção / Página PDF: 7.1 / 98–99.
- Tipo: regra/estado de sessão.
- Persistência provável: Participantes, ordem e estado de rodada (não decisão de schema).
- Classificação candidata: SESSION_STATE; fórmula de Iniciativa apenas referência até indicação de automação.
- Automação indicada?: Não encontrada no Penpot para rolagem/ordenação/controle de combate.
- Dependências: Iniciativa/Velocidade/Proficiência, Percepção, Furtividade, §§4.2, 7.3 e 7.18.
- Observações: [COMBAT-OPENING](COMBAT-OPENING.md); PENPOT-011 somente identifica Iniciativa como perícia.
- Ambiguidades: Interface e escopo de estado de combate não especificados; regras referidas ficam em seus próprios lotes.
- Status: REVISED por leitura textual e conferência visual de pp. 98–99; não autoriza motor de combate.
