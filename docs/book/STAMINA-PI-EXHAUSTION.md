# Estamina, PI e Exaustão (§7.10)

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §7.10, pp. 122–124. Leitura textual e conferência visual das regras de Estamina, uso de PI, Conversão Corporal, descansos e recuperação. Este documento mapeia regras e evidências de design sem implementar um gestor de combate/recursos.

## Papéis dos recursos

- Estamina (PE) paga esforço físico; PI paga manifestações da Individualidade.
- Recuperar PE não gera PI automaticamente.
- Fonte, Reserva e Conversão Corporal são detalhadas em §4.5; Intensidade e pagamentos, em §§4.11–4.12. Esta seção deve ser lida junto dessas regras ao especificar uso de Técnicas/manifestações.

## Estamina e Exaustão

- Com 0 PE, o personagem fica Exausto; com −10 PE ou menos, fica Inconsciente.
- Esforços físicos podem levar PE abaixo de zero conforme suas próprias regras. Conversão Corporal exige PE positivos e disponíveis.
- Quando PE retorna a valor positivo, encerra-se a Exaustão causada somente pela falta desse recurso. Exaustão ou Inconsciência de outras fontes seguem as próprias regras.

## Usar PI e Conversão Corporal

- Declare manifestação e Intensidade, pague o custo registrado e resolva. PI livre não fica negativo; falha não devolve o gasto.
- Com 0 PI ainda é possível agir normalmente, usar características naturais e Manifestações Triviais sem efeito mecânico relevante. O livro não concede ataques ou cura de Técnica gratuitos.
- PI Máximo é calculado na criação conforme §4.5. PI Reservado mantém energia comprometida; PI Disponível Máximo representa capacidade livre. Encerrar um efeito libera somente pontos comprometidos; não restaura PI consumido.
- Conversão Corporal é Ação Livre, uma vez por rodada: gasta 1 PE positivo e disponível para recuperar PI conforme a taxa registrada em §4.5 (padrão: 1 PI). D1 indica ausência de conversão. Não requer teste. O limite é individual; respeite capacidade livre e perca o excesso. Fonte ausente não impede a substituição corporal.

## Descansos e recuperação

| Regra | Descanso Curto | Descanso Longo |
| --- | --- | --- |
| Duração/condição | 4 horas sem esforço intenso. | 8 horas de repouso. |
| Estamina | Recupera 50% da Estamina máxima, arredondando para baixo; somente uma vez entre Descansos Longos. | Recupera toda a Estamina. |
| PV | Não recupera PV por si só. | Recupera 50% dos PV máximos, arredondando para baixo, até o máximo da ficha. |
| PI | Recuperação segue a Fonte/opção de Recuperação registrada; não é geral ou automática por apenas descansar. | Recuperação segue a Fonte/opção de Recuperação registrada; não é geral ou automática por apenas descansar. |

- O exemplo do livro para PV: com 40 PV máximos e 8 atuais, Descanso Longo recupera 20, resultando em 28 PV.
- Ferimentos continuam sujeitos ao tratamento e prazo de §7.8; descanso não os remove por si só.
- PI permanece armazenado durante descansos. Com Fonte disponível, siga uma opção de Recuperação registrada em §4.5: Extremamente Lenta, Lenta, Normal, Rápida ou Condicional. Na Condicional, cumpra condição, tempo e consumo registrados. Sem Fonte, não se recupera PI por ela, mas o PI atual e o máximo são conservados.
- Recupere até PI Disponível Máximo. Porcentagens são arredondadas para baixo; quando há recuperação devida, recupere no mínimo 1 PI. Fontes múltiplas usam a melhor regra válida, sem somar taxas. Descansos não apagam energia existente.

## Relação com Penpot e cálculos

- [PENPOT-006](../PENPOT_NOTES.md#penpot-006) indica PE atual editável durante o jogo e máximo de PE baseado em §2.3, com ajustes válidos. [PENPOT-026](../PENPOT_NOTES.md#penpot-026) define ajuste manual adicional ao máximo, sem alterar o gasto atual. `CALC-102` permanece `DESIGN_INDICATED / NOT_IMPLEMENTATION_READY`.
- [PENPOT-007](../PENPOT_NOTES.md#penpot-007) indica PI Máximo bruto definido manualmente com o Mestre menos PI Reservado para exibir PI Disponível Máximo; PI atual é saldo livre compartilhado com Técnicas; PI temporário é separado. Não calcular bruto por Qualidades/Defeitos nem subtrair reserva duas vezes. `CALC-103` permanece `DESIGN_INDICATED / NOT_IMPLEMENTATION_READY`.
- [PENPOT-040](../PENPOT_NOTES.md#penpot-040) registra condição, ação, intervalo e quantidade de recuperação de PI para consulta, e declara que o design não executa recuperação nem presume restauração total por descanso.
- [PENPOT-041](../PENPOT_NOTES.md#penpot-041) registra taxa PE→PI e exige pagamento real de PE respeitando capacidade livre após reserva; não define conversão universal PI→PE.
- As notas sustentam campos/saldos e os cálculos citados, mas não aprovam execução automática de pagamentos, conversão, rolagens, descansos, limiar de inconsciência, condições ou recuperação por Fonte. O registro da opção de recuperação é consultável; sua execução segue a regra e a condição acordadas, não o mero nome da Fonte.
- Referências transversais: CALC-001/002, §§2.3, 4.5, 4.11, 4.12, 7.2, 7.8 e 10.1. Fórmulas de máximo e automação devem continuar limitadas ao escopo explicitamente indicado pelo design/especificação.

## Classificação e pendências de especificação

- Saldos atuais, gasto, reserva, temporários, descansos, condições e recuperação: `SESSION_STATE` ou dados estruturados consultáveis, conforme o campo; a classificação não decide o schema.
- Cálculos de máximos indicados pelo Penpot: `AUTOMATIC_CALCULATION` como candidatos de design, ainda não prontos para implementação; consultar CALC-102/103 para seus contratos e decisões pendentes.
- Conversão e recuperação registradas: `STRUCTURED_DATA`/`SESSION_STATE`; a nota visual pede registro e consulta, não execução da ação.
- A interface, os limites de edição de saldos, consumo concorrente, momento de atualização, duração/expiração de PI temporário e comportamento em falha devem ser fechados em SPEC/RQ antes da implementação. Esta seção não cria regras de produto para esses pontos.
