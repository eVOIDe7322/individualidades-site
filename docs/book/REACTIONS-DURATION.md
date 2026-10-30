# Reações, duração e pagamento

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §4.12, pp. 74–76. Este mapa registra mecânicas e evidência de cadastro; não implementa a resolução de uma sessão.

## Reações

- O registro da Técnica descreve Reações gastas, gatilho hostil percebido, momento e frequência. Exemplos de momento: antes do ataque, depois do acerto e antes do dano, depois de sofrer dano ou depois de uma ação hostil. Interromper uma sequência não desfaz eventos já resolvidos.
- O personagem dispõe de metade do Bônus de Proficiência em Reações por rodada (arredondada para baixo), mais benefícios expressos. Defesas, ações preparadas e Técnicas compartilham esse total.
- Frequência 1/rodada restringe aquela Técnica, sem remover outras Reações disponíveis.
- Repetível permite novo uso somente com gatilho novo, PI e Reações suficientes. A partir do segundo uso da mesma Técnica na rodada, há desconto de 1 PI, respeitados os pisos de Eficiência. A própria ativação ou uma cadeia equivalente não cria repetição.
- Automática dispensa ação, mas não custo, frequência ou evento independente. Técnicas que exigem 2 ou 3 Reações consomem essa quantidade se disponível; isso é avaliado como Limitação da ativação, não como criação de Reações adicionais. Contra-ataques da §7.2 integram a mesma defesa.

## Múltiplos golpes

Rajada é Modificação Menor de 1 Espaço: acrescenta +1DP técnico antes da Intensidade e reduções por arma ou resistência e divide o total final entre até três golpes, com pelo menos um dado por golpe. Para cada ataque, declarar alvos e distribuição antes das rolagens; cada golpe tem seu ataque, defesa e crítico. O dano normal de arma/golpe é somado uma única vez ao total dividido; modificadores fixos são distribuídos sem duplicação. Bônus externos e condições entram uma vez por uso, em um golpe previamente escolhido. Aplicar condição em todos exige Modificação Excepcional e validação; não agrava condição gratuitamente. Efeitos limitados a uma vez por turno continuam limitados a uma vez por turno.

## Duração

Registrar duração e encerramento. Instantânea resolve uma vez; duração não repete gratuitamente o resultado. Sustentada permanece com PI Reservado ou manutenção indicada. Concentrada pode terminar depois de dano. Condições longas permitem nova resistência ao final de cada turno.

## Formas de pagamento de PI

| Forma | Regra do livro |
| --- | --- |
| Consumo | Descontar PI antes de resolver; falha não devolve o custo. |
| Reserva | Comprometer PI enquanto o efeito permanece, reduzindo a capacidade livre. |
| Consumo contínuo | Repetir o gasto no intervalo registrado quando a execução produz novos resultados. |

Reserva é adequada a efeitos mantidos como armadura, sentidos ou forma. Ataques repetidos, restauração de PV e renovação de Barreira produzem novos resultados e normalmente consomem PI em cada execução. A manutenção não compra o pagamento das Técnicas utilizadas por ela. PI livre não fica negativo. Se a manutenção não puder ser paga, ocorre o encerramento registrado. Conversão/recuperação respeitam PI Disponível Máximo. Mudar Intensidade de efeito reservado exige encerrar e reativar; isso não reinicia PV perdidos nem ações já usadas. Liberar Reserva devolve o comprometimento à disponibilidade; não é recuperação de PI consumido.

O exemplo do livro (12 PI livres, reserva de 2 e consumo de 4) ilustra que liberação e consumo são operações distintas; não constitui uma regra adicional de recuperação.

## Mapeamento de produto e limites

- PENPOT-134–138 indicam os campos de duração/encerramento, recurso/quantidade/momento de pagamento, recarga, gatilho e momento/frequência. A recarga tem valores de cadastro Sem recarga, 1/2/3 turnos ou Uma vez por Cena; não é duração nem custo. A interpretação de recarga no jogo permanece conforme a nota Penpot e o livro aplicável.
- PENPOT-135 explicita que criar/editar não paga PI. PENPOT-086 e PENPOT-101 reforçam que consultar uma Técnica não paga nem altera o registro. Não especificam por si só um fluxo completo de execução em sessão.
- Candidatos de classificação: campos da Técnica como `STRUCTURED_DATA`; uso, saldo, reserva, reações e recarga como `SESSION_STATE`; a disponibilidade de gasto pode exigir `VALIDATION` se um RQ futuro fechar seu contexto. Nenhum cálculo de reação ou processamento de combate é aprovado por este mapa.
- Não derivar bônus/custos do texto narrativo, não criar cadeias automáticas de gatilhos e não usar a tela de cadastro/consulta para aplicar o efeito.

## Rastreabilidade

- Livro: BOOK-034; §4.12, pp. 74–76.
- Penpot: PENPOT-084, PENPOT-086, PENPOT-101, PENPOT-134–138. IDs `RQ-040`/`RQ-043` citados dentro das threads são identificadores externos do Penpot, não RQs deste repositório.
- SPEC: [SPEC-011](../spec/SPEC-011.md). Regras e automação futuras exigem SPEC/RQ de execução de Técnicas e escopo de sessão fechado.

## Evidência e limites

Texto integral das páginas 74–76 conferido e renderização visual revisada: p. 74 (transição da Intensidade para §4.12) e pp. 75–76 (reações, Rajada, duração e tabela de pagamentos). Não foi validada a execução mecânica de todos os casos da §7.2 nem de todas as condições referidas.
