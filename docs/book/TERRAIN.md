# Terrenos (§7.14)

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §7.14, pp. 126–127. Leitura textual e conferência visual dos efeitos listados. Busca de comentários Penpot pertinentes na página ativa `04 — Experiments` (`ebd0af5f-910d-80f4-8008-d45c69a7c160`) não encontrou threads sobre terreno, embarcação ou regras aquáticas.

## Categorias e ambiente marítimo

- O livro cita ambientes urbanos, florestais, costeiros, aéreos e aquáticos.
- Define “ambiente marítimo” como estar em embarcações ou na água; as regras abaixo aplicam-se nesse contexto.
- Embarcação: teste de Fortitude CD 15 a cada hora para evitar Enjoado.

## Dentro d’água

1. Desvantagem em jogadas de ataque.
2. −5 em testes de Força e Velocidade.
3. Deslocamento reduzido à metade.
4. Ao sofrer dano submerso, teste de Fortitude CD 15; falha consome um turno de fôlego.

O efeito 4 refere-se especificamente a dano sofrido **submerso**; não generalizar para qualquer dano enquanto se está dentro d’água.

## Classificação e limites

- Conceito no inventário: BOOK-045, candidato `SESSION_STATE`/`GM_DECISION` conforme situação ambiental.
- Terreno, posição, duração de viagem, testes horários e estado submerso dependem da cena. Nenhum comentário Penpot indica seletor de terreno, aplicação automática de penalidades ou relógio de embarcação.
- Os efeitos para dentro d’água são explícitos, mas a seção não especifica como a ficha detecta o ambiente nem como acumular esses modificadores com outras fontes. Não criar controle ambiental ou cálculo geral por inferência.
- Falha no teste submerso consome um turno de fôlego, que se relaciona ao limite de §7.13; a sequência exata de sufocamento continua sujeita a DECISION-044 se um sistema tentar automatizá-la.
- A duração/encerramento de Enjoado segue a condição aplicável; §7.14 não define esses detalhes. Consultar §10.1 antes de qualquer RQ que os use.
- Dependências: §§1.1, 6.1, 7.3, 7.13 e 10.1. Esta ficha não automatiza testes ou efeitos de terreno.
