# Falhas críticas (§7.7)

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §7.7, pp. 119–120. O texto foi extraído por página e a tabela conferida visualmente nas duas páginas. Esta síntese registra a estrutura normativa, não implementa resolução automática de combate.

## Regra e aplicabilidade

- Um resultado natural 1 causa falha automática.
- Em combate, rola-se 1d20 na tabela tanto para falhas de ataque quanto de defesa.
- Se o resultado não puder ocorrer naquela situação, role novamente até obter resultado aplicável. O livro cita como exemplos resultado que exige arma ou alvo válido ausente, e resultado dependente de ataque quando a falha foi numa defesa; exceções escritas na própria tabela devem ser respeitadas.
- A tabela aplica-se a situações de combate, ataque ou defesa.

## Resultados

| d20 | Efeito descrito no livro | Condição/limite textual |
| --- | --- | --- |
| 1 | O adversário alvo do ataque ou que provocou a defesa pode gastar uma Reação para realizar imediatamente ataque comum com arma ou golpe contra quem falhou, com +5 no acerto. | Respeitar alcance, obstáculos, munição e recarga; não permite Técnica personalizada. O personagem pode defender normalmente se tiver Reação, ou usa defesa passiva. Se o adversário não tiver Reação ou ataque válido, role de novo na tabela. |
| 2–3 | O próximo ataque contra o personagem tem vantagem. | Até o início do próximo turno; termina após esse ataque ou no prazo, o que vier primeiro. |
| 4–5 | Desvantagem em jogadas defensivas. | Até o início do próximo turno. |
| 6–7 | Uma arma empunhada que possa ser solta voa 9 m em direção aleatória. | Exige arma empunhada que possa ser solta. |
| 8–9 | O próximo ataque contra o personagem tem margem de crítico 18–20. | Até o início do próximo turno; usar margem normal do atacante se mais ampla; termina após o ataque ou no prazo, o que vier primeiro. |
| 10 | Se a falha foi num ataque, ele acerta o aliado mais próximo que seja alvo válido daquele ataque. | Respeitar alcance e obstáculos; resultado não aplicável em falha defensiva, conforme regra geral de nova rolagem. |
| 11–12 | Deslocamento reduzido pela metade por 1d4 rodadas. | Duração rolada conforme o texto. |
| 13–14 | Recebe a condição Cansado. | Até o início do próximo turno. |
| 15–16 | A falha só danifica a arma se ela for exposta a ameaça concreta ao material. | Aplicar conservação da §8.4; sem ameaça, não há dano ao equipamento. |
| 17–18 | Sofre 1d4 de dano interno no início de cada um dos próximos 1d4 turnos. | Rolar duração uma vez ao receber o resultado; ataques sofridos e ações adicionais não repetem esse dano. |
| 19–20 | Se a falha ocorreu num ataque capaz de atingir o próprio usuário naquela situação, ele é acertado por esse ataque. | Condicional à falha em ataque e à capacidade contextual de atingir o usuário. |

## Classificação e limites

- Conceito BOOK-042: regra/estado de combate, candidato `SESSION_STATE`.
- A tabela contém consequências temporárias e condições contextuais; rolagens, escolha de alvo, Reações, duração e aplicação de dano pertencem à resolução de sessão. Não há indicação Penpot identificada para automatizar esta tabela.
- A regra de falha automática em 1 natural e a tabela não bastam para autorizar um motor de combate ou cálculos automáticos na ficha.
- Dependências para consulta quando um RQ alcançar estes efeitos: §§1.1, 4.2, 7.2, 7.3, 7.6, 8.4 e 10.1.
- A evidência visual de p. 120 também inicia §7.8 Ferimentos Brutais; essa seção será mapeada em lote próprio.

## Ambiguidades

Não foi identificada ambiguidade mecânica que exija decisão nesta seção durante este lote. Termos e situações que dependem do contexto da mesa permanecem condicionais conforme o texto; não foram convertidos em novos critérios automáticos.
