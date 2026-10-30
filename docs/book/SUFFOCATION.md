# Sufocamento (§7.13)

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §7.13, p. 126. A regra foi lida textualmente e conferida visualmente; a mesma página inicia §7.14 Terrenos. A busca de comentários Penpot pertinentes na página ativa `04 — Experiments` (`ebd0af5f-910d-80f4-8008-d45c69a7c160`) não encontrou threads sobre sufocamento, respiração ou fôlego.

## Regra registrada

- O personagem pode ficar sem respirar por um número de turnos igual à Constituição.
- Depois desse período, sofre 1d10 de dano verdadeiro por turno, acrescentando um dado a cada turno.
- Faça Fortitude contra CD 10, com +5 na CD a cada turno, para evitar inconsciência.
- Dano verdadeiro ignora resistência e redução conforme §7.12.

O texto não explicita o turno exato em que o primeiro dano e o primeiro teste ocorrem, a ordem entre ambos dentro do turno, nem como termina a inconsciência após falhar. Não fixar sequência ou recuperação por inferência.

## Classificação e limites

- Conceito no inventário: BOOK-045, junto das seções de terreno/visibilidade; candidato `SESSION_STATE`.
- Ficar sem respirar, contar turnos, acumular dados, testar Fortitude, aplicar dano e acompanhar inconsciência são estado/resolução de sessão. Não há comentário Penpot que indique execução dessas regras ou um contador de fôlego na ficha.
- Dependências: Constituição, Fortitude (§6.1), testes gerais (§1.1), dano verdadeiro (§7.12) e regras de condições/inconsciência (§10.1).
- **DECISION-044** registra a sequência temporal e o encerramento da inconsciência como pendências, somente necessárias antes de automatizar acompanhamento de sufocamento. Até lá, não implementar cronômetro ou resolvedor.
