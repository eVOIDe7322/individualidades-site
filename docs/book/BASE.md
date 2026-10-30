# Construindo a Base — mapeamento do livro

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Status: leitura textual e conferência visual de PDF pp. 56–59, §4.4. Fonte/edição/hash em [SOURCES](../SOURCES.md). Este mapa registra as regras, mas não aprova schema nem implementação.

## Conceito e fronteiras

A Base descreve o que a Individualidade consegue fazer por natureza e reúne Conceito, Limites Fundamentais, Qualidades e Defeitos. Primeiro se descreve a ideia; depois se classificam as propriedades e se registra mecânica. Transformação pode ter custo em PE definido na criação com o Mestre para cada mudança, inclusive retorno à forma original; registrar 0 PE se não houver gasto. Esse esforço é separado do PI que possa ativar, manter ou usar a forma. Ser Transformação não impõe gasto de PE.

Após criada, a Base permanece fixa. Treinamentos, PT, Técnicas, Passivas e Aprimoramentos desenvolvem aplicações existentes; não acrescentam propriedades estruturais, removem fronteiras conceituais nem reduzem o Grau original dos Defeitos. Alterações excepcionais são remetidas ao Livro do Mestre, não disponível neste workspace ([DECISION-033](../OPEN_DECISIONS.md)).

| Pergunta sobre a propriedade | Classificação do livro |
| --- | --- |
| Está fora do conceito | Não precisa ser registrada. |
| Delimita uma capacidade central | Limite Fundamental. |
| Prejudica uma capacidade que existe | Defeito. |
| A capacidade simplesmente não é excepcional | Ausência de Qualidade. |

Limites Fundamentais não têm Grau, custo ou retorno em Potencial. Não se deve registrar como Limite tudo que apenas está fora do conceito. Uma mesma característica não concede vantagens em vários subsistemas. A classificação é contextual: o livro pede Conceito, fronteiras e efeitos concretos, não uma taxonomia livre de bônus.

## Qualidades

Qualidade é vantagem estrutural identificável. Grau alto pode existir desde nível 1 como potencial, ainda que aplicações sofisticadas precisem ser aprendidas. O critério deve nomear propriedade; “muito poderosa” não basta.

| Grau | Critério resumido | Custo em Potencial |
| --- | --- | ---: |
| Q1 · Pequena | Vantagem perceptível, estreita e pouco decisiva. | 1 |
| Q2 · Relevante | Benefício importante em situações recorrentes. | 2 |
| Q3 · Forte | Propriedade marcante em várias aplicações relacionadas. | 3 |
| Q4 · Muito Forte | Vantagem muito forte, abrangente ou confiável. | 4 |
| Q5 · Definidora | Propriedade central da excepcionalidade do poder. | 5 |

Exemplos abertos do livro: precisão, alcance natural, seletividade, tolerância, sentidos, anatomia funcional, versatilidade de uma função, manipulação delicada e criação durável. A aplicação favorecida deve corresponder à amplitude/confiabilidade do Grau; Q1 estreita não se estende automaticamente a todos os usos de Q4.

### Relação entre Qualidade e Modificação de Técnica

Uma Qualidade registrada na Base pode reduzir o custo em Espaços de uma Modificação diretamente relacionada numa Técnica compatível. A Qualidade já foi paga com Potencial; não se compra novamente.

| Qualidade relacionada | Desconto em uma Modificação |
| --- | ---: |
| Q1 ou Q2 | 1 Espaço |
| Q3 ou Q4 | 2 Espaços |
| Q5 | 3 Espaços |

Desconto não utilizado não é transferido. O livro esclarece que Qualidades não pagam Ativação Automática ou Ação Independente, não geram ações/PI nem recompensa duplicada por benefício energético já precificado. Limites e Defeitos não liberam Espaços porque sua função já foi considerada na Base. Exemplo: Q3 diretamente relacionada pode reduzir uma Modificação Maior de 2 Espaços a 0, mas não dispensa aprender a Técnica, pagar PI ou cumprir requisitos.

## Defeitos

Defeito precisa prejudicar decisões ou funcionamento de forma razoável durante a campanha. Registrar gatilho e consequência concreta. Exemplos não exaustivos: dor, dano corporal, instabilidade, interferência ambiental, preparação, condição emocional e recursos consumidos. Detalhe estético ou dificuldade artificial não concede Potencial.

| Grau | Prejuízo real | Potencial concedido |
| --- | --- | ---: |
| D1 · Incômodo | Exige cuidado ou causa inconveniente perceptível. | 1 |
| D2 · Restritivo | Restringe escolha importante e recorrente. | 2 |
| D3 · Comprometedor | Compromete desempenho ou exige preparação relevante. | 3 |
| D4 · Severo | Impede capacidade central ou expõe a grande risco. | 4 |
| D5 · Crítico | Pode inviabilizar uso ou causar consequência crítica. | 5 |

Separar dois Defeitos somente se puderem prejudicar independentemente. Uma cadeia causal (ex.: aquecimento, dor e falha por superaquecimento) normalmente é um Defeito com estágios. Qualidade que cancela integralmente uma fraqueza impede que ela conceda Potencial. O Grau original não é reduzido por desenvolvimento posterior.

## Potencial e saldo na criação

Potencial é orçamento da criação, distinto de PI e PT. O livro define saldo mínimo zero:

```text
saldo = 5 + soma(Potencial de Defeitos) − todos os gastos da criação
```

Gastos incluem Qualidades e escolhas iniciais de Reserva, Recuperação e Conversão Corporal. Contar cada custo uma vez. Cada ponto restante acrescenta +1 PI Máximo, até +5 PI. Combinações muito fortes podem elevar o Grau das próprias Qualidades.

**Limite de automação/design:** apesar da relação numérica explícita no livro, PENPOT-036 manda tratar o PI máximo bruto como entrada manual acordada com o Mestre e proíbe derivá-lo automaticamente de Potencial, Qualidades ou Defeitos. PENPOT-046/047 especificam os módulos de Qualidades e Defeitos; PENPOT-048/049 dizem que criar módulos os acrescenta sem substituir os existentes. Portanto, a fórmula acima é regra do domínio para entendimento/auditoria de criação; não é autorização para o app calcular ou sobrescrever PI Máximo. O eventual cálculo do saldo de Potencial ainda precisa de decisão/especificação para persistência e automação.

## Rastreabilidade, classificação e pendências

| Conceito | Tipo | Classificação candidata | Fonte | Observação |
| --- | --- | --- | --- | --- |
| Base/Conceito | Composto/texto | STRUCTURED_DATA | §4.4, pp. 56–57; PENPOT-037 | Texto de capacidade natural; sem converter prosa em bônus. |
| Limite Fundamental | Regra/descrição | STRUCTURED_DATA / DISPLAY_ONLY | §4.4, p. 57 | Sem Grau, custo ou retorno em Potencial. |
| Qualidade | Registro/catálogo | STRUCTURED_DATA | §4.4, pp. 57–58; PENPOT-046/048 | Nome, Grau, vantagem natural, aplicações favorecidas. |
| Defeito | Registro/regra | STRUCTURED_DATA | §4.4, p. 59; PENPOT-047/049 | Nome, Grau, gatilho, consequência; aplicação pelo jogador/contexto. |
| Custo em PE por mudança de forma | Valor/estado | STRUCTURED_DATA | §4.4, p. 56 | Definido com Mestre; independente de custos PI; não assume custo universal. |
| Potencial/saldo | Recurso de criação/cálculo | VALIDATION; AUTOMATIC_CALCULATION não aprovada | §4.4, p. 59; PENPOT-036 | Regra do livro identificada; app não recalcula PI Máximo. |
| Desconto de Qualidade em Modificação | Regra/cálculo contextual | VALIDATION / possível cálculo localizado | §4.4, p. 58; PENPOT-046 e comentários de Modificações | Exige relação direta; catálogo/decisão de compatibilidade não inferidos. |

Itens a validar em uma SPEC/RQ futura: como registrar conceito e versões da Base sem permitir edição estrutural comum; classificação/aprovação de Qualidades/Defeitos; persistência do Potencial/saldo; compatibilidade direta Qualidade–Modificação; interação entre Base fixa, snapshot da ficha e conteúdo oficial. O Livro do Mestre está ausente; regras excepcionais citadas não podem ser preenchidas por inferência.
