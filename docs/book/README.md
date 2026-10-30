# Mapeamento do livro

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Escopo: SYSTEM/INDIVIDUALIDADES. Individualidades.pdf governa somente as mecânicas do módulo Individualidades; não é fonte do Core Platform. Caminhos históricos são mantidos para preservar referências e hashes.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), **152 páginas físicas**, hash em [SOURCES](../SOURCES.md). [Sumário completo](TOC.md), [inventário inicial](INVENTORY.md), [criação/progressão](CHARACTER-PROGRESSION.md), [especializações e Estilos](SPECIALIZATIONS.md), [Base](BASE.md), [Fonte, Reserva e PI](ENERGY.md), [Manifestações](MANIFESTATIONS.md), [Técnicas](TECHNIQUES.md), [Arquétipos](ARCHETYPES.md), [Modificações](MODIFICATIONS.md), [Limitações](LIMITATIONS.md), [Intensidade](INTENSITY.md), [Reações, duração e pagamento](REACTIONS-DURATION.md), [Passivas, criações e invocações](PASSIVES-CREATIONS-SUMMONS.md), [Aprimoramentos e desenvolvimento](UPGRADES-DEVELOPMENT.md), [Criação e exemplos](CREATION-EXAMPLES.md), [treinamentos e PT](TRAINING.md), [perícias](SKILLS.md), [abertura do combate](COMBAT-OPENING.md), [defesas](DEFENSES.md), [tipos de ações](ACTION-TYPES.md), [manobras](MANEUVERS.md), [tamanho de criaturas](CREATURE-SIZES.md), [acertos críticos](CRITICAL-HITS.md), [falhas críticas](CRITICAL-FAILURES.md), [ferimentos brutais](BRUTAL-INJURIES.md), [flanqueamento](FLANKING.md), [Estamina, PI e Exaustão](STAMINA-PI-EXHAUSTION.md), [Ataque em Conjunto](COMBINED-ATTACK.md), [Tipos de Dano](DAMAGE-TYPES.md), [Sufocamento](SUFFOCATION.md), [Terrenos](TERRAIN.md), [Dor](PAIN.md), [Disparos e Escudos](SHOTS-AND-SHIELDS.md), [Cobertura](COVERAGE.md), [Ocultação e Alvos Não Vistos](CONCEALMENT.md), [Equipe de suporte e equipamentos](SUPPORT-EQUIPMENT.md), [propriedades de armas e equipamentos](EQUIPMENT-PROPERTIES.md), [Popularidade](POPULARITY.md) e [glossário](../GLOSSARY.md).

## Metodologia

1. Confirmar hash/edição e contar páginas; guardar a referência física 1-based e seção. Não confundir número de página com índice 0-based.
2. Extrair texto por página e outline para tmp; conferir visualmente sumário e páginas com tabelas/fórmulas antes de promover regras. Texto extraído sozinho pode misturar colunas.
3. Trabalhar por capítulo/lote; registrar nome, categoria, definição curta, seção/página, tipo, persistência provável, indicação de automação, dependências, observações e ambiguidades com BOOK-ID estável.
4. Classificar DISPLAY_ONLY, STRUCTURED_DATA, VALIDATION, AUTOMATIC_CALCULATION, SESSION_STATE, GM_DECISION ou NOT_RELEVANT_TO_SHEET. Automático só confirmado com design/especificação explícitos; validar mecânica e casos-limite separadamente.
5. Ligar BOOK → BR ou CALC → comentário/node pertinente → SPEC → RQ → função/contrato/teste. Campo sem indicação automática permanece manual/descritivo.
6. Registrar DECISION-REQUIRED com fonte exata; não corrigir livro por inferência de protótipo. Catálogos têm item/requisito/exceção/fonte por entrada, não transcrição indiscriminada.
7. Concluir lote com revisão de tabelas/exemplos, atualização da cobertura abaixo e decisão de pronto para o RQ específico. Não marcar todo capítulo lido por ter extraído suas páginas.

## Cobertura e continuação

| Capítulo | Página PDF | Seções | Trabalho realizado | Próximo lote |
| --- | --- | --- | --- | --- |
| 1 — Regras gerais | 4–7 | 1.1–1.8 | Revisão textual e visual completa nesta passagem: dados/dado adicional, teste/CD, vantagem/desvantagem/acúmulo, arredondamento, teste oposto, morte, resistência e queda; BOOK-001–006 revisados | Validar somente exceções ligadas ao RQ; sem automação geral ou motor de combate |
| 2 — Criação de personagem | 8–17 | 2.1–2.5 | Texto extraído, mapeado e visualmente conferido pp. 8–17; seis variantes e 17 personalidades identificadas | Detalhar catálogo só antes do RQ correspondente; resolver Objetivo |
| 3 — Evolução | 18–29 | 3.1–3.4 | Tabela de XP/nível/proficiência e progressão pp. 18–19 mapeadas e visualmente conferidas; varredura estrutural pp. 20–29 confirma 75 Talentos e subseção de 18 opções, sem catalogação individual | Mapear somente Talentos exigidos por RQ futuro, sem automatizar efeitos manuais |
| 4 — Individualidades | 30–88 | 4.1–4.15 | Lotes textuais/visuais pp. 30–88 mapeiam tipos, progressão, especializações, Base, energia, manifestações, Técnicas, Arquétipos, Modificações, Limitações, Intensidade, Reações, duração, pagamento, passivas, ajudantes, estruturas, desenvolvimento e exemplos nos documentos ligados acima | Capítulo 4 mapeado; não catalogar individualmente todas as adaptações como dados de produção. Prosseguir somente para capítulo/seção exigido por SPEC/RQ |
| 5 — Treinamentos | 89–95 | 5.1–5.6 | Leitura textual e visual; custos/regras das seções 5.1–5.5 mapeados e 14 entradas da 5.6 identificadas em [TRAINING](TRAINING.md) | Revisar requisitos cruzados com criação/Técnicas e fechar compra/histórico somente no RQ correspondente |
| 6 — Perícias | 96–97 | 6.1 | Leitura textual e visual em [SKILLS](SKILLS.md): 23 nomes distintos, atributos/definições e regras gerais cruzados com PENPOT-010–013; Acrobacia no topo de p. 97 é continuação | Conferir exceções de treinamento no escopo do RQ; CALC-105 segue não pronto |
| 7 — Combate | 98–129 | 7.1–7.18 | §§7.1–7.18, pp. 98–129, mapeadas textualmente e conferidas visualmente em [COMBAT-OPENING](COMBAT-OPENING.md), [DEFENSES](DEFENSES.md), [ACTION-TYPES](ACTION-TYPES.md), [MANEUVERS](MANEUVERS.md), [CREATURE-SIZES](CREATURE-SIZES.md), [CRITICAL-HITS](CRITICAL-HITS.md), [CRITICAL-FAILURES](CRITICAL-FAILURES.md), [BRUTAL-INJURIES](BRUTAL-INJURIES.md), [FLANKING](FLANKING.md), [STAMINA-PI-EXHAUSTION](STAMINA-PI-EXHAUSTION.md), [COMBINED-ATTACK](COMBINED-ATTACK.md), [DAMAGE-TYPES](DAMAGE-TYPES.md), [SUFFOCATION](SUFFOCATION.md), [TERRAIN](TERRAIN.md), [PAIN](PAIN.md), [SHOTS-AND-SHIELDS](SHOTS-AND-SHIELDS.md), [COVERAGE](COVERAGE.md) e [CONCEALMENT](CONCEALMENT.md) | Capítulo mapeado; DECISION-043 sobre porte continua aberta; consultar exceções específicas conforme SPEC/RQ |
| 8 — Trajes e itens de suporte | 130–144 | 8.1–8.7 | §§8.1–8.7, pp. 130–144, mapeadas textualmente e conferidas visualmente em [SUPPORT-EQUIPMENT](SUPPORT-EQUIPMENT.md) e [EQUIPMENT-PROPERTIES](EQUIPMENT-PROPERTIES.md), incluindo catálogo, preços, melhorias e propriedades | Capítulo mapeado; validar itens somente no escopo de SPEC/RQ |
| 9 — Interpretação | 145–146 | 9.1–9.5 | §§9.1–9.5 mapeadas textualmente e conferidas visualmente em [POPULARITY](POPULARITY.md), [SUCCESS-POINTS](SUCCESS-POINTS.md) e [ALLY-DEATH](ALLY-DEATH.md) | Capítulo mapeado; validar exceções no escopo de SPEC/RQ |
| 10 — Condições | 147–152 | 10.1 | §10.1, pp. 147–152, mapeada textualmente e conferida visualmente em [CONDITIONS](CONDITIONS.md); regras gerais e 37 condições identificadas | Capítulo mapeado; validar contexto de uso conforme SPEC/RQ antes de aprovar qualquer regra executável |

Sumário visível PDF 2–3 e outline foram extraídos; páginas 2 e 3 conferidas visualmente. Extração técnica alcançou 152 páginas, o que **não significa leitura semântica integral**. O inventário registra 54 conceitos em 10 capítulos e permanece aberto para validação contextual e detalhamento exigido por SPEC/RQ.

## Rastreabilidade e ferramentas

scripts/extract-book.py é ferramenta read-only de extração, não pipeline de conteúdo oficial. Requer Python com PyMuPDF; escreve texto/outline e PNGs de 1–4 em tmp/book, ignorado no Git. Capturas visuais focadas adicionais de pp. 5–7 e 89–95 foram geradas em `tmp/book/review-pages/` com runtime uv/PyMuPDF e são temporárias. Não impor Python como dependência da SPA ou do check documental.
Evidência estruturada datada em docs/sources/book-outline.json e book-inventory.json; atualizações exigem revisão dos documentos derivados, sem reescrever o PDF. As pp. 147–152 foram renderizadas com PyMuPDF via `uv` e confrontadas com a extração; imagens locais de revisão ficam em `tmp/book/review-pages/` e não são versionadas.

## Ambiguidades iniciais

DECISION-026: Objetivo; DECISION-027: Ataque/CD por Técnica; DECISION-028: etapa de arredondamento; DECISION-029: efeitos automáticos e escolhas internas.
Livro do Mestre é citado em PDF 9 (criação de NPC) e64 (classificação de Grau/requisitos); esse arquivo não está no workspace. Regras dependentes não podem ser inventadas.
