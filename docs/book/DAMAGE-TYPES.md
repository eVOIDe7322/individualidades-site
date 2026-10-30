# Tipos de Dano, resistência e RD (§7.12)

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §7.12, pp. 125–126. Leitura textual e conferência visual da ordem de aplicação, exemplos percentuais e lista de tipos. Comentários Penpot pertinentes foram lidos no MCP na página `04 — Experiments` (`ebd0af5f-910d-80f4-8008-d45c69a7c160`), threads 164–169; a thread resolvida 27 é evidência histórica do campo removido.

## Resistência, RD e barreiras

- Resistência reduz pela metade o dano correspondente; depois aplica-se RD.
- A mesma RD não se soma consigo mesma. Fontes diferentes só se somam quando uma regra expressa permite, como escudo e Bloqueio.
- A RD do Arquétipo Reforço soma-se à RD aplicável de equipamento ou Bloqueio. Entre Reforços ativos/passivos, usa-se somente o maior. Essa exceção não altera o acúmulo das demais proteções.
- Barreira intercepta o dano com seus próprios PV. O excesso passa ao protegido, sem aplicar a mesma RD duas vezes.
- Consultar §§4.8, 4.13 e 7.2 para fontes, efeitos e condições específicas. Esta síntese não generaliza acúmulo além do texto expresso.

## Aumentos percentuais de dano

- Quando benefícios diferentes aumentam/multiplicam percentualmente o dano total do mesmo ataque, some os aumentos percentuais e aplique o total uma vez sobre o mesmo dano de referência, respeitando ativação e acúmulo próprios de cada benefício.
- Multiplicador ×2 equivale a +100%; ×1,25 equivale a +25%.
- Exemplos do livro: ×2 + ×2 = ×3; ×2 + ×1,25 = ×2,25; dois ×2 mais 25% = ×3,25, portanto 20 de dano vira 65.
- Ordem expressa: calcule o dano da arma/Técnica conforme sua regra e aplique o crítico; depois o aumento percentual combinado. Intensidade e multiplicador crítico mantêm seus cálculos próprios e não entram nessa soma. O acréscimo por falhar em Previsão vem depois e antes de resistência e RD.
- Não derivar regras de arredondamento, teto/piso ou interação de efeitos além dos exemplos/textos citados; consultar as respectivas fontes quando um RQ exigir o caso.

## Tipos listados

| Tipo | Descrição do livro | Regra explícita nesta seção |
| --- | --- | --- |
| Ácido | Substâncias corrosivas. | Sem exceção específica nesta descrição. |
| Corte | Armas afiadas e garras. | Sem exceção específica nesta descrição. |
| Eletricidade | Descargas elétricas. | Sem exceção específica nesta descrição. |
| Energia | Manifestações de energia, como ondas de choque ou variações térmicas. | Sem exceção específica nesta descrição. |
| Interno | Dano dentro do corpo. | Não permite resistência ou redução. |
| Fogo | Calor e chamas. | Sem exceção específica nesta descrição. |
| Frio | Baixas temperaturas. | Sem exceção específica nesta descrição. |
| Contusão | Impactos, explosões, quedas e ataques sônicos. | Sem exceção específica nesta descrição. |
| Mental | Efeitos que atingem a mente. | Sem exceção específica nesta descrição. |
| Necrótico | Necrose. | Sem exceção específica nesta descrição. |
| Perfuração | Pontas, projéteis e mordidas. | Sem exceção específica nesta descrição. |
| Veneno | Toxinas naturais ou produzidas. | Sem exceção específica nesta descrição. |
| Verdadeiro | — | Ignora resistência e redução. |

As descrições são as fornecidas pelo livro. Elas não definem parsing de texto livre, catálogo fechado de entradas ou imunidade implícita.

## Especificação visual e comportamental Penpot

- **PENPOT-164 / RQ-044 RD-01:** tabela repetível abaixo de Condições; cada linha registra tipo/contexto, RD específica, resistência e imunidade. As três linhas vazias são exemplos, não limite nem proteção ativa. Respeitar origem, condições e acúmulo; não interpretar descrições automaticamente.
- **PENPOT-165 / RD-02:** RD manual, não negativa, valor inicial 0 e válida somente para o tipo/contexto da linha. RD de Bloqueio continua condicional à Reação; barreira com PV próprios é registro distinto.
- **PENPOT-166 / RD-03:** toggle independente de resistência, desligado por padrão. Ativado, registra resistência correspondente; essa resistência reduz o dano correspondente à metade e depois se aplica RD conforme §7.12. Não é bônus de teste de resistência; respeitar gatilho/duração da origem.
- **PENPOT-167 / RD-04:** toggle independente de imunidade, desligado por padrão; vale somente para tipo/contexto e condições da origem. Não é imunidade global. Resistência e imunidade não aplicam duas reduções sobre dano já anulado.
- **PENPOT-168 / RD-05:** adicionar linha vazia preservando as existentes; tipo/contexto e RD editáveis; toggles iniciam desligados; o protótipo estático não cria dados reais.
- **PENPOT-169 / RD-06:** reutilizar o componente nas duas colunas; controles de toggle acessíveis por teclado, com nome acessível pelo tipo e propriedade e anúncio de estado. Nenhuma proteção fica ativa na amostra.
- **PENPOT-027** (thread 27, resolvida; RQ-043 BONUS-07) registra a retirada do antigo campo único de RD e foi substituída pela tabela contextual da RQ-044. Preservada como histórico; não reintroduzir o campo.

## Classificação, automação e limites

- Linhas de defesa/dano são `STRUCTURED_DATA`: tipo/contexto e valor são editáveis; resistência/imunidade são estados independentes por linha, com origem, gatilho e duração a respeitar.
- Os comentários estabelecem o significado dos toggles e a semântica mecânica da resistência. Não especificam um fluxo genérico de receber dano, escolher todas as proteções ativas e calcular PV resultantes. O escopo de resolvedor de dano permanece por definir; não foi criado cálculo executável nem requisito de calculadora nesta SPEC.
- A tabela não implica enum fechada: o tipo/contexto é editável e textos descritivos não são interpretados automaticamente.
- A implementação futura deve relacionar cada registro à fonte/contexto apropriado, manter toggles independentes por linha e aplicar apenas acúmulos expressos. O registro de barreira não pode ser confundido com RD simples.
- Dependências: §§1.1, 4.8, 4.13, 7.2, 7.6, 7.11, 7.16 e 7.17; PENPOT-164–169; UX-005; CALC-001/002. Sem resolver essas fontes não se deve generalizar um cálculo de dano.
