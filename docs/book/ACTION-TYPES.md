# Tipos de ações

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §7.3, pp. 101–112. Este documento mapeia o orçamento e as opções de turno; não implementa um motor de combate.

## Orçamento do turno

Cada turno oferece uma ação padrão, uma ação bônus autorizada e metros de movimento iguais ao deslocamento normal calculado. A ordem entre tarefas é livre dentro dos custos e condições. Ações representam tempo/atenção, não número de rolagens; vários testes podem integrar uma ação, e resolver um teste não concede outra ação.

Uma ação completa custa ação padrão + 9 m. Depois dela ainda podem ser usados ação bônus autorizada, ações livres e movimento restante. Recursos não usados expiram ao fim do turno. Só uma permissão explícita troca tipos de ação, dá ação extra ou permite ataques adicionais.

### Ação completa, Disparada e Investida

Disparada e Investida incluem no custo o percurso até deslocamento normal + 9 m; a distância percorrida não é descontada de novo. Saldo de movimento pode ser usado antes/depois; no máximo uma Disparada ou Investida por turno, inclusive por ação bônus ou ação adicional. Sem movimento extra, a ação completa permite percorrer até duas vezes o deslocamento normal no turno.

- **Disparada:** ação padrão + 9 m; percurso livre até deslocamento normal + 9 m. Obstáculos podem exigir testes, que não concedem distância extra.
- **Defesa Evasiva:** ação padrão + 9 m; ataques contra o personagem têm desvantagem até o início do próximo turno, tanto contra Defesa Passiva quanto testes de defesa com Reação. Não concede Reações.
- **Investida:** ação padrão + 9 m; avanço reto de pelo menos 6 m até deslocamento normal + 9 m e ataque corpo a corpo Luta (Técnica) com +2. Até o próximo turno, −2 em testes de defesa e Defesa Passiva. Proibida em terreno difícil. Pode atropelar como ação livre durante o percurso, conforme §7.4, mas não atacar e atropelar o mesmo alvo.

## Movimento: tarefas com custo em metros

Os custos fixos abaixo são debitados do mesmo saldo de movimento e não aumentam quando atributos/habilidades ampliam o deslocamento. Deslocamento normal e movimento concedido por efeito são fontes distintas. Testes associados não cobram uma segunda ação nem geram movimento extra.

| Tarefa | Custo/limite | Regra resumida |
| --- | --- | --- |
| Esconder-se | 9 m | Furtividade (Velocidade) contra Percepção (Inteligência) de cada observador relevante; exige forma de ocultação. Quem não percebe fica Desprevenido contra ataques do personagem; a percepção pode variar por observador. |
| Levantar-se | 4,5 m | Encerra Caído; custo sempre 4,5 m, disponível a partir do movimento considerado de pé e com outros custos já descontados. Ação padrão e bônus permanecem. |
| Deslocar-se | 1 m por metro em terreno normal | Caminhar/nadar/escalar/cavalgar usa deslocamento e custos da modalidade; em terreno difícil, cada metro percorrido custa 2 m de movimento. Percurso pode ser dividido. |
| Manipular item | 9 m por interação | Pegar/guardar objeto, abrir porta ou entregar item. Múltiplas interações somam custos; mecanismo complexo pode exigir Tecnologia e tempo específico. |
| Procurar | 4,5 m; 1/turno salvo exceção | Percepção (Inteligência) oposta à Furtividade do alvo. Vencer localiza, mas não remove barreira nem efeito que impeça visão. |
| Sacar/guardar arma | 9 m por arma | Preparar não concede ataque; troca envolve cada interação, salvo permissão. Saque Rápido permite ação livre a 0 m; arma pronta não precisa ser sacada de novo a cada turno. |
| Recarregar | 9 m salvo regra da arma | Usa munição disponível, não ataca nem excede capacidade; propriedades da arma prevalecem. |
| Saltar | 1 m por metro saltado antes dos modificadores do percurso | Distância máxima `1,5 + 1,5 × Força` m antes de bônus específicos, mantendo frações. Acrobacia só quando percurso/aterrissagem têm risco. Descontar o percurso uma vez, sem criar movimento ou exceder saldo. |

## Ação padrão

Usada para a principal intervenção: ataque, Técnica, item, manobra ou resposta preparada. Um teste próprio e um teste do alvo ainda podem compor a mesma ação. Se custo de Técnica/item não estiver indicado, o padrão é ação padrão.

- **Ataque corpo a corpo:** Luta (Técnica), proficiência se treinado e bônus aplicáveis contra defesa. Alcance normal de criaturas Pequenas/Médias é 1,5 m, modificado por arma/tamanho/habilidade. Acerto com arma aplica dados da arma + Força; desarmado, 1d4 + Força Contusão, salvo habilidade. Pode trocar dano por manobra permitida. Uma ação padrão concede um ataque salvo exceção.
- **Ataque à distância:** Luta (Técnica) contra defesa, com arma pronta/munição e alvo visível. Para alcance normal `R`: até R sem penalidade por distância; acima de R até 2R, uma desvantagem; até 4R, duas desvantagens e −2; até 8R, três e −4; até 16R, quatro e −6. As faixas dobram e acumulam desvantagens conforme §1.3. Disparo à distância com inimigo do alvo a até 1,5 m (inclusive o atacante) sofre −5 no acerto. Dano é o da arma e bônus pertinentes; não somar atributo salvo permissão expressa de Talento. Técnica usa cálculo próprio.
- **Executar Técnica:** custo indicado, ou ação padrão na ausência de indicação. Declarar Técnica, Intensidade, alvo/área e pagar PI antes de reduções; ataque usa a fórmula aplicável. Testes de resistência são próprios do efeito e não substituídos por defesas. Pagamento ocorre mesmo com falha/resistência. Alcance, duração, concentração e pagamento seguem registro e §4.12.
- **Usar item:** custo do item ou ação padrão se não houver indicação. Pegar e usar são tarefas distintas; pode exigir movimento para retirar item guardado. Teste apenas quando item/tarefa exigir.

Não rolar quando a tarefa for simples e não houver risco/oposição. Em testes, atributo indicado é o bônus; igualar CD basta e, salvo regra específica, empate oposto favorece quem iniciou a ação.

## Ação bônus, ação livre e Reação

- **Ação bônus:** uma por turno, só existe quando habilidade/Técnica/item autoriza. Escolher momento pertinente, pagar custos normalmente; não substitui ação padrão nem dispensa custo em metros sem permissão explícita.
- **Ação livre:** interações breves permitidas, possivelmente múltiplas respeitando tempo/limites. Algo não vira livre só por parecer rápido. Falar pode ser livre, mas efeito social exige custo/teste conforme regra; provocação narrada não aplica condição automaticamente.
- **Reação:** limite de §4.12; gasto fica indisponível até início da próxima rodada salvo recuperação expressa. Defesas, ações preparadas e Técnicas compartilham a reserva. Contra-ataque concedido integra a mesma Reação; testes de resistência não gastam Reação salvo indicação específica. Ataque/movimento comum não concede contra-ataque sem regra e gatilho.

## Design, classificação e rastreabilidade

- PENPOT-015/022 indicam deslocamento normal como leitura da ficha e ajuste manual correspondente; movimento extra limitado ao turno não altera a base. CALC-107 permanece `DESIGN_INDICATED / NOT_IMPLEMENTATION_READY`. Isso não aprova saldo, custos das tarefas ou sequência do turno automáticos.
- A ficha não tem comentário Penpot localizado que determine execução do catálogo de ações em sessão. Custos, ordem e ações disponíveis são candidatos `SESSION_STATE`; nomes/custos podem ser dados de referência `STRUCTURED_DATA`.
- Livro: BOOK-041; §7.3, pp. 101–112; dependências §§2.3 (deslocamento), 4.8/4.11/4.12, 7.1/7.2/7.4/7.16/7.18 e 1.3 (vantagem/desvantagem).
- Penpot: PENPOT-015/022 (deslocamento); CALC-107 (leitura design-indicated). Nenhum comentário autoriza automatizar combate completo.
- SPEC: [SPEC-011](../spec/SPEC-011.md). Qualquer RQ de sessão precisa definir estado, permissões, gatilhos, consumos e interações com seções referidas.

## Evidência e limites

Texto integral e páginas 101–112 conferidos visualmente, incluindo custos e exemplos. A p. 112 inicia §7.4; manobras não pertencem a este lote. A revisão não revalida regras referidas de dano, defesa, condições, armas, terreno ou itens.
