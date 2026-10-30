# Fonte, Reserva e PI — mapeamento do livro

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Status: leitura textual e conferência visual de PDF pp. 60–62, §4.5. Fonte/hash da edição em [SOURCES](../SOURCES.md). O registro mecânico não aprova o sistema para executar recuperação, consumo ou conversão.

## Conceitos e fronteiras

Fonte explica de onde vem a energia; Recuperação descreve como PI é reabastecido; Reserva de criação define PI Base; PI paga manifestações. Estamina (PE) representa esforço físico, é independente de PI e não determina PI Máximo. O livro orienta descrever a Fonte e a Recuperação sem atribuir “número de Acesso”.

## Fonte e Recuperação (§4.5, pp. 60–61)

| Recuperação | Com a Fonte disponível | Grau | Ajuste de Potencial na criação |
| --- | --- | --- | --- |
| Extremamente Lenta | 50% no Descanso Longo | D4 | +4 |
| Lenta | 100% no Descanso Longo | D2 | +2 |
| Normal · padrão | 50% no Curto; 100% no Longo | Padrão | 0 |
| Rápida | 100% no Curto ou Longo | Q2 | −2 |
| Condicional | Condição, quantidade, tempo e recurso consumido registrados | Q3–Q5 | −3 a −5 |

Recuperação Normal não custa Potencial. Rápida custa 2 uma única vez e seu benefício é recuperar, sem desconto adicional em Modificações. Extremamente Lenta/Lenta concedem 4/2 uma única vez. Condicional custa 3–5 conforme classificação: descrever precisamente condição, ação/tempo, quantidade e recurso consumido. Exemplo do livro: consumir carga elétrica disponível com Ação Padrão recupera 4 PI e esgota a carga. Condição sem recurso deve indicar tempo; não significa regeneração universal a cada rodada. A mesma restrição não concede Potencial novamente.

Quando a recuperação devida ocorrer, calcular porcentagens sobre PI Máximo, arredondar para baixo, recuperar no mínimo 1 PI e limitar à capacidade livre. Descanso Curto dura 4 horas e Longo 8 horas; trocar turno/cômodo ou conversa breve não cria descanso ou nova Cena. Sem Fonte, não há recuperação, mas PI armazenado continua disponível para gasto; PI Máximo não é reduzido. Fontes múltiplas precisam de mecanismos coerentes, compartilham reserva única e usam a melhor recuperação válida sem somar taxas. Componentes obrigatórios em conjunto formam uma Fonte composta.

**Penpot:** PENPOT-039 registra Fonte como entrada descritiva compartilhada com usos; nomear uma fonte não recarrega PI. PENPOT-040 mantém Recuperação consultável durante o jogo e não executa recuperação nem presume que descanso restaura tudo. Portanto, percentuais/durações/regras do livro são estruturados como referência; nenhum cronômetro, evento de descanso ou crédito de PI é inferido.

## Reserva de criação e PI (§4.5, pp. 61–62)

| Reserva | PI Base | Grau | Ajuste de Potencial na criação |
| ---: | ---: | --- | ---: |
| 0 | 4 | D2 | +2 |
| 1 | 6 | D1 | +1 |
| 2 · padrão | 8 | Padrão | 0 |
| 3 | 10 | Q1 | −1 |
| 4 | 13 | Q2 | −2 |
| 5 | 16 | Q3 | −3 |

A pessoa paga apenas o custo da Reserva escolhida; Reserva 4 custa 2 no total, não os custos anteriores somados. Retornos das Reservas 0/1 entram uma vez no Saldo. Reserva de criação não é PI Reservado de compromisso ativo.

O livro descreve:

```text
PI Máximo = PI Base + bônus do Saldo (máximo +5) + Expansões de Reserva + modificadores expressos
PI Disponível Máximo = PI Máximo − PI Reservado
PI atual = energia livre para gastar; compromissos mantidos ficam em PI Reservado
```

Exemplo da p. 62: Reserva 4 fornece 13 PI Base; com 5 Potencial inicial, 2 gastos na Reserva e sem outras escolhas, saldo 3 eleva PI Máximo a 16. PI persiste entre Cenas e descansos até gasto ou alteração por regra.

**Limite de automação aprovado no design:** PENPOT-036 define PI Máximo bruto como entrada manual acordada com o Mestre e proíbe derivá-lo automaticamente de Potencial/Qualidades/Defeitos; PENPOT-080 faz o campo de Técnicas refletir esse mesmo valor. PENPOT-007 mostra máximo disponível como máximo bruto menos PI reservado. PENPOT-079 identifica PI Reservado como compromisso indisponível e esclarece que o saldo já livre não deve subtrair a reserva novamente. Assim, os campos/saídas que o design indica são: PI Máximo bruto manual; máximo disponível = bruto − reservado; PI atual como saldo livre compartilhado; PI temporário separado (PENPOT-007). A fórmula global do livro fica registrada como regra de referência, mas não sobrescreve o valor bruto manual, nem autoriza automatizar gastos/recuperações.

## Conversão Corporal (§4.5, p. 62)

Uma vez por rodada, como Ação Livre e sem teste, o personagem paga 1 PE positivo e disponível para receber PI conforme a opção escolhida na criação. Padrão não custa Potencial; contar o ajuste da opção uma vez no saldo.

| Grau | Conversão | Ajuste de Potencial na criação |
| --- | --- | ---: |
| D1 | 0 PI; sem conversão | +1 |
| Padrão | 1 PE → 1 PI | 0 |
| Q1 | 1 PE → 2 PI | −1 |
| Q2 | 1 PE → 3 PI | −2 |
| Q3 | 1 PE → 4 PI | −3 |
| Q4 | 1 PE → 5 PI | −4 |
| Q5 | 1 PE → 6 PI | −5 |

Limite é por personagem, mesmo com várias Fontes. Conversão substitui o combustível normal e não exige que ele esteja disponível. Respeitar capacidade livre após PI Reservado e perder excesso; não há conversão universal PI→PE nem penalidade adicional automática. Exige pagamento real de PE; dispensa ou recurso declarado ilimitado não gera conversão. Consequências específicas de esforço pertencem aos Defeitos; descanso/exaustão remetem à §7.10.

**Penpot:** PENPOT-041 descreve uma taxa registrada de PE pagos para PI recebidos e reforça pagamento real, capacidade livre e ausência de conversão universal inversa. É um registro da taxa; não basta para criar um botão de transação, reduzir PE/creditar PI ou iniciar rastreamento de rodada. O fluxo de atualização manual de gasto/recuperação do PI atual aparece em PENPOT-078.

## Classificação e rastreabilidade

| Conceito | Tipo | Classificação candidata | Fonte/nota de produto |
| --- | --- | --- | --- |
| Fonte | Descrição/relação | STRUCTURED_DATA / DISPLAY_ONLY | §4.5 pp. 60–61; PENPOT-039. Não recarrega por ser nomeada. |
| Recuperação | Regra/taxa/condição | STRUCTURED_DATA / DISPLAY_ONLY | §4.5 pp. 60–61; PENPOT-040. Consulta manual, sem execução. |
| Reserva de criação / PI Base | Enum/valor | STRUCTURED_DATA | §4.5 pp. 61–62. Ajuste de Potencial conta uma vez. |
| PI Máximo bruto | Valor | Entrada manual | PENPOT-036/080. Não calcular da fórmula de Potencial. |
| PI Reservado / máximo disponível | Valor/compromisso/resultado | AUTOMATIC_CALCULATION apenas para disponível | §4.5 p. 61; PENPOT-007/079. Não subtrair reserva duas vezes do PI livre. |
| PI atual e temporário | Saldos distintos | Manual/estruturado | PENPOT-007/078; consultar texto original para evitar misturar. |
| Conversão Corporal | Regra/taxa/ação de sessão | STRUCTURED_DATA; execução não aprovada | §4.5 p. 62; PENPOT-041. Exige PE pago e capacidade livre. |

Este lote não define tabelas de banco nem motor de recursos. Persistência de PI temporário/atual, commits simultâneos, recuperação de sessão e histórico ficam para SPECs/RQs correspondentes; recuperação durante jogo e conversão permanecem operações manuais até requisito explícito.
