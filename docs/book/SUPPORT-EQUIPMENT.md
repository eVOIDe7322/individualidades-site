# Equipe de suporte

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Status: mapeamento textual e conferência visual de §§8.1–8.6, pp. 130–140. Este documento não representa catálogo de produção aprovado nem especificação de transação financeira.

Fonte primária: [Individualidades.pdf](../../references/Individualidades.pdf), §8.1, p. 130; edição e hash em [SOURCES](../SOURCES.md). Conceito relacionado: BOOK-046 em [INVENTORY](INVENTORY.md).

## Registro por seção

| Seção / página | Fonte observada | Tipo / classificação candidata | Automação indicada? | Limites e rastreabilidade |
| --- | --- | --- | --- | --- |
| §8.1 / p. 130 | Especialistas em suporte criam equipamentos adaptados às Individualidades. | Descrição de papel/atividade; `DISPLAY_ONLY` no escopo da ficha, sujeito à confirmação de produto. | Não. O trecho não descreve operação de interface ou cálculo. | A frase não define quem pode criar, como contratar, custos, requisitos, catálogo, aprovação, manutenção ou efeito mecânico. Não derivar nenhuma dessas regras dela. BOOK-046. |
| §8.2 / p. 130 | Traje especializado pode reduzir riscos, compensar fraquezas e melhorar o uso da Individualidade. Aquisição ou desenvolvimento segue campanha e decisões do Mestre. Definem-se funções de suporte com o Mestre; o exemplo descreve reservatório para armazenar material produzido pelo corpo e liberá-lo depois. Escolhe-se um benefício para o traje: reduzir 1d6 de dano (Contusão, Corte ou Perfuração); bônus de 1–5 pontos de Popularidade; +1,5 m de deslocamento que conta no teto de bônus contínuos de §2.3; ou +1 em uma Perícia à escolha. | Conteúdo estruturado de traje/benefício é candidato a `STRUCTURED_DATA`; definição da função, aquisição e desenvolvimento dependem de campanha/Mestre (`GM_DECISION`). | A seção lista opções de benefício, mas não indica automação. PENPOT-012/022 tratam de entradas manuais gerais de bônus por perícia/deslocamento; não associam explicitamente a origem traje nem definem o cálculo/automação de seus efeitos. | “Escolha um benefício” está no singular; preservar uma escolha por traje conforme o texto. Não inferir escolha automática, compra, preço ou aprovação. DECISION-046 registra quais tipos de dano são cobertos pela redução; DECISION-047 registra escopo e teto do bônus de deslocamento. BOOK-046; BOOK-013; PENPOT-012/022. |
| §8.3 / pp. 131–132 | Itens ampliam a utilidade do poder ou facilitam seu controle; funções devem ser criadas para a Individualidade com o Mestre. Três exemplos (não um catálogo exaustivo) aparecem com Peso 2 cada: **Equipamento de tiro certeiro** dispara até cinco discos condutores como ação bônus a até (9 + 1,5 × INT) m; dirige descargas em linha aos discos dentro do alcance final da Técnica, sem multiplicar esse alcance; recolher exige outra ação bônus. **Faixa de Captura** prende alvo a até (6 + 1,5 × TEC) m; ação bônus e 2 Estamina permitem fazer ataque; acerto deixa Alvo Agarrado; escapar é Atletismo contra CD 20. **Luvas da Força Aérea** exigem FOR 6; projetam golpes pelo ar a alcance normal de (6 + 1,5 × FOR) m; usam teste normal de Luta e dano do golpe; projeção é ataque à distância nas faixas de §7.3; não estende golpes de contato nem Reações corpo a corpo. | Exemplos e funções de itens: `STRUCTURED_DATA` para registro descritivo; uso, alvos, ataques e custos são resolução de sessão (`SESSION_STATE`/`GM_DECISION`). | Não. Fórmulas e operações do livro, sem indicação explícita do Penpot para automação, não autorizam cálculos nem resolução de ações pela aplicação. | A seção chama as funções de exemplos possíveis; não tratar como catálogo oficial exaustivo ou escolhas balanceadas. Mestre participa da criação. Pesos aparecem sem unidade; DECISION-048. Dependências: §§1.1, 4.5, 7.2–7.3, 7.12 e 8.4. BOOK-046; PENPOT-072/073/089/109. |
| §8.4 / pp. 132–136 | Carga é `6 + Força`. Itens íntegros funcionam normalmente; danificados continuam funcionando, mas precisam reparo e outro dano relevante pode quebrá-los; quebrados ficam sem função principal até reparo. Estado só muda por ameaça concreta (ex.: ataque deliberado ao item, corrosão, esmagamento, consequência expressa de habilidade/Defeito); ataque comum contra portador e falha crítica não danificam automaticamente. Em geral, primeira ocorrência relevante deixa item Danificado; outra no mesmo item pode quebrá-lo; destruição clara pode quebrá-lo diretamente. Munição/consumíveis são gastos conforme suas regras. Reparos simples ocorrem fora de combate com tempo/ferramentas; Mestre define exigência; teste só para reparo difícil/sob pressão; reparo suficiente restaura Íntegro; item destruído pode exigir reconstrução/substituição. Barreiras, estruturas e efeitos com PV seguem regras próprias, não estados de equipamento. Catálogos tabulados abaixo. | Catálogos/equipamento e estado: `STRUCTURED_DATA`; ameaça e reparo são regra contextual de sessão (`SESSION_STATE`/`GM_DECISION`). | Não. Não automatizar dano a itens, carga, reparos, consumo, efeitos de armas/equipamentos ou tabelas de estatística apenas com base na existência da regra no livro. | O estado do equipamento não reduz por si só RD ou bônus de Bloqueio (exemplo do escudo). Arma improvisada tem tamanho/peso “?”; peso/unidade de carga DECISION-048. Asterisco junto a Escudo Grande não encontra nota correspondente no trecho/páginas consultados: DECISION-049. Dependências: §§1.1, 7.3, 7.12, 7.16 e 8.5–8.6. BOOK-046; PENPOT-072/073/089/109. |
| §8.5 / pp. 136–139 | Moeda usa símbolo `$`, definido pela campanha. Preços são referências ajustáveis pelo Mestre antes da compra; dinheiro não garante fornecedor/oficina/material. Pacote inicial: Uniforme Básico e Mochila; escolher arma ou conjunto de ferramentas até `$ 1.000`; arma à distância inclui pacote compatível de munição comum; mais `$ 500` para demais compras; escolha inicial não gera troco; Mestre pode adaptar pacote. Ferramentas servem a atividade registrada, permitem tarefas que exigem os instrumentos, ainda requerem treinamento apropriado, não concedem bônus e pesam 1. Compra: pagar preço de item/pacote; quantidades consumíveis/munição vêm de §8.4; munição de borracha é acréscimo de 50% ao pacote compatível. Venda: se houver comprador, item Íntegro vende por 50% do valor de referência incluindo melhorias; Danificado/Quebrado exige avaliação do Mestre. Registrar apenas dinheiro/recursos relevantes à aventura. | Catálogo de preços e pacote inicial: `STRUCTURED_DATA`; saldo e posse como dados separados; negociação, disponibilidade e avaliação contextual (`GM_DECISION`). | Penpot apresenta saldo manual e separa preço, saldo e registro de inventário; seleção/consulta não debita dinheiro. Não há indicação de cálculo/compra automática por seleção. | DECISION-050: produto ainda não fecha operação transacional de compra/venda, ajuste de preço por campanha ou histórico. DECISION-051: forma de aplicar pacote inicial ao criar ficha não definida. PENPOT-068/073/076/109; BOOK-046/047. Dependências: §§8.2–8.4 e campanha/Mestre. |
| §8.6 / pp. 139–140 | Aprimoramentos são alterações físicas em armas, trajes ou ferramentas; custo é além do preço do equipamento e inclui materiais/instalação comum. Instalar fora de combate com ferramentas/conhecimento adequados; Mestre informa prazo/materiais especiais. Instalação comum com recursos e sem pressão não exige teste; Tecnologia quando tarefa tiver dificuldade/risco real. Não custa PT. Melhorias numéricas não aumentam por compras repetidas; bônus da mesma finalidade não acumulam entre equipamentos, salvo autorização expressa (ex.: Escudo com Bloqueio); funções distintas podem coexistir se compatíveis. Outras melhorias criadas com Mestre usam preços/benefícios como referência; funções ligadas à Individualidade respeitam compatibilidade com Base e custos/requisitos de Técnicas. Equipamento não altera Grau original de Qualidades/Defeitos nem recalcula Saldo. Suporte de Defeito registra funcionamento/compromisso e ajuda sem apagar permanentemente a fraqueza nas situações normais. Reparos: valor de referência usa preço da peça + melhorias instaladas, não promoção nem revenda; Danificado custa 10%, Quebrado e reparável 25%; arredondar para baixo, mínimo `$ 1`. Reparo concluído retorna a Íntegro; Mestre informa tempo/recursos; destruído pode exigir reconstrução/substituição. | Catálogo/instância de melhorias: `STRUCTURED_DATA`; compatibilidade, instalação, teste e reparo dependem da situação/Mestre (`GM_DECISION`). Cálculo monetário é regra explícita do livro, mas não há indicação Penpot de automação. | Nenhum cálculo/fluxo automático para instalar melhoria, aplicar bônus, verificar compatibilidade ou cobrar reparo indicado pelo Penpot consultado/capturado. Fórmulas não bastam para automatizar. | DECISION-052: representação de melhorias instaladas e valor de referência na instância do item antes de automação. Custos e arredondamento do livro estão explícitos; não alterar. Dependências: §§4.4, 4.8, 5, 7.3, 8.2–8.5. BOOK-047; BOOK-046; conteúdo Penpot genérico em PENPOT-072/089. |

### Catálogos impressos em §8.4

Estatísticas abaixo são transcrição estruturada do livro para rastreabilidade. Não são ainda um catálogo de produção aprovado. `—` e `?` são mantidos como impressos; não converter em zero ou dado presumido.

#### Armas corpo a corpo — p. 133

| Arma | Dano e tipo | Tamanho | Peso |
| --- | --- | --- | ---: |
| Arma Improvisada | 1d6, variável | ? | ? |
| Bastão | 1d8, Contusão | 1,5 m | 3 |
| Foice | 1d10, Corte | 1 m | 3 |
| Espada | 1d8, Corte | 90 cm | 3 |
| Lança | 1d8, Perfuração | 1,5 m | 4 |
| Machadinha | 1d6, Corte | 45 cm | 2 |
| Manopla | Desarmado +4, Contusão | — | 2 |
| Martelo | 1d10, Contusão | 1,2 m | 4 |
| Nunchaku | 1d8, Contusão | 90 cm | 3 |
| Soqueira | Desarmado +2, Contusão | — | 1 |

#### Armas de longo alcance — p. 133

| Arma | Dano | Carregador | Alcance | Tamanho | Peso |
| --- | --- | ---: | ---: | ---: | ---: |
| Arco Curto | 1d6 | — | 35 m | 1 m | 1 |
| Arco Longo | 1d8 | — | 70 m | 1,6 m | 2 |
| Arco Composto | 1d10 | — | 140 m | 1 m | 3 |
| Pistola | 2d8 | 15 | 50 m | 30 cm | 2 |
| Submetralhadora | 2d8 | 30 | 100 m | 60 cm | 3 |
| Espingarda | 4d6 | 6 | 35 m | 1 m | 4 |
| Rifle de Assalto | 2d12 | 30 | 200 m | 1 m | 4 |
| Rifle de Precisão | 3d10 | 5 | 500 m | 1,2 m | 5 |

#### Escudos e uniformes — p. 134

| Item | Efeito tabulado | Tamanho | Peso |
| --- | --- | --- | ---: |
| Escudo Pequeno | Reduz dano tomado em 2; +1 no teste de Bloqueio | 40 cm | 2 |
| Escudo | Reduz dano tomado em 4; +2 no teste de Bloqueio | 90 cm | 4 |
| Escudo Grande* | Reduz dano tomado em 8; +3 no teste de Bloqueio | 110 cm | 6 |
| Uniforme Básico | Reduz dano tomado em 2 | — | 1 |
| Uniforme de Treino | Reduz dano tomado em 1d6 | — | 1 |

#### Munições — p. 134

| Item | Função / pacote | Tamanho | Peso |
| --- | --- | --- | ---: |
| Flechas comuns | 40 flechas | 70 cm | 1 |
| Flecha Perfurante | Ignora 5 de RD; pacote de 20 | 75 cm | 1 |
| Flecha Arpão | Agarra no alvo; pacote de 20 | 75 cm | 1 |
| Munição Leve | Para Submetralhadoras e Pistolas; pacote de 30 | 15 cm | 1 |
| Cartucho de Espingarda | Pacote de 12 | 20 cm | 1 |
| Munição Longa | Para Rifles de Assalto; pacote de 60 | 25 cm | 3 |
| Munição Pesada | Para Rifles de Precisão; pacote de 10 | 15 cm | 1 |
| Munição de Borracha | Causa dano não letal (Contusão); peso conforme pacote de munição aplicável | 5 cm | Conforme pacote |

#### Itens gerais — pp. 134–135

| Item | Função tabulada | Tamanho | Peso |
| --- | --- | --- | ---: |
| Bandoleira | Escolha dois itens para sacar/guardar como ação livre | 1,2 m | 1 |
| Kit Médico | Estabiliza criatura morrendo | 30 cm | 1 |
| Antídoto | Cura Envenenamento | 15 cm | 1 |
| Cura Rápida | Restaura 2d6 + 2 PV | 15 cm | 1 |
| Corda | Corda de 18 m | 18 m | 2 |
| Corrente | Corrente de aço de 9 m | 9 m | 3 |
| Algema | Prende os pulsos de uma criatura | 30 cm | 3 |
| Lanterna | Ilumina cone de (18 + 1,5 × INT) m | 30 cm | 1 |
| Mochila | +3 de capacidade de carga; itens guardados exigem +4,5 m de deslocamento para pegar ou uma ação bônus | 90 cm | 0 |

### Uso detalhado dos itens gerais

- **Acesso ao item:** itens precisam estar em mãos; retirar de armazenamento segue custos de §7.3.
- **Kit Médico:** ação padrão, toque, sem teste; estabiliza criatura morrendo, que permanece inconsciente com 0 PV e deixa de fazer testes de morte. Dano posterior pode fazê-la voltar a morrer. Não restaura PV nem trata veneno, doença ou ferimento.
- **Antídoto:** ação padrão, pessoal ou toque; consumível de uso único, sem teste. Encerra envenenamento presente e efeitos mantidos pelo veneno, mas não restaura PV/ferimentos, não concede imunidade, não trata doenças ou efeitos sem natureza de veneno, e cede a exceção específica do veneno.
- **Cura Rápida:** ação padrão, pessoal ou toque; consumível de uso único, sem teste. Recupera 2d6 + 2 PV até o máximo; pode ser usada em inconsciente e devolver consciência se chegar a pelo menos 1 PV conforme regras de morte. Não restaura PE/PI nem remove condição/ferimento por si só.
- **Algemas:** prendem dois pulsos compatíveis, exigem contato e mãos acessíveis; não anulam Individualidades nem aplicam Agarrado/Imobilizado sozinhas. Prender: ação padrão; sem teste contra voluntário/inconsciente; resistente exige alvo Agarrado ou Imobilizado e Luta (Técnica) contra defesa normal, sem dano. Escapar: ação padrão e Acrobacia (Velocidade) CD 20, se anatomia permitir. Romper: ação padrão e Atletismo (Força) CD 25; sucesso deixa-as Quebradas. Abrir com chave: ação padrão, sem teste e com acesso. Cada nova tentativa exige ação; sem pressão/mudança, vale arbitragem normal. Preso não separa as mãos nem faz tarefas que precisam dessa liberdade; ainda pode andar, chutar e usar poderes que dispensam tais movimentos se condições permitirem. Soltar Agarrado não abre algemas, e abrir/romper algemas não encerra automaticamente Agarrado.

O catálogo tabula efeitos e estatísticas de sessão. Mantê-los em conteúdo estruturado não autoriza rolagem, gasto, mitigação, recuperação, condição ou transição de item automática.

### Preços de referência impressos em §8.5

O livro permite ao Mestre ajustar preços antes de uma compra. Os valores abaixo permanecem referências do cenário, não preço universal, saldo do jogador ou confirmação de disponibilidade.

#### Armas (pp. 137–138)

| Equipamento | Preço |
| --- | ---: |
| Arma improvisada | Conforme o objeto |
| Bastão | $ 80 |
| Machadinha ou soqueira | $ 100 |
| Foice, lança, martelo, nunchaku ou arco curto | $ 150 |
| Espada | $ 250 |
| Manopla ou arco longo | $ 300 |
| Arco composto | $ 800 |
| Pistola | $ 1.000 |
| Espingarda | $ 1.800 |
| Submetralhadora | $ 2.000 |
| Rifle de assalto | $ 3.500 |
| Rifle de precisão | $ 5.000 |

#### Proteção e suporte (p. 138)

| Equipamento | Preço |
| --- | ---: |
| Escudo pequeno / escudo / escudo grande | $ 300 / 600 / 1.200 |
| Uniforme básico / uniforme de treino | $ 200 / 1.000 |
| Traje especializado: uma função de §8.2 | $ 1.500 + uniforme |
| Equipamento de Tiro Certeiro | $ 1.500 |
| Faixa de Captura | $ 1.500 |
| Luvas da Força Aérea | $ 2.500 |

#### Munições (p. 138)

| Pacote | Preço |
| --- | ---: |
| Flechas comuns (40) | $ 40 |
| Flechas perfurantes (20) | $ 150 |
| Flechas arpão (20) | $ 100 |
| Munição leve (30) | $ 60 |
| Cartuchos de espingarda (12) | $ 60 |
| Munição longa (60) | $ 150 |
| Munição pesada (10) | $ 100 |
| Munição de borracha | Preço do pacote compatível +50% |

#### Itens gerais (pp. 138–139)

| Equipamento | Preço |
| --- | ---: |
| Bandoleira ou mochila | $ 100 |
| Kit Médico ou conjunto de ferramentas | $ 200 |
| Antídoto (uma dose) | $ 100 |
| Cura Rápida (uma dose) | $ 200 |
| Corda ou lanterna | $ 50 |
| Corrente ou algemas | $ 150 |

O pacote inicial, ajuste de preços, compra, venda e cadastro do inventário são conceitos separados. O livro descreve pagar/vender; o Penpot capturado não descreve uma operação transacional que altere saldo e inventário em conjunto.

### Melhorias de equipamento — §§8.6, pp. 139–140

| Melhoria | Efeito expresso no livro | Custo |
| --- | --- | ---: |
| Precisão | Uma arma recebe +1 em seus testes de ataque | $ 1.200 |
| Reforço ofensivo | Uma arma recebe +1 no dano, uma vez por uso; golpes múltiplos seguem §4.12 | $ 600 |
| Reforço protetor | Uma peça recebe +1 na redução de dano que já oferece, para os mesmos tipos protegidos | $ 1.000 |
| Ferramenta assistida | +1 em uma Perícia para uma tarefa específica realizada com o item; registrar a tarefa | $ 500 |
| Construção leve | Reduz peso do equipamento em 1, mínimo 1; não se aplica a pacotes de munição ou consumíveis | $ 400 |
| Proteção ambiental | Item funciona sob condição registrada (ex.: chuva intensa ou imersão breve), quando viável; não protege portador | $ 400 |
| Adaptação de uso | Adapta empunhadura, fixação ou comando à anatomia/forma do usuário; mantém ações e requisitos originais | $ 300 |

Os custos incluem materiais e instalação comum, mas são pagos além do preço do item. Efeitos e compatibilidade devem permanecer nos limites da descrição do livro; não acumular pelo simples ato de comprar a mesma melhoria mais de uma vez.

### Custos de reparo — §8.6, p. 140

| Estado | Custo de referência |
| --- | --- |
| Danificado | 10% do valor de referência do equipamento |
| Quebrado e reparável | 25% do valor de referência do equipamento |

Valor de referência para reparo = preço de referência da peça + melhorias instaladas. Não usar valor pago em promoção nem preço de revenda. Arredondar frações para baixo e cobrar no mínimo `$ 1`. Exemplo do livro: equipamento com preço de `$ 1.000` e melhoria de `$ 600` tem base `$ 1.600`; reparos custam `$ 160` (Danificado) ou `$ 400` (Quebrado e reparável). O cálculo não está aprovado para execução automática.

## Design e comentários Penpot

- Busca textual local em `docs/PENPOT_NOTES.md` por “equipe de suporte”, “especialistas em suporte” e termos correlatos não localizou comentário relacionado.
- PENPOT-012/022 descrevem entradas manuais gerais por perícia e deslocamento; sem vínculo explícito com os benefícios do traje. As notas de inventário/modais PENPOT-072/073/089/109 registram item, quantidade, peso, estado, observação, propriedades, munição/uso quando existentes, criação de equipamento personalizado e seleção para adicionar à ficha. Selecionar não implica equipar, usar, consumir ou comprar; dado de peso ausente não vira zero; preço não causa débito automático. Esses comentários estão capturados localmente, mas o MCP atual não respondeu; conferir se as threads foram alteradas/resolvidas antes de qualquer RQ.
- Não foi localizado comentário capturado que descreva automaticamente os efeitos funcionais dos três exemplos de §8.3. Para tais efeitos, estado: `NOT_VERIFIED_IN_MCP`; não interpretar como ausência de comentários.
- Antes de qualquer RQ de interface ou operação de equipe de suporte, verificar as threads da página/frame pertinente e registrar cada comentário relevante com ID PENPOT estável.

## Evidência e escopo

- Extração textual e inspeção visual de pp. 130–140 confirmam §§8.1–8.6, tabelas, pacote inicial, preços, benefícios/custos de melhoria, reparos, arredondamento e exemplo; §8.7 começa na p. 141.
- §2.3, p. 11, estabelece teto de +9 m ao melhorar uma modalidade específica; a relação exata desse teto com o bônus genérico de deslocamento do traje fica em DECISION-047.
- Nenhuma regra executável, entidade de banco ou fluxo de produto foi criado a partir desta descrição.
- As tabelas registram vários valores de Peso, mas não informam unidade. Preservar os valores como registrados sem rotular unidade ou validá-los contra limite de carga até DECISION-048; “?” e peso não informado continuam distintos de zero.
- A tabela marca Escudo Grande com asterisco, sem nota explicativa encontrada nas páginas consultadas; DECISION-049.
- §§8.1–8.6 mapeadas. A §8.7 está em [EQUIPMENT-PROPERTIES](EQUIPMENT-PROPERTIES.md).
