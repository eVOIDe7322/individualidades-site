# Ferimentos brutais (§7.8)

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §7.8, pp. 120–122. Leitura textual e conferência visual da regra de gatilho, tabela e tratamento. Esta síntese mapeia a regra e seus estados de sessão; não define um subsistema executável.

## Gatilho e teste

- Faça um teste quando o personagem perder **mais da metade** dos PV máximos em uma única execução de ataque ou efeito, depois de resistência, RD e outras proteções.
- Some os golpes contra o personagem que pertençam à mesma execução; avalie ataques diferentes separadamente. O exemplo do livro: com 24 PV máximos, perder 13 provoca o teste, perder 12 não.
- O primeiro teste da Cena é Fortitude CD 15. Cada teste subsequente provocado pelo mesmo gatilho na Cena aumenta a CD em +5, mesmo que testes anteriores tenham sido bem-sucedidos. Ao fim da Cena, a CD retorna a 15.
- O aumento da CD geral não se aplica a testes específicos de Defeitos ou Técnicas: eles mantêm CD e progressão próprias e não aumentam a progressão geral.
- Sucesso evita apenas o novo ferimento; não devolve PV perdidos. Em falha, role 1d20 na tabela e aplique o resultado.

## Tabela “Ferimento Extremo”

| d20 | Resultado e efeito descrito | Limites/observações |
| --- | --- | --- |
| 1 | Cicatriz leve: ganha uma pequena cicatriz no corpo. | O texto não associa penalidade mecânica. |
| 2–3 | Costela fraturada: no turno, no máximo uma ação padrão ou uma ação bônus; movimento, ações livres e Reações seguem normais. Sofre −2 em Fortitude. | A redação não detalha duração; ferimentos persistem até tratamento necessário. |
| 4–6 | Perna fraturada: cada deslocamento é reduzido em 25%, usando 75% do valor que teria sem a lesão. | Aplicação permanece estado de sessão. |
| 7–9 | Fratura de braço: desvantagem para realizar ações com aquele membro. | “Aquele membro” é contexto da lesão; sem membro identificado, o texto não especifica como resolver. |
| 10–12 | Ferida interna: antes de ação padrão ou bônus, faça Fortitude CD 15. Falha gasta a ação sem efeito e impede Reações até o início do próximo turno; movimento e ações livres seguem normais. | A tabela não especifica duração da lesão em si; ver tratamento. |
| 13–15 | Contusão cerebral: fica Inconsciente por 1d8 horas. | Duração rolada conforme a tabela. |
| 16–17 | Hemorragia interna: fica Sangrando, com dano de 1d12 em cada falha no teste da condição. | Resolver uma vez no início do turno conforme §10.1; ações extras não repetem o dano. Estancar sangramento não remove o ferimento. |
| 18 | “Desfigurar”: o rosto sofre desfiguração severa que não pode ser tratada normalmente; enquanto possuir essa condição, −5 em testes de Carisma e +2 em Intimidação. | O texto não dá outro nome nem prazo para a condição; não inferir que o tratamento normal a remove. |
| 19 | Perda de perna ou pé: deslocamento reduzido à metade e desvantagem em testes de Reflexo e Acrobacia. | Recuperação exige capacidade/tratamento que reverta expressamente o efeito. |
| 20 | Perda de braço ou mão: perde o braço, não pode segurar armas de duas mãos, tem desvantagem em testes de Reflexo para segurar objetos em queda e −2 para agarrar inimigos. | Recuperação exige capacidade/tratamento que reverta expressamente o efeito. |

## Tratamento e recuperação

- Recuperar PV não remove automaticamente um ferimento brutal. Cada lesão exige cuidados adequados e prazo próprio, definidos pelo Mestre conforme gravidade e recursos disponíveis. O Mestre informa tratamento, prazo e quais penalidades podem cessar com os primeiros cuidados.
- Medicina pode avaliar e tratar a lesão, com treinamento e materiais compatíveis. Se houver teste, o Mestre define a CD; sucesso realiza o tratamento proposto. A recuperação segue o prazo informado; ao concluir cuidados e prazo, removem-se as penalidades recuperáveis.
- Descanso ou recuperação de PV, por si só, não restaura membros perdidos nem remove sequelas permanentes. É necessária capacidade ou tratamento que permita expressamente revertê-los.

## Classificação, evidência e limites

- Conceito BOOK-042: estado/regra de combate, candidato `SESSION_STATE` e `GM_DECISION` nos aspectos em que o Mestre escolhe tratamento, prazo, recursos ou CD.
- A ficha mostra PV máximos conforme a nota [PENPOT-005](../PENPOT_NOTES.md#penpot-005); essa indicação não solicita execução de teste, acumulação de CD por Cena, rolagem da tabela ou acompanhamento de tratamento.
- O teste, a sequência de ataques, os efeitos da tabela, a Cena, condições, tratamento e recuperação não foram aprovados como automação da ficha. Não inferir um contador, temporizador, modelo médico ou cálculo a partir da existência das regras.
- Dependências para RQ que use esta seção: §§1.1, 6.1, 7.2, 7.3, 7.7, 8.4 e 10.1. A §10.1 e o catálogo de condições serão consultados separadamente.
- Não há DECISION-REQUIRED criada neste lote: elementos discricionários estão atribuídos ao Mestre pelo livro; detalhes de implementação não estão em escopo.
