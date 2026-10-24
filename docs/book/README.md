# Mapeamento do livro

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), **152 páginas físicas**, hash em [SOURCES](../SOURCES.md). [Sumário completo](TOC.md), [inventário inicial](INVENTORY.md), [mapeamento focado de criação/progressão](CHARACTER-PROGRESSION.md) e [glossário](../GLOSSARY.md).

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
| 1 — Regras gerais | 4–7 | 1.1–1.8 | Leitura inicial de 4–6; sumário para 7 | Revisar queda e cada exemplo; validar arredondamento por fórmula |
| 2 — Criação de personagem | 8–17 | 2.1–2.5 | Texto extraído, mapeado e visualmente conferido pp. 8–17; seis variantes e 17 personalidades identificadas | Detalhar catálogo só antes do RQ correspondente; resolver Objetivo |
| 3 — Evolução | 18–29 | 3.1–3.4 | Tabela de XP/nível/proficiência e progressão pp. 18–19 mapeadas e visualmente conferidas; varredura estrutural pp. 20–29 confirma 75 Talentos e subseção de 18 opções, sem catalogação individual | Mapear somente Talentos exigidos por RQ futuro, sem automatizar efeitos manuais |
| 4 — Individualidades | 30–88 | 4.1–4.15 | Leitura selecionada: 31,56,59–64,68–69,71–74; demais indexadas | Ler especializações/Estilos e tabelas completas; separar fórmulas de intenção automática |
| 5 — Treinamentos | 89–95 | 5.1–5.6 | Sumário/estrutura; sem extração integral | Mapear aquisição, custos e aprimoramentos; validar PT e pré-requisitos |
| 6 — Perícias | 96–97 | 6.1 | Texto lido em ambas as páginas | Revisão visual da tabela; mapear 23 nomes/atributos sem duplicar Acrobacia |
| 7 — Combate | 98–129 | 7.1–7.18 | Leitura selecionada 99 e125; demais indexadas | Mapear apenas persistência/consulta necessária, sem motor de combate inferido |
| 8 — Trajes e itens de suporte | 130–144 | 8.1–8.7 | Sumário/estrutura; sem extração integral | Mapear categorias/propriedades e unidades; não inferir compra automática |
| 9 — Interpretação | 145–146 | 9.1–9.5 | Texto lido em ambas as páginas | Revisar visualmente tabelas se houver; separar manual/GM/estado de sessão |
| 10 — Condições | 147–152 | 10.1 | Leitura selecionada 147 e152; catálogo restante pendente | Extrair definição/aplicação/agravamento/encerramento com fontes individuais |

Sumário visível PDF 2–3 e outline foram extraídos; páginas 2 e 3 conferidas visualmente. Extração técnica alcançou 152 páginas, o que **não significa leitura semântica integral**. O inventário inicial tem 52 conceitos e permanece aberto.

## Rastreabilidade e ferramentas

scripts/extract-book.py é ferramenta read-only de extração, não pipeline de conteúdo oficial. Requer Python com PyMuPDF; escreve texto/outline e PNGs de 1–4 em tmp/book, ignorado no Git. Usar `python scripts/extract-book.py` em ambiente com a dependência; o alias Python deste Windows está indisponível, então esta tarefa usou o runtime uv localizado e PYTHONPATH temporário. Não impor Python como dependência da SPA ou do check documental.
Evidência estruturada datada em docs/sources/book-outline.json e book-inventory.json; atualizações exigem revisão dos documentos derivados, sem reescrever o PDF.

## Ambiguidades iniciais

DECISION-026: Objetivo; DECISION-027: Ataque/CD por Técnica; DECISION-028: etapa de arredondamento; DECISION-029: efeitos automáticos e escolhas internas.
Livro do Mestre é citado em PDF 9 (criação de NPC) e64 (classificação de Grau/requisitos); esse arquivo não está no workspace. Regras dependentes não podem ser inventadas.
