# Manobras

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §7.4, pp. 112–116. Manobras controlam posição/estado e substituem dano ou usam uma resolução própria. Este mapa não implementa ações de combate.

## Regra comum

Agarrar, Derrubar, Desarmar e Empurrar substituem o dano de um ataque corpo a corpo. Teste Luta (Técnica), Proficiência se treinado e bônus aplicáveis contra a defesa do alvo; ao acertar, aplique o efeito no lugar do dano normal. Não podem ser feitas com ataques à distância. RD/resistência podem reduzir dano, mas não impedem por si sós o efeito da manobra. Atropelar, Fintar e Preparar usam as resoluções específicas abaixo.

## Manobras que substituem ataque

| Manobra | Custo e resolução | Efeito/limites |
| --- | --- | --- |
| Agarrar | Substitui ataque corpo a corpo desarmado; Luta contra defesa. Para escapar, alvo gasta ação padrão e faz Atletismo (Força) contra Atletismo do agarrador; precisa superar, empate mantém o agarrão. | Acerto segura com uma mão; alvo fica Desprevenido e Imóvel, sofre −2 nos ataques e recebe condição Agarrado (§10.1). Manter não dá ataques/ações extras. Arrastar custa 2 m por metro mais terreno. Pode atacar com mão livre ou soltar como ação livre. Para causar dano segurando, ataque e vença Atletismo oposto; causa Contusão do golpe desarmado. Disparos contra envolvidos têm 50% de chance de atingir criatura errada. |
| Derrubar | Substitui ataque corpo a corpo; Luta contra defesa. | Acerto deixa Caído. Aplica condição, incluindo −5 ataques corpo a corpo, −5 defesas contra ataques corpo a corpo e deslocamento 1,5 m; levantar exige 4,5 m (§7.3). Caído recebe +5 nas defesas contra ataques à distância. |
| Desarmar | Substitui ataque corpo a corpo; Luta contra defesa. | Escolhe item segurado; acerto derruba a 1,5 m. Crítico arremessa a distância em metros igual à Força. Recuperar requer alcançar e manipular; o objeto não é destruído. |
| Empurrar | Substitui ataque corpo a corpo; Luta contra defesa. | Acerto desloca 1,5 m, sem dano normal. Consequências ambientais aplicam regras próprias; percurso usa Movimento Forçado e não pode aumentar além da distância indicada. |

## Movimento Forçado

Empurrar, puxar ou arremessar desloca pela distância/direção permitidas sem gastar movimento do alvo nem depender do saldo dele. Terreno difícil não reduz a distância por si só; obstáculos físicos interrompem salvo efeito que os atravesse/destrua. Colisão não causa dano adicional automaticamente e percurso impedido não vira dano. Se houver queda, usar altura vertical efetivamente caída sem contar duas vezes impacto já incluído. Não há segundo teste universal contra deslocamento; usar defesa/resistência indicada. Imóvel impede movimento voluntário, mas não dá imunidade a empurrão/puxão; fixação física pode impedir o percurso conforme a situação.

## Outras resoluções

- **Atropelar:** ação padrão durante movimento ou ação livre durante Investida; Atletismo (Força) contra Atletismo do alvo se resistir. Alvo pode permitir passagem. Se resistir e o personagem vencer, inclusive empate, o alvo fica Caído e o percurso continua; se o alvo vencer, movimento é interrompido. O teste do alvo não gasta Reação; não há metros adicionais. Em Investida, não atropelar e atacar o mesmo alvo.
- **Fintar:** ação padrão; Enganação (Carisma) contra Reflexo (Velocidade) de alvo que possa perceber a tentativa, a até `(6 + 0,5 × Carisma)` m. Vencer, inclusive empate, deixa o alvo Desprevenido contra o próximo ataque até o fim do próximo turno do personagem. Não causa dano nem ataque imediato; exige outra oportunidade válida. O teste de Reflexo não gasta Reação.
- **Preparar:** ação padrão para declarar uma ação padrão, tarefa de movimento ou ação livre e um gatilho perceptível específico; aguarda até o início do próximo turno e não executa a tarefa antecipadamente. Quando o gatilho ocorrer, gasta a Reação necessária e paga custos/testes normais. Sem Reações suficientes, não executa; sem gatilho, expira. Depois de executada, iniciativa fica imediatamente acima da criatura em cujo turno a ação ocorreu pelo restante do combate. Reações gastas antes só impedem a execução se restarem menos que as necessárias.

## Design, classificação e rastreabilidade

- Não foi localizado comentário Penpot específico que represente manobras, seus testes, condições ou preparação. Comentários de Defesa Passiva/Bloqueio (PENPOT-014/017/021/024) não cobrem a execução destas regras.
- Custos, testes, posições, condições e alteração de iniciativa são candidatos a `SESSION_STATE`; definições podem ser `DISPLAY_ONLY`/referência. Não automatizar consequências apenas por ler descrições nem converter condição em penalidade genérica.
- Dependências: §7.1 (ordem), §7.2 (defesa), §7.3 (custos/Levantar-se/Investida), §10.1 (Agarrado), §1.8 (queda), terreno e condições aplicáveis. Consultar fonte específica antes de um RQ que execute a manobra.
- Livro: BOOK-041; §7.4, pp. 112–116. Penpot: sem comentário específico localizado para esta seção.
- SPEC: [SPEC-011](../spec/SPEC-011.md); resolução em sessão precisa RQ que feche contexto de combate e integração às condições.

## Evidência e limites

Texto integral e páginas 112–116 revisados; página 117 conferida para confirmar início de §7.5. A revisão visual confirmou títulos, custos e exemplos. As regras de condições, resistência, queda, defesa e alcance referidas permanecem nos respectivos lotes.
