# Popularidade — aprovação pública

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Status: mapeamento textual e conferência visual de §§9.1–9.3, p. 145.

Fonte primária: [Individualidades.pdf](../../references/Individualidades.pdf), §9.1, p. 145; edição/hash em [SOURCES](../SOURCES.md). Conceito BOOK-049 em [INVENTORY](INVENTORY.md). Comentário de campo Penpot: PENPOT-075 em [PENPOT_NOTES](../PENPOT_NOTES.md).

## Regra registrada

- Popularidade mede aprovação ou rejeição pública das ações dos personagens.
- Valores positivos indicam apoio; negativos indicam rejeição.
- Popularidade não representa profissão, cargo ou classificação.
- A avaliação considera contexto, informações disponíveis e público alcançado.
- Aprovação/rejeição não é medida absoluta de moralidade.

Classificação candidata para §9.1: estado/campo manual (`STRUCTURED_DATA`); significado e avaliação da situação são descritivos/contextuais (`GM_DECISION`). A seção define o conceito, não quando ou quanto o saldo muda.

## Penpot e limite entre seções

- PENPOT-075 / `EVOLUCAO-11` define Popularidade como valor manual da campanha e orienta não derivá-lo de Carisma, personalidade ou inventário sem regra explícita da campanha.
- Esse comentário não substitui o benefício explícito de Popularidade que uma campanha/Mestre possa aprovar para Traje Especializado (§8.2); ele também não especifica aplicação automática desse benefício ao campo. Registrar/alterar o valor permanece manual até requisito visual explícito.
- §§9.2–9.3 (mapeadas abaixo) definem a referência para atribuir/perder pontos e as consequências narrativas/contextuais.
- PENPOT-075 está capturado localmente como `CAPTURED / MAPPED`; estado atual/substituição da thread não foi revalidado diretamente no MCP neste lote.

## Como receber ou perder pontos — §9.2, p. 145

- Quando pelo menos dez pessoas presenciarem ou souberem de uma ação, o Mestre avalia a reação.
- `1d4 × Carisma` é uma referência para a alteração; aprovação soma, rejeição subtrai e são aplicados modificadores.
- A mesma ação pode receber reações diferentes conforme o público.
- Ações desconhecidas não alteram Popularidade automaticamente.

Classificação: registro do saldo continua manual (`STRUCTURED_DATA`); avaliação, reação pública, modificadores e alteração do saldo permanecem decisão do Mestre (`GM_DECISION`). A fórmula fornece referência para a mesa, não cálculo/atualização automática da aplicação.

### Ambiguidade de agrupamento de públicos

O texto permite reações diferentes conforme o público, mas não define como identificar/agrupar públicos distintos para o limiar de dez pessoas nem como consolidar reações positivas e negativas da mesma ação em um saldo. DECISION-054 mantém essa questão aberta somente se o produto vier a calcular ou registrar alterações por público; a resolução manual pelo Mestre segue disponível.

## Consequências da aprovação pública — §9.3, p. 145

- Apoio público pode facilitar contatos, cooperação, informações e recursos.
- Rejeição pode causar desconfiança ou oposição.
- O Mestre define as consequências conforme a situação.

Classificação: consequência narrativa/social contextual (`GM_DECISION`/`SESSION_STATE`). “Pode” indica possibilidades, não um conjunto fechado nem um benefício/penalidade obrigatório para cada valor do saldo. A seção não associa números, testes, custos ou efeitos permanentes a essas consequências.

## Automação e rastreabilidade

- §§9.1–9.3 não autorizam calcular, conceder/remover Popularidade ou aplicar consequências automaticamente. A avaliação contextual continua com o Mestre.
- Dependências próximas: §8.2; PENPOT-075; BOOK-049; DECISION-054 se houver cálculo/registro por público.
- P. 145 foi extraída e inspecionada visualmente; §9.4 começa na p. 146.
- Próxima seção: §9.4 Ponto de Sucesso.
