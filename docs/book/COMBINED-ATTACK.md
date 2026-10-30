# Ataque em Conjunto (§7.11)

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §7.11, pp. 124–125. Leitura textual e conferência visual da regra e do exemplo. A seção descreve uma manobra de combate; este mapa não implementa sua execução.

## Participantes e preparação

- Dois ou mais personagens podem combinar ataques contra o mesmo alvo; qualquer personagem pode participar, sem treinamento específico.
- A combinação deve ser anunciada antes de reservar ações.
- No próprio turno, cada participante reserva uma ação padrão daquela rodada para a manobra. Pode mantê-la reservada após o fim do próprio turno.
- Movimento, ação bônus e Reações seguem as regras normais.

## Execução

- A combinação é executada no turno do último participante na ordem de Iniciativa.
- Cada participante gasta a ação padrão reservada, paga os custos normais do próprio ataque e testa contra a defesa do alvo.
- Alcance e demais requisitos são conferidos no momento da execução.
- Resolva todos os ataques e defesas antes de calcular dano.
- Se a combinação não puder ocorrer, as ações reservadas expiram ao fim da rodada.

## Resultado

**Sucesso completo — todos acertam:**

- Acrescente 2d6 ao dano de um dos ataques, escolhido antes das rolagens. O bônus usa um tipo de dano daquele ataque, é aplicado após Intensidade e crítico, e sofre resistência/RD normalmente. É um único bônus para o grupo.
- Cada participante também recebe +2 para uma rolagem de d20 até o fim do próprio próximo turno. O bônus deve ser declarado antes da rolagem e não se acumula consigo mesmo.

**Falha — ao menos um participante erra:**

- Ataques que acertaram causam dano normal, sem os benefícios conjuntos.
- O alvo pode gastar uma Reação para fazer um único ataque contra um participante que errou. Respeite alcance, custos e requisitos e resolva a defesa normalmente.
- Falhar não concede acerto automático nem Reação adicional.

O exemplo de pp. 124–125 confirma que, com aliados nas Iniciativas 18 e 10, o primeiro reserva a ação e o segundo executa no turno dele; em sucesso completo, apenas o ataque escolhido recebe 2d6 e ambos recebem +2 para uma rolagem posterior.

## Classificação, dependências e limites

- Conceito BOOK-068: manobra/estado de combate, candidato `SESSION_STATE`.
- A ordem de Iniciativa, reserva/expiração de ações, custos, rolagens, defesas, dano e Reações são estado e resolução de sessão. Não há comentário Penpot identificado para execução de Ataque em Conjunto; nenhum fluxo automatizado ou motor de combate foi aprovado.
- Dependências: §§1.1, 4.11, 7.1–7.4, 7.6, 7.12 e regras de Reação aplicáveis.
- A expressão “se a combinação não puder ocorrer” não enumera casos; o livro não define ferramenta/critério computável de elegibilidade. O Mestre avalia requisitos contextuais. Não inferir reembolso ou consumo de recursos numa combinação abortada além da regra expressa de expiração das ações reservadas.
- Nenhuma decisão de produto é necessária enquanto a ficha não executar combate. Se um futuro RQ propuser tal automação, explicitar os casos de impossibilidade e tratamento de custos como `DECISION-REQUIRED` antes da implementação.
