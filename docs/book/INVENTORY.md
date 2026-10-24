# Inventário inicial por capítulo

Fonte: PDF/hash em [SOURCES](../SOURCES.md), páginas físicas 1-based. **Mapeamento inicial, não catálogo completo.** Definições resumem conceitos; intervalos podem abranger seção ainda não lida integralmente. Cobertura por capítulo em README. Persistência é hipótese de modelagem, não schema aprovado.

Classificações são candidatas. AUTOMATIC_CALCULATION só aparece quando comentário formal indica automação; mesmo assim mecânica/inputs/exceções exigem CALC validado antes de código. Fórmulas não indicadas ficam descritivas. Cada registro abaixo preserva todos os campos pedidos para continuação.

## BOOK-001 — Dados e notação

- Capítulo / Categoria: 1 / resolução.
- Definição: Quantidade/faces e bônus externos de dados.
- Seção / Página PDF: 1.1 / 4.
- Tipo: valor/regra.
- Persistência provável: Expressão descritiva (não decisão de schema).
- Classificação candidata: DISPLAY_ONLY.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Ataques/Técnicas.
- Observações: Não rolar automaticamente.
- Ambiguidades: Nenhuma decisão de automação de rolagem.
- Status: INITIAL; não autoriza regra executável.

## BOOK-002 — Teste e CD

- Capítulo / Categoria: 1 / resolução.
- Definição: 1d20, bônus aplicáveis e comparação com CD.
- Seção / Página PDF: 1.2 / 4–5.
- Tipo: regra/cálculo.
- Persistência provável: Parâmetros quando pertinentes (não decisão de schema).
- Classificação candidata: DISPLAY_ONLY.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Atributo, perícia, proficiência.
- Observações: Teste não é só modificador.
- Ambiguidades: Automação de rolagem não indicada.
- Status: INITIAL; não autoriza regra executável.

## BOOK-003 — Vantagem e desvantagem

- Capítulo / Categoria: 1 / resolução.
- Definição: Fontes se cancelam; fontes adicionais ajustam teste.
- Seção / Página PDF: 1.3 / 5.
- Tipo: regra/estado.
- Persistência provável: Contextual se necessário (não decisão de schema).
- Classificação candidata: SESSION_STATE.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Fonte/rolagem.
- Observações: Não assumir regra de outro RPG.
- Ambiguidades: Aplicação automática não autorizada.
- Status: INITIAL; não autoriza regra executável.

## BOOK-004 — Arredondamento

- Capítulo / Categoria: 1 / matemática.
- Definição: Resultados para baixo salvo exceções; distâncias preservam frações.
- Seção / Página PDF: 1.4 / 6.
- Tipo: regra.
- Persistência provável: Metadado de cálculo (não decisão de schema).
- Classificação candidata: VALIDATION.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Cada CALC.
- Observações: Não truncar distâncias por regra geral.
- Ambiguidades: DECISION-028: etapa da divisão.
- Status: INITIAL; não autoriza regra executável.

## BOOK-005 — Morte e estabilização

- Capítulo / Categoria: 1 / combate.
- Definição: Estado morrendo com sucessos/falhas e Fortitude.
- Seção / Página PDF: 1.6 / 6.
- Tipo: estado/regra.
- Persistência provável: Estado se escopo exigir (não decisão de schema).
- Classificação candidata: SESSION_STATE.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: PV, Fortitude.
- Observações: Não implementado.
- Ambiguidades: UX de acompanhamento pendente.
- Status: INITIAL; não autoriza regra executável.

## BOOK-006 — Resistência e queda

- Capítulo / Categoria: 1 / dano.
- Definição: Redução por tipo e referência de dano de queda.
- Seção / Página PDF: 1.7–1.8 / 6–7.
- Tipo: regra.
- Persistência provável: Descrição/defesa contextual (não decisão de schema).
- Classificação candidata: DISPLAY_ONLY.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Tipos de dano.
- Observações: Queda somente indexada.
- Ambiguidades: Não automatizar combate completo.
- Status: INITIAL; não autoriza regra executável.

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
- Definição: Emissora, Transformação e Mutante e suas habilidades.
- Seção / Página PDF: 4.1–4.2 / 30–52.
- Tipo: enum/catálogo/relação.
- Persistência provável: Escolha compartilhada (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Base e nível.
- Observações: Básicas/escolhíveis dos três tipos precisam leitura integral.
- Ambiguidades: Troca incompatível DECISION-029.
- Status: INITIAL; não autoriza regra executável.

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
- Definição: Conceito e Limites Fundamentais com Qualidades/Defeitos.
- Seção / Página PDF: 4.4 / 56–59.
- Tipo: entidade/composto.
- Persistência provável: Texto e módulos (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Individualidade.
- Observações: Distinta da Técnica.
- Ambiguidades: Sem transformar texto em bônus.
- Status: INITIAL; não autoriza regra executável.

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
- Observações: Fórmula existe, mas PI bruto é manual no design.
- Ambiguidades: Automação não indicada para esse orçamento.
- Status: INITIAL; não autoriza regra executável.

## BOOK-024 — Fonte e Recuperação

- Capítulo / Categoria: 4 / energia.
- Definição: Condição/recurso e ritmo de reabastecimento PI.
- Seção / Página PDF: 4.5 / 60–61.
- Tipo: valor/regra.
- Persistência provável: Descrição e taxa quando aplicável (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Fonte disponível e capacidade.
- Observações: Design registra sem executar recuperação.
- Ambiguidades: Não assumir descanso restaura tudo.
- Status: INITIAL; não autoriza regra executável.

## BOOK-025 — Reserva e PI

- Capítulo / Categoria: 4 / energia.
- Definição: Capacidade Base e PI máximo; disponível desconta comprometido.
- Seção / Página PDF: 4.5 / 61–62.
- Tipo: valor/cálculo/estado.
- Persistência provável: PI bruto/atual/reservado (não decisão de schema).
- Classificação candidata: AUTOMATIC_CALCULATION.
- Automação indicada?: Sim, somente a parte explicitada na observação; restante não confirmado.
- Dependências: PI bruto manual e reservado.
- Observações: Só disponível calculado indicado PENPOT-007/079.
- Ambiguidades: Não confundir Reserva de criação com PI reservado.
- Status: INITIAL; não autoriza regra executável.

## BOOK-026 — Conversão Corporal

- Capítulo / Categoria: 4 / energia.
- Definição: Taxa de PE pagos para PI, respeitando capacidade livre.
- Seção / Página PDF: 4.5 / 62.
- Tipo: regra/relação.
- Persistência provável: Taxa/registro (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: PE disponível, PI reservado.
- Observações: Sem conversão universal inversa.
- Ambiguidades: Fluxo executável de converter não aprovado.
- Status: INITIAL; não autoriza regra executável.

## BOOK-027 — Instintiva e Trivial

- Capítulo / Categoria: 4 / manifestação.
- Definição: Instintiva G0 e Trivial sem efeito mecânico relevante são dimensões distintas.
- Seção / Página PDF: 4.6 / 63.
- Tipo: regra/estado.
- Persistência provável: Registro se necessário (não decisão de schema).
- Classificação candidata: DISPLAY_ONLY.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Base/Arquétipo.
- Observações: G0 não usa orçamento de G1–G5.
- Ambiguidades: Não oferecer Técnica gratuita inferida.
- Status: INITIAL; não autoriza regra executável.

## BOOK-028 — Técnica e Grau

- Capítulo / Categoria: 4 / construção.
- Definição: Aplicação aprendida; Grau define desenvolvimento/PT e Espaços-base.
- Seção / Página PDF: 4.7 / 63–64.
- Tipo: entidade/enum/relação.
- Persistência provável: Registro composto (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Base, treinamento e requisitos.
- Observações: Grau selecionável manualmente; não deriva do nível.
- Ambiguidades: Aprovação do Mestre usa livro externo ausente.
- Status: INITIAL; não autoriza regra executável.

## BOOK-029 — Ficha da Técnica

- Capítulo / Categoria: 4 / estrutura.
- Definição: Campos de identidade, aplicação, parâmetros, efeito e construção.
- Seção / Página PDF: 4.7 / 64.
- Tipo: entidade/composto.
- Persistência provável: Composto; não tabela única (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Arquétipo, Modificações, Limitações.
- Observações: Reativas incluem gatilho/momento/frequência.
- Ambiguidades: DECISION-027 Ataque/CD.
- Status: INITIAL; não autoriza regra executável.

## BOOK-030 — Arquétipos e DP/Maestria

- Capítulo / Categoria: 4 / resolução.
- Definição: Modelos de efeito e referência por atributo.
- Seção / Página PDF: 4.8 / 64–68.
- Tipo: catálogo/cálculo.
- Persistência provável: Definição e seleção (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Atributo/efeito/Intensidade.
- Observações: Tabelas não integralmente validadas.
- Ambiguidades: Não automatizar dano por existir fórmula.
- Status: INITIAL; não autoriza regra executável.

## BOOK-031 — Modificações e Espaços

- Capítulo / Categoria: 4 / construção.
- Definição: Menor/Maior/Excepcional custam 1/2/3; finais compõem ocupados.
- Seção / Página PDF: 4.9 / 68–71.
- Tipo: catálogo/cálculo.
- Persistência provável: Registros de construção (não decisão de schema).
- Classificação candidata: AUTOMATIC_CALCULATION.
- Automação indicada?: Sim, somente a parte explicitada na observação; restante não confirmado.
- Dependências: Grau/Qualidade/desconto aprovado.
- Observações: PENPOT-141–154; catálogo 24 citado, sem importação.
- Ambiguidades: JSON externo localizado no diretório pai e snapshot preservado; validação por edição ainda pendente, DECISION-025.
- Status: INITIAL; não autoriza regra executável.

## BOOK-032 — Limitações

- Capítulo / Categoria: 4 / construção.
- Definição: Prejuízo real adicional pode conceder capacidade.
- Seção / Página PDF: 4.10 / 72–73.
- Tipo: regra/enum.
- Persistência provável: Descrição/fonte/extras informados (não decisão de schema).
- Classificação candidata: GM_DECISION.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Mestre/impacto real.
- Observações: Leve/Relevante/Severa não concedidos só por nome.
- Ambiguidades: Avaliação humana; capacidade só soma extras aprovados.
- Status: INITIAL; não autoriza regra executável.

## BOOK-033 — Intensidade

- Capítulo / Categoria: 4 / uso.
- Definição: Básica/Potencializada/Extrema ajustam efeito conforme regra.
- Seção / Página PDF: 4.11 / 73–74.
- Tipo: enum/regra/cálculo.
- Persistência provável: Parâmetros/descrição (não decisão de schema).
- Classificação candidata: DISPLAY_ONLY.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Efeito e consequência Extrema.
- Observações: Não aumenta todo campo automaticamente.
- Ambiguidades: Automação de execução não indicada.
- Status: INITIAL; não autoriza regra executável.

## BOOK-034 — Reações, duração e pagamento

- Capítulo / Categoria: 4 / uso.
- Definição: Gatilho/momento/frequência e custo não são a mesma dimensão.
- Seção / Página PDF: 4.12 / 74–76.
- Tipo: regra/estado/valor.
- Persistência provável: Campos de Técnica (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Ação, recurso e evento.
- Observações: Consulta/cadastro não paga PI.
- Ambiguidades: Escopo de sessão a especificar.
- Status: INITIAL; não autoriza regra executável.

## BOOK-035 — Passivas, criações e invocações

- Capítulo / Categoria: 4 / uso.
- Definição: Efeitos persistentes/ajudantes têm limites próprios.
- Seção / Página PDF: 4.13 / 76–77.
- Tipo: regra/relação.
- Persistência provável: Prováveis registros específicos (não decisão de schema).
- Classificação candidata: SESSION_STATE.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Reserva, ações e potência.
- Observações: Seção indexada; leitura integral pendente.
- Ambiguidades: Não copiar ficha/reservas integrais.
- Status: INITIAL; não autoriza regra executável.

## BOOK-036 — Aprimoramentos

- Capítulo / Categoria: 4 / progressão.
- Definição: Desenvolvimento específico distinto de comprar outra Técnica.
- Seção / Página PDF: 4.14; 5.4 / 77–78; 90–92.
- Tipo: relação/regra.
- Persistência provável: Registro de melhoria (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Técnica e PT.
- Observações: Capacidade adicional explicitada no Penpot.
- Ambiguidades: Catálogo e compra pendentes.
- Status: INITIAL; não autoriza regra executável.

## BOOK-037 — Exemplos de criação

- Capítulo / Categoria: 4 / exemplos.
- Definição: Casos demonstrativos de construção.
- Seção / Página PDF: 4.15 / 78–88.
- Tipo: texto narrativo.
- Persistência provável: Referência, não catálogo (não decisão de schema).
- Classificação candidata: NOT_RELEVANT_TO_SHEET.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Regras precedentes.
- Observações: Não usar como norma ou seed integral.
- Ambiguidades: Leitura integral não realizada.
- Status: INITIAL; não autoriza regra executável.

## BOOK-038 — Treinamento e PT

- Capítulo / Categoria: 5 / evolução.
- Definição: Compra confirmada e custo em PT separados de catálogo.
- Seção / Página PDF: 5.1–5.6 / 89–95.
- Tipo: entidade/regra/catálogo.
- Persistência provável: Histórico e saldo recebido (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Pré-requisitos/Técnica/atributo.
- Observações: PENPOT-066 explicita saldo calculado; CALC-112.
- Ambiguidades: Histórico exemplo não é custo real.
- Status: INITIAL; não autoriza regra executável.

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
- Ambiguidades: Não criar 24ª linha pelo cabeçalho repetido.
- Status: INITIAL; não autoriza regra executável.

## BOOK-040 — Defesa passiva/Esquiva/Bloqueio

- Capítulo / Categoria: 7 / defesas.
- Definição: Defesa contextual e reação, passiva sem reação.
- Seção / Página PDF: 7.2 / 99–101.
- Tipo: regra/cálculo.
- Persistência provável: Entradas e resultados indicados (não decisão de schema).
- Classificação candidata: AUTOMATIC_CALCULATION.
- Automação indicada?: Sim, somente a parte explicitada na observação; restante não confirmado.
- Dependências: VEL/TEC/treino/ajustes.
- Observações: PENPOT-014/016/017 explicita modificadores.
- Ambiguidades: Sem automatizar gasto de reação ou RD condicional.
- Status: INITIAL; não autoriza regra executável.

## BOOK-041 — Ações e manobras

- Capítulo / Categoria: 7 / combate.
- Definição: Opções e custos da sessão.
- Seção / Página PDF: 7.3–7.4 / 101–117.
- Tipo: catálogo/regra.
- Persistência provável: Texto consultável se escopo exigir (não decisão de schema).
- Classificação candidata: SESSION_STATE.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Turno/reação/movimento.
- Observações: Inventário estrutural por sumário.
- Ambiguidades: Leitura integral pendente.
- Status: INITIAL; não autoriza regra executável.

## BOOK-042 — Críticos e estados de combate

- Capítulo / Categoria: 7 / combate.
- Definição: Tamanho, críticos, falhas, ferimentos e flanqueamento.
- Seção / Página PDF: 7.5–7.9 / 117–122.
- Tipo: regra/estado.
- Persistência provável: Provável contexto da sessão (não decisão de schema).
- Classificação candidata: SESSION_STATE.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Ataque e defesas.
- Observações: Inventário estrutural.
- Ambiguidades: Sem automatizar o combate completo.
- Status: INITIAL; não autoriza regra executável.

## BOOK-043 — Estamina/PI/exaustão

- Capítulo / Categoria: 7 / recursos.
- Definição: Uso e esforço têm regras específicas.
- Seção / Página PDF: 7.10 / 122–124.
- Tipo: regra/estado.
- Persistência provável: Saldo e efeitos contextuais (não decisão de schema).
- Classificação candidata: SESSION_STATE.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: PE/PI/fontes.
- Observações: Seção indexada; leitura integral pendente.
- Ambiguidades: Não assumir recuperação/consumo universal.
- Status: INITIAL; não autoriza regra executável.

## BOOK-044 — Dano, resistência, RD e barreira

- Capítulo / Categoria: 7 / dano.
- Definição: Resistência antes de RD; proteção não acumula sem regra.
- Seção / Página PDF: 7.12 / 125–126.
- Tipo: regra/enum.
- Persistência provável: Linhas por tipo/contexto (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Origem e condição.
- Observações: PENPOT-164–169 indica registro manual, não resolvedor de dano.
- Ambiguidades: Toggle não concede imunidade universal.
- Status: INITIAL; não autoriza regra executável.

## BOOK-045 — Terreno e visibilidade

- Capítulo / Categoria: 7 / ambiente.
- Definição: Queda/dor/disparos/cobertura/ocultação interferem em testes e uso.
- Seção / Página PDF: 7.13–7.18 / 126–129.
- Tipo: regra/estado.
- Persistência provável: Descrição contextual (não decisão de schema).
- Classificação candidata: GM_DECISION.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Ambiente/alvo.
- Observações: Inventário estrutural.
- Ambiguidades: Relevância na ficha a confirmar.
- Status: INITIAL; não autoriza regra executável.

## BOOK-046 — Equipamento e conservação

- Capítulo / Categoria: 8 / inventário.
- Definição: Traje, suporte, armas e estado próprio do item.
- Seção / Página PDF: 8.1–8.4 / 130–135.
- Tipo: entidade/catálogo.
- Persistência provável: Inventário quantidade/peso/estado (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Catálogo/snapshot.
- Observações: Origem indexada; campos Penpot não validam catálogo inteiro.
- Ambiguidades: Peso desconhecido não é zero.
- Status: INITIAL; não autoriza regra executável.

## BOOK-047 — Dinheiro, preços e reparo

- Capítulo / Categoria: 8 / economia.
- Definição: Compra/venda, munição, melhorias e reparos.
- Seção / Página PDF: 8.5–8.6 / 136–140.
- Tipo: regra/catálogo.
- Persistência provável: Saldo e itens separados (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Item/campanha.
- Observações: Sem débito automático por consulta/seleção.
- Ambiguidades: Fluxo financeiro não fechado.
- Status: INITIAL; não autoriza regra executável.

## BOOK-048 — Propriedades especiais

- Capítulo / Categoria: 8 / equipamento.
- Definição: Funções especiais de armas/munições/suporte e modelos.
- Seção / Página PDF: 8.7 / 141–144.
- Tipo: catálogo/regra.
- Persistência provável: Propriedades do item (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Item/requisitos.
- Observações: Somente indexação inicial.
- Ambiguidades: Sem aplicar texto como efeito universal.
- Status: INITIAL; não autoriza regra executável.

## BOOK-049 — Popularidade

- Capítulo / Categoria: 9 / campanha.
- Definição: Aprovação pública contextual avaliada pelo Mestre.
- Seção / Página PDF: 9.1–9.3 / 145.
- Tipo: estado/regra.
- Persistência provável: Saldo manual (não decisão de schema).
- Classificação candidata: GM_DECISION.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Público e ação.
- Observações: PENPOT-075: manual.
- Ambiguidades: Não derivar automaticamente de CAR.
- Status: INITIAL; não autoriza regra executável.

## BOOK-050 — Pontos de Sucesso

- Capítulo / Categoria: 9 / campanha.
- Definição: Recurso concedido pelo Mestre; expira ao fim da sessão.
- Seção / Página PDF: 9.4 / 146.
- Tipo: estado/regra.
- Persistência provável: Saldo manual (não decisão de schema).
- Classificação candidata: SESSION_STATE.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Sessão/concessão.
- Observações: PENPOT-076: manual.
- Ambiguidades: Fluxo de expirar sessão não definido.
- Status: INITIAL; não autoriza regra executável.

## BOOK-051 — Morte de aliado e temporários

- Capítulo / Categoria: 9 / campanha.
- Definição: Benefícios específicos com duração/acúmulo próprios.
- Seção / Página PDF: 9.5 / 146.
- Tipo: regra/estado.
- Persistência provável: Temporários separados (não decisão de schema).
- Classificação candidata: SESSION_STATE.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Origem/duração.
- Observações: PV temporários dessa fonte não se somam indiscriminadamente.
- Ambiguidades: Não generalizar ordem de consumo para PE/PI temporários.
- Status: INITIAL; não autoriza regra executável.

## BOOK-052 — Condição e instância ativa

- Capítulo / Categoria: 10 / condições.
- Definição: Definição, aplicação, resistência, duração e encerramento.
- Seção / Página PDF: 10.1 / 147–152.
- Tipo: catálogo/entidade/estado.
- Persistência provável: Definição e registros independentes (não decisão de schema).
- Classificação candidata: STRUCTURED_DATA.
- Automação indicada?: Não confirmada para automação; manter classificação candidata.
- Dependências: Técnica/origem/duração.
- Observações: PENPOT-019/176–178; texto não é motor universal.
- Ambiguidades: Catálogo completo/agravamentos pendentes.
- Status: INITIAL; não autoriza regra executável.
