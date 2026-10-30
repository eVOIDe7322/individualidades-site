# Propriedades especiais de armas e equipamentos

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Status: §8.7 mapeada textualmente e conferida visualmente nas páginas físicas 141–144. Inventário de propriedades do livro, não catálogo de produção nem motor de combate/equipamentos.

Fonte primária: [Individualidades.pdf](../../references/Individualidades.pdf), §8.7, pp. 141–144; edição/hash em [SOURCES](../SOURCES.md). Conceito BOOK-048 em [INVENTORY](INVENTORY.md). Consultar também [SUPPORT-EQUIPMENT](SUPPORT-EQUIPMENT.md) para §§8.1–8.6, [SHOTS-AND-SHIELDS](SHOTS-AND-SHIELDS.md), [DAMAGE-TYPES](DAMAGE-TYPES.md), [MANEUVERS](MANEUVERS.md) e [ACTION-TYPES](ACTION-TYPES.md).

## Regras de escopo da seção

- As propriedades descritas são aplicações dos modelos comuns de §8.4 e já estão incluídas em seus preços. A ficha registra propriedades apenas dos itens utilizados.
- A propriedade só beneficia o uso do próprio item e não concede ataques, Reações ou dano adicional além do efeito descrito.
- Manobras seguem §7.4; preparar, sacar, recarregar e usar equipamentos seguem §7.3. Bônus da propriedade em manobra melhora somente o teste indicado; acertar ainda substitui o dano pelo efeito da manobra.
- Arma sem indicação de Duas mãos pode ser usada com uma mão. Exigência expressa de Duas mãos prevalece.
- Estatísticas e efeitos abaixo descrevem regras para resolução em jogo. Não há indicação Penpot para automatizar ataque, gasto/consumo, distância, dano, RD, condição, contenção ou efeitos de item.

## Armas corpo a corpo — §§8.7, pp. 141–142

| Item / propriedade | Aplicação registrada | Classificação candidata / limite |
| --- | --- | --- |
| Bastão e espada — Versátil | Com duas mãos, +2 no dano da arma; com uma mão, dano normal. Não aumenta dano de manobra. | `STRUCTURED_DATA`; aplicação depende de mãos usadas. Não duplicar com dano de manobra. |
| Lança — Haste | Exige duas mãos; ataques e manobras com a arma até 3 m, também pode atingir alvos adjacentes; não concede Reação contra quem se aproxima. | `STRUCTURED_DATA` + `SESSION_STATE`; alcance e Reações conforme texto, sem inferir interceptação. |
| Foice — Gancho | Exige duas mãos; +2 em Luta para Derrubar usando lâmina ou haste. | Bônus somente ao teste indicado; dano é substituído pelo efeito da manobra ao acertar. |
| Martelo — Impacto | Exige duas mãos; +2 em Luta para Empurrar; distância segue a manobra. | Bônus somente ao teste de Empurrar; não inventar distância adicional. |
| Nunchaku — Flexível | +2 em Luta para Desarmar; corrente não ignora escudos ou Bloqueio automaticamente. | Bônus somente ao teste indicado; não atribuir bypass de defesa. |
| Machadinha — Arremesso | Pode ser arremessada com alcance normal de `(9 + 1,5 × Força)` m; usa faixas de §7.3; dano é o da arma, sem Força salvo Talento que permita. | Fórmula é texto de regra, não autorização de cálculo automático; aplicar exceção de Talento somente quando a fonte estiver definida. |
| Manopla e soqueira — Golpe equipado | Some o bônus da tabela de §8.4 ao dano do golpe desarmado, incluindo melhorias desse golpe. Some Força uma vez; duas peças não duplicam bônus em um golpe. | Depende da arma equipada e das fontes de dano; somar Força uma única vez. Ver §8.4 e PENPOT-165/166 somente para interações de RD/resistência, não como calculadora. |
| Arma improvisada — Adaptação | Mestre define tipo de dano, peso e mãos necessárias conforme objeto. Dano comum permanece 1d6; aparência semelhante não concede propriedade de arma fabricada. | `GM_DECISION`; não inferir tamanho/peso/propriedades por imagem ou nome. Dados desconhecidos permanecem não informados. |

## Armas à distância — §8.7, p. 142

- Cada ataque comum consome uma unidade de munição mesmo ao errar. Carregador informa quantos disparos cabem antes de recarregar; não significa ataques adicionais. Dano e alcance seguem §8.4.

| Item / propriedade | Aplicação registrada | Classificação candidata / limite |
| --- | --- | --- |
| Arcos — Tensionada | Exigem duas mãos para disparar. Retirar e posicionar flecha acessível integra o ataque; não custa mais 9 m de recarga a cada flecha. Buscar munição guardada segue sua forma de armazenamento. | Consumo/armazenamento é estado de sessão; não retirar custo de busca de munição guardada. |
| Pistola — Uma mão | Pode disparar com uma mão e manter um item na outra. Recarregar exige uma mão livre para manipular munição. | Estado de mãos e recarga contextual; não inferir que toda interação de recarga seja livre. |
| Submetralhadora e rifle de assalto — Automática | Exigem duas mãos. Antes do teste, pode gastar 3 munições em vez de 1 para +1 no ataque contra um alvo. Um teste, dano normal uma vez; rajada não acrescenta golpes. | Uma única rolagem/instância de dano; gasto opcional decidido antes do teste, dependente de sessão. |
| Espingarda — Dispersão | Exige duas mãos. +2 no ataque contra um alvo a até metade do alcance normal. Continua sendo um ataque contra uma criatura; penalidade de disparo em combate próximo permanece. | Distância contextual; não amplia alvos/área e não remove penalidade de §7.3. |
| Rifle de precisão — Apoiada | Exige duas mãos. Com apoio firme, gasta 4,5 m de movimento para +2 no próximo ataque com a arma neste turno. Mover-se antes do disparo encerra o benefício; preparação repetida não acumula. | Estado temporário do turno; nenhuma automação de movimento, apoio ou bônus indicada pelo Penpot. |

## Munições especiais — §§8.7, pp. 142–143

| Munição | Efeito e limites | Classificação candidata / limite |
| --- | --- | --- |
| Perfurante | Flecha ignora até 5 pontos da RD aplicável ao próprio dano, mínimo zero. Não ignora resistência, imunidade ou PV de Barreira. Outras armas de Perfuração só ignoram RD se outra regra permitir. | `SESSION_STATE`; não transformar em bypass universal de RD ou resistência. |
| Arpão | Ao acertar, flecha fixa no alvo. Se presa a cabo preso/segurado, alvo não pode afastar-se além do comprimento disponível; flecha sozinha não aplica Agarrado. Retirar: ação padrão, sem dano adicional. Puxar criatura: ação padrão e Atletismo (Força) oposto; sucesso aproxima 1,5 m. Cabo precisa suportar esforço e ter caminho livre. | Ataque, cabo, posição e oposição são contextuais; não equiparar fixação à condição Agarrado. |
| Borracha | Causa dano normal da arma como Contusão. Ao reduzir criatura a 0 PV, deixa-a inconsciente e estabilizada. Não desfaz ferimentos/efeitos sofridos nem torna disparo inofensivo. | Estado final de combate; não automatizar consciência/estabilização ou apagar efeitos anteriores. |

## Equipamentos e suporte — §8.7, p. 143

| Propriedade / itens | Regra registrada | Classificação candidata / limite |
| --- | --- | --- |
| Protetor — escudos e uniformes | Fornecem apenas RD e bônus indicados. Escudo precisa estar empunhado para ajudar em Bloqueio; carregá-lo nas costas não concede benefício. Resistência, RD e acúmulo seguem §7.12. | Estado “empunhado” é relevante; cruzar com [SHOTS-AND-SHIELDS](SHOTS-AND-SHIELDS.md) e [DAMAGE-TYPES](DAMAGE-TYPES.md). Não duplicar RD nem presumir escudo como requisito de Bloqueio. |
| Acesso rápido — bandoleira e mochila | Bandoleira permite sacar/guardar dois itens escolhidos como ação livre; prepara o item, não paga ativação/ataque. Mochila aumenta carga, mas conserva custo adicional para retirar objeto. | Acesso/armazenamento não equivale a uso/ativação. Peso/carga continua pendente em DECISION-048. |
| Contenção — cordas, correntes e algemas | Precisam ser aplicadas ao alvo; possuir o item não impede agir. Manobras e procedimento de algemas seguem §8.4. Material, fixação e anatomia limitam contenção; nenhum item suprime Individualidades por si só. | `SESSION_STATE`/`GM_DECISION`; usar [MANEUVERS](MANEUVERS.md) e §8.4; posse não é condição aplicada. |
| Condução e suporte — discos, luvas e dispositivos | Usam a função registrada em §8.3. Conduzir/projetar efeito não duplica alcance, dano ou número de alvos. Reservatório guarda apenas recurso/material previsto; só aumenta PI Máximo se efeito declarar explicitamente. | Não interpretar item como capacidade genérica ou fonte de PI. Ver [SUPPORT-EQUIPMENT](SUPPORT-EQUIPMENT.md). |

## Modelos personalizados — §8.7, p. 144

- Adaptação pode alterar aparência e modo de operação sem mudar números. Se acrescentar vantagem mecânica, definir efeito, condição de uso e preço com Mestre, usando §8.6 como referência.
- Propriedade já incluída no modelo não precisa ser comprada novamente.
- Equipamentos ajudam a executar a Individualidade; Técnicas continuam pagando custos e respeitando Base.
- A frase não transforma automaticamente toda função do equipamento em Técnica nem permite remover custos/requisitos; compatibilidade e criação são avaliadas segundo as regras referenciadas.

## Penpot e implementação futura

- PENPOT-072/073/089/109 são os comentários capturados pertinentes ao inventário/equipamento: registrar propriedade, munição e condição de uso quando existirem; adicionar registro ao inventário; seleção não equipa, dispara, consome ou compra por si só; formulário personalizado guarda função/propriedades.
- PENPOT-017, 165 e 166 ajudam a interpretar o contexto de Bloqueio, RD e resistência: modificador de Bloqueio usa valores definidos sem duplicação; RD contextual/manual não é defesa permanente; resistência é por tipo/contexto, reduz metade antes da RD e respeita gatilho/duração da fonte. Esses comentários não descrevem resolução automática do combate ou dos itens.
- Não foi localizado comentário capturado específico para as propriedades de arma de §8.7, rajadas, projéteis especiais ou estados “empunhado/apoiado”. Estado dos comentários atuais no Penpot não foi verificado diretamente pelo MCP neste lote (`NOT_VERIFIED_IN_MCP`); confirmar a versão atual das threads antes do RQ.
- IDs de design RQ-043/RQ-044 nos comentários Penpot são externos e não se tornam RQs do repositório.

## Proveniência e pendências

- Páginas físicas 141–144 foram extraídas e conferidas visualmente; §8.7 termina na p. 144 e o capítulo 9 começa na p. 145.
- Dependências: §§7.2–7.4, 7.12, 8.3–8.6 e regras de Técnica/Individualidade aplicáveis. Estas referências não autorizam ampliar o escopo para calculadora de combate.
- DECISION-053 registra a distinção ainda não decidida entre item possuído/carregado/guardado e estados de item atualmente empunhado/preparado/em uso.
- Nenhuma regra executável ou catálogo de produção foi criado. Próximo lote: §9.1 Aprovação Pública.
