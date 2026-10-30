# Modificações — mapeamento do livro

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Status: leitura textual e conferência visual de PDF pp. 68–71, §4.9. Fonte/hash da edição em [SOURCES](../SOURCES.md). Este documento mapeia a construção da Técnica, não a resolução automática dos efeitos em jogo.

## Orçamento de Espaços

Modificações personalizam o Arquétipo. Custos brutos por classe:

| Classe | Custo bruto |
| --- | ---: |
| Menor | 1 Espaço |
| Maior | 2 Espaços |
| Excepcional | 3 Espaços |

Capacidade-base é igual ao Grau da Técnica, G1–G5 (1–5 Espaços; ver [TECHNIQUES](TECHNIQUES.md)). Limitações reais e Aprimoramentos específicos podem acrescentar capacidade conforme suas seções; Qualidade diretamente compatível pode reduzir custo de uma Modificação conforme [BASE](BASE.md). Espaços pertencem à construção e não são gastos em sessão. Sobras não se convertem em dados, PI ou PT.

Para as saídas explicitamente indicadas no Penpot:

```text
custo bruto = classe (Menor 1, Maior 2, Excepcional 3)
custo final = max(0, bruto − desconto válido de Qualidade)
ocupados = soma dos custos finais das Modificações incluídas
livres = capacidade total − ocupados
```

Cada custo final entra uma vez; não somar bruto e final. Linhas vazias/adicionar não são registros. Desconto exige Qualidade diretamente relacionada e avaliação real; não é aplicado só por haver qualquer Qualidade. PENPOT-119 diz que formulário personalizado registra Qualidade/desconto e resultado final; PENPOT-114 define custo de catálogo como original/bruto e inclusão imediata por cartão. PENPOT-144/147, 148/150 e 151–154 orientam os totais e custos. CALC-118–121 documentam essas saídas como `DESIGN_INDICATED / NOT_IMPLEMENTATION_READY`; fórmulas e casos-limite precisam de RQ e validação própria.

Espaços livres zero é válido; negativos indicam excedente e impedem concluir/salvar a construção segundo PENPOT-095. Sobra não vira outra moeda/capacidade. Fontes adicionais de capacidade devem ter origem rastreável; não supor que requisito narrativo, Defeito da Base ou nome de Limitação gere Espaços sem regra aplicável.

## Catálogo do livro

O livro lista 24 referências: 9 Menores, 9 Maiores e 6 Excepcionais. Resumos abaixo identificam o comportamento e seus limites essenciais; cada entrada deve ser consultada integralmente nas páginas citadas antes de uso em RQ.

### Menor · 1 Espaço (p. 69)

| Modificação | Efeito resumido |
| --- | --- |
| Alcance ampliado | Dobra alcance original calculado, sem ampliar área; respeita percepção e obstáculos. |
| Precisão | +2 em ataques ou +1 na CD da Técnica, uma opção escolhida na criação e aplicada à execução inteira. |
| Empurrão pequeno | Empurra/puxa um alvo até 0,75 × atributo m (mín. 1,5 m), adicional ao efeito principal; resistência se hostil. |
| Duração curta | Um benefício de rolagem fica disponível por 1 minuto e pode beneficiar duas rolagens distintas; não acumula consigo. |
| Alvo adicional limitado | Segundo alvo diferente recebe metade da potência (mín. 1 dado ou +1 benefício), principal mantém potência integral; uma ativação. |
| Movimento breve | Percurso de 0,75 × atributo m (mín. 1,5 m) antes/depois; integra ativação, não concede ação nem crédito para tarefas. |
| Condição Fraca | Condição de pequeno impacto até fim do segundo turno do alvo; resistência ao aplicar; registrar condição/duração. |
| Reação Repetível | Responde a novos gatilhos na rodada, pagando cada uso e Reação; a partir do segundo uso reduz custo em 1 PI, respeitando pisos de Eficiência. |
| Rajada | +1DP técnico antes de Intensidade, dividido entre até 3 golpes (mín. 1 dado/golpe); mesmo/diferentes alvos; bônus externos não repetem. |

### Maior · 2 Espaços (pp. 69–70)

| Modificação | Efeito resumido |
| --- | --- |
| Potência aumentada | +2DP no efeito-base rolado antes de Intensidade e reduções por arma/resistência; não aumenta valores fixos. |
| Área | Converte efeito individual em área básica; registrar duas formas compatíveis (raio/linha/cone), escolher uma por uso; pode excluir até Proficiência criaturas; dano/resistência seguem §4.8. |
| Condição relevante | Uma condição Média ou Forte sem incapacitar/crítico automático, ou duas Fracas compatíveis; até fim do segundo turno do alvo; resistência inicial única contra conjunto. |
| Reação | Permite executar em Reação ou ação original; registrar gatilho e momento pré/pós evento; potência normal do Arquétipo; 1/rodada salvo Repetível; paga PI e Reação. |
| Ação Bônus | Permite ativar como Bônus ou ação original; inclui sacar arma/foco acessível sem metros; não concede outra ação bônus. |
| Proteção de aliado | Aplica proteção pessoal a aliado ao alcance e permite interceptar até 1,5 × atributo m, respeitando movimento, caminho e limite de uma interceptação/rodada. |
| Duração significativa | Suporte beneficia todas as rolagens de um tipo por 3 rodadas. Proteção limitada a um ataque pode valer contra ataques nesse prazo. Manter depois exige novo pagamento; não repete dano/cura/reparo. |
| Perfuração | Ignora RD igual a 3 + Proficiência por alvo afetado e uso, mesmo em rajada; não ignora resistência, Barreira ou imunidade. |
| Mobilidade adicional | +3 × atributo m ao percurso principal de Mobilidade ou Controle, antes de Intensidade; exige modalidade/caminho compatíveis. |

### Excepcional · 3 Espaços (pp. 70–71)

| Modificação | Efeito resumido |
| --- | --- |
| Condição Excepcional | Pode incapacitar, remover ações principais ou permitir críticos automáticos; exige Intensidade Extrema e resistência inicial; dura até fim do segundo turno, com nova resistência ao fim do primeiro. |
| Automática | Dispensa ação; registra até dois gatilhos alternativos, novos e independentes; ativação opcional ao ocorrer um, 1/rodada; paga PI normalmente, sem exigir Reação. |
| Grande área | Triplica dimensão original (raio/comprimento), sem ampliar alcance ao centro; seletividade depende das propriedades da Técnica. |
| Controle amplo | Agarrão remoto/manipulação forte sobre até dois alvos ao alcance, sem dividir distância; cada um resiste e pode escapar; manutenção não causa dano ou novo deslocamento grátis. |
| Ação Independente | Manifestação recebe ação registrada por rodada com potência integral do modelo equivalente; compartilhada entre ajudantes; cada resultado paga PI; não concede turno completo nem novas Reservas. |
| Versatilidade elevada | Registra três formas relacionadas de resultado e escolhe uma por ativação; cada forma tem parâmetros próprios e cabe na mesma Base; não executa três efeitos pelo preço de um. |

## Restrições transversais da seção (p. 71)

- Referências são abertas. Benefícios numéricos iguais não são comprados repetidamente nem fragmentados em nomes diferentes.
- Peso de efeito sensorial, seletividade ou forma customizada acompanha o resultado completo.
- Propriedade já incluída no Arquétipo não é cobrada de novo. Melhorias permanentes posteriores usam Aprimoramentos.
- Bônus equivalentes de Técnicas mantidas não somam consigo mesmos; duração não repete resultado instantâneo.
- Condições Fracas/relevantes duram até o fim do segundo turno do alvo; se a própria condição terminar antes, usar o período menor. Condições Excepcionais exigem Extrema e permitem resistência ao fim do primeiro turno; extensões posteriores exigem Modificação/Aprimoramento e nova resistência a cada turno. Reaplicar não acumula a mesma condição nem remove oportunidades de resistência.
- Dano + condição: em ataque, acerto causa dano e alvo pode resistir à condição; em resistência, falha causa dano e condição, sucesso causa metade e evita a condição. Condição exige Base compatível e resistência apropriada; descrição estética não basta.
- Qualidades vêm da Base e podem reduzir custo final de Modificações compatíveis; registrar custo final na ficha da Técnica.

## Penpot e limite de automatização

PENPOT-114 especifica o catálogo de 24 referências, custos brutos por classe e inclusão imediata por cartão; criar personalizada abre formulário. PENPOT-119 especifica propriedade personalizada (nome/descrição e classe), registro de Qualidade/desconto e custo final. PENPOT-095 define excedente como estado inválido e bloqueia criação; PENPOT-097 confirma revisão única de capacidade, custos finais e saldo antes de criar, sem tratar Espaços como PI. Comentários relacionados de custo e total são mapeados em CALC-118–121.

O cálculo de custo bruto e soma/subtração de capacidade está explicitamente indicado no design, mas CALC-118–121 permanecem `NOT_IMPLEMENTATION_READY`. A avaliação de relação direta da Qualidade, fonte de capacidade extra e validade de Limitação são critérios de domínio/avaliação humana, não inferência textual automática. Efeitos de execução (ataque, dano, condição, Reação, duração) não ficam autorizados a serem resolvidos automaticamente por esse formulário. Os frames seguem Review; a especificação de comportamento não equivale à aprovação visual pixel-perfect.

Fontes: livro §4.9 pp. 68–71; §4.4 pp. 57–58; [TECHNIQUES](TECHNIQUES.md); [ARCHETYPES](ARCHETYPES.md); Penpot PENPOT-095, 097, 114, 119, 124, 144, 147–154; CALC-118–121.
