# Individualidades — fonte atual e reconciliação

Scope: SYSTEM/INDIVIDUALIDADES. Atualizado em 2026-10-28.

Fonte atual: [PDF enviado pelo usuário](../../../references/individualidades/2026-10-28/Individualidades.pdf), 122 páginas, SHA-256 `1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57`. A data identifica a captura, não uma versão semântica inventada do ruleset. A [evidência de edição](../../sources/book-edition-2026-10-28.json) lista a cobertura desta revisão.

O PDF histórico de 152 páginas e os mapeamentos em `docs/book/` permanecem preservados. Seus números de página, taxonomia e inventários não são automaticamente válidos na edição nova. Para mecânicas fora da cobertura abaixo, reler a seção da fonte atual antes de implementar; não copiar a regra antiga por coincidência de título.

## Criação e escolhas

As seções 2.1–2.2, p. 6, definem sete atributos, todos inicialmente em 1, e 25 PT iniciais. Os 18 pontos adicionais dos protagonistas são uma distribuição explícita; a ficha vazia não os distribui nem escolhe Variante, Personalidade ou especialização pelo jogador. O usuário confirmou nesta execução: nova ficha em branco com XP 0, atributos 1, 25 PT e escolhas pendentes. Nome inicial segue DECISION-061. Akira e demais exemplos do Penpot não são defaults.

## Especialização e Enfoque

Seção 4.2, pp. 24–26, e seções específicas em pp. 27–47:

| Especialização de combate | Enfoques |
| --- | --- |
| Ofensiva | Vanguarda, Duelista, Artilheiro |
| Tática | Atirador, Escaramuçador, Controlador |
| Suporte | Guardião, Amparador, Estrategista |

A especialização descreve atuação em combate. A Base descreve o poder diretamente e não exige uma classificação. Emissora/Transformação/Mutante e Estilo de Domínio não são opções de especialização/enfoque da edição atual; palavras como emissão e transformação podem continuar descrevendo a ficção de uma Técnica.

Seções 3.3 e 4.2–4.3, pp. 15, 25 e 48: seis básicas nos níveis 1, 3, 5, 7, 9 e 12; uma habilidade escolhida em cada nível 2–12; Enfoque único com estágios Inicial/1, Avançado/6 e Máximo/12, cumulativos salvo substituição expressa. Escolhas de especialização são independentes dos Talentos. Catálogos completos, efeitos e alternativas não foram validados nesta execução e não entram no inicializador.

## XP, nível e proficiência

Seções 3.1–3.2, p. 14, conferidas visualmente. PENPOT-252 e a correção de PENPOT-249 tornam XP a entrada e nível um resultado somente leitura. A tabela permanece igual à edição anterior, mas a automação agora tem decisão explícita do usuário.

| XP acumulado mínimo | Nível | Proficiência |
| ---: | ---: | ---: |
| 0 | 1 | 2 |
| 300 | 2 | 2 |
| 1200 | 3 | 3 |
| 3750 | 4 | 3 |
| 8400 | 5 | 3 |
| 18300 | 6 | 3 |
| 38400 | 7 | 4 |
| 80000 | 8 | 4 |
| 162500 | 9 | 5 |
| 325500 | 10 | 5 |
| 660000 | 11 | 6 |
| 1350000 | 12 | 6 |

Contrato técnico de CALC-122: XP é inteiro seguro e não negativo; nível corresponde ao maior limiar atingido. XP acima do último limiar permanece registrado e resulta em nível 12, sem inventar nível 13. Valores fracionários, negativos, não finitos ou inseguros são rejeitados, sem arredondamento ou coerção. Esse cálculo informa nível/proficiência; não escolhe habilidades, concede Talentos, aplica efeitos, gasta PT ou recalcula PV/PE.

## Fronteira do primeiro estado

O [contrato de criação](../../core/SHEET_CREATION_CONTRACT.md) descreve o estado vazio, seus valores conhecidos e os campos ainda não informados. `null` significa não informado; não substituir por zero. Equipamento/dinheiro inicial e escolhas da Base permanecem pendentes de registro, sem aplicar pacote inicial por inferência (DECISION-051). Cálculos de PV/PE e outros CALCs continuam com seus gates próprios.
