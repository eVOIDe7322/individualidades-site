# Arquétipos, Dados de Potência e Maestria — mapeamento do livro

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Status: leitura textual e conferência visual de PDF pp. 64–68, §§4.8 e alcance/área. Fonte/hash em [SOURCES](../SOURCES.md). Este é um inventário mecânico; não define motor de resolução nem esquema de banco.

## Papel dos Arquétipos

Arquétipo é uma referência pronta de ação, resolução e efeito; propriedades próprias do modelo já estão incluídas. Espaços-base pertencem à Técnica e dependem do Grau (§4.7). Misturar efeitos não concede integralmente dois modelos: selecionar uma função principal e financiar benefícios adicionais.

## Dados de Potência e Maestria

| Atributo escolhido | Dado de Potência (DP) |
| ---: | --- |
| 1–2 | d4 |
| 3–4 | d6 |
| 5–6 | d8 |
| 7–8 | d10 |
| 9–10 | d12 |

| Proficiência | Dados de Maestria |
| --- | ---: |
| +2 ou +3 | 0 |
| +4 ou +5 | +1 |
| +6 | +2 |

DP é um dado do tamanho correspondente ao atributo escolhido. Somar Maestria aos dados-base antes de Intensidade e antes de dividir dados para golpes com arma/desarmados. RD também recebe +1 por Dado de Maestria. Outros valores fixos só recebem Maestria quando expressamente indicado; Maestria não é gasta para comprar propriedades na construção comum.

O livro registra referências gerais:

```text
Ataque = 1d20 + atributo + Proficiência quando aplicável pela perícia usada + bônus
CD = 10 + Proficiência + atributo
```

Referências de coerência: Força para projeção física; Velocidade para mobilidade; Inteligência para análise; Carisma para influência; Constituição para proteção corporal; Técnica para controle fino; Poder para emissão. Definir e registrar atributo por aplicação na criação, conforme funcionamento e com aprovação do Mestre. Não trocar a cada uso pelo maior atributo. Aplicações diferentes podem usar atributos diferentes quando suas funções justificarem. Se a tarefa for uma perícia, usar as perícias normais.

## Arquétipos por função

As descrições abaixo resumem referências básicas; custos, Modificações, Intensidade, requisitos e exceções podem alterar a construção conforme regras próprias.

### Ofensiva e controle

| Arquétipo | Referência básica do livro |
| --- | --- |
| Disparo | Ação padrão; um alvo; teste de ataque; 3DP + Maestria de dano; instantâneo; alcance à distância. |
| Golpe Potencializado | Padrão; um alvo; ataque corporal; referência 3DP + Maestria. Ao reforçar arma/golpe desarmado, soma dano normal à metade dos dados da Técnica; alcance do golpe. |
| Área | Padrão; criaturas na área; resistência; 75% dos dados de ataque direto equivalente (3DP + Maestria), depois de Intensidade, arredondado para baixo, mínimo 1 dado. Sucesso reduz dano à metade; raio/linha/cone registrados. |
| Controle | Padrão; um alvo; resistência; empurra ou puxa até 2 × atributo metros; instantâneo e sem dano. Registrar direção possível e resistência; percurso segue Movimento Forçado (§7.4). |

### Proteção, suporte e recuperação

| Arquétipo | Referência básica do livro |
| --- | --- |
| Barreira | Padrão; posição ao alcance; 4DP + Maestria em PV rolados ao criar; RD 0; persiste até destruição ou fim da Cena, salvo duração registrada diferente. |
| Reforço | Ação bônus; pessoal ou toque; RD contra um ataque recebido até início do próximo turno. Base = atributo da Técnica ÷ 2, arredondado para cima, + Maestria. Bônus já incluído; defesa contínua usa Passiva de Reserva; acúmulo conforme §7.12. |
| Suporte | Ação bônus; um aliado ao alcance; +3 em uma rolagem definida pela Técnica, feita até início do próximo turno. Mais rolagens exigem Modificação apropriada. Bônus já incluído. |
| Mobilidade | Padrão; pessoal; percurso de 3 × atributo metros em modalidade da Base; instantâneo; respeita terreno e §2.3. |
| Cura | Padrão; toque; recupera 2DP + Maestria PV; instantânea; sem teste em alvo voluntário. Não recupera PE nem PI. |

Barreira recebe dano antes do protegido conforme posição/interceptação; excesso passa ao protegido e a mesma RD não é aplicada duas vezes. Destruição encerra proteção. Recriar/restaurar PV é novo efeito e novo pagamento. Reforço e demais RD seguem §7.12; proteção não acumula consigo mesma.

Regeneração recupera metade dos dados de Cura equivalente, para baixo, mínimo 1DP; registrar intervalo e consumir PI em cada recuperação. Reserva sozinha não compra cura repetida. Remover condição compatível com a Base requer Modificação da severidade correspondente; Cura não remove qualquer condição por presunção.

### Criações e respostas

| Arquétipo | Referência básica do livro |
| --- | --- |
| Criação | Padrão; posição ao alcance; objeto compatível com Base. Estrutura destrutível: 4DP + Maestria PV, RD 0. Dano, controle e utilidades adicionais seguem modelo do resultado. |
| Invocação/Extensão | Padrão; posição ao alcance; manifestação usa ações do usuário e tem 4DP + Maestria PV se destrutível. Ataque simples comandado usa 3DP + Maestria e paga Consumo normal. Detalhes remetem à §4.13. |
| Reação | Uma Reação; um gatilho hostil percebido; 1/rodada. Ataque de resposta usa 2DP + Maestria e alcance normal. Proteção usa metade do equivalente ativo, mínimo 1, salvo Modificação financiada para efeito completo. |
| Passiva | Livre, Reserva ou por gatilho. Efeitos relevantes de Reserva usam metade do equivalente ativo, mínimo 1 quando aplicável. Anatomia inerente mantém funcionamento registrado. |

Criação não copia Reservas de energia, Técnicas completas ou toda a ficha do usuário; registra apenas funções existentes da Base e aplicações aprendidas. Arquétipo Reação inclui resposta 1/rodada; não cobre outra Modificação de Reação para a mesma propriedade.

## Regras de dano por forma de resolução

- **Arma/golpe reforçado:** registrar o ataque específico. Calcular dados da Técnica com Maestria, Modificações e Intensidade; dividir a quantidade por 2, para baixo, mínimo 1 dado quando houver dano. Somar dano normal da arma/golpe e seus modificadores uma vez, sem multiplicá-los por Intensidade. Bônus externos entram depois sem duplicar fontes. Arma/golpe precisa participar efetivamente do ataque; portar arma não acrescenta dano a emissão independente.
- **Ataque que erra:** não causa dano.
- **Ofensiva resolvida por resistência:** individual ou em área, 75% dos dados de ataque direto equivalente (referência 3DP + Maestria + Modificações), após Intensidade; arredondar para baixo, mínimo 1 dado, e registrar na ficha. Sucesso da resistência reduz dano rolado à metade; esses efeitos não provocam críticos de ataque.
- **Interseção:** se somar dano normal de arma/golpe, aplicar regra de metade dos dados técnicos, não também os 75%. Emissão pura com teste de ataque mantém dados integrais.
- **Controle:** falha quando o alvo passa na resistência. Colisão/queda seguem as próprias regras; não presumir dano adicional.

O exemplo de espada da p. 66 ilustra 1d8 + Força + metade dos dados técnicos para 3d8 Básicos, 4d8 Potencializados e 6d8 Extremos; não é substituto dos casos gerais. Críticos, tipos de dano e reduções seguem §§7.6/7.12.

## Alcance e área

| Forma | Distância indicada |
| --- | --- |
| À distância | 9 + 1,5 × atributo metros |
| Corporal ampliado | 1,5 + 0,5 × atributo metros |
| Raio | 3 + 0,5 × atributo metros |
| Linha ou cone | 6 + 0,5 × atributo metros |

Pessoal e toque conservam seus significados. Golpe comum usa alcance corporal normal; ampliar membro exige Base correspondente. Calcular distâncias uma vez conforme §2.2; registrar alcance até alvo/centro e dimensão da área separadamente. Área afeta ocupantes sem cobrar alvo adicional por ocupante. PENPOT-131 também afirma que alcance e área são campos separados, ampliar alcance não amplia área, e frações/significados devem ser preservados.

## Penpot e limite de automação

PENPOT-128 registra Arquétipo como modelo que orienta parâmetros e proíbe cobrar como Modificação uma propriedade já incluída. PENPOT-129 registra atributo coerente por aplicação para fórmulas próprias quando a regra pedir, distinto dos atributos-base de Ataque/CD e sem escolher automaticamente o maior. PENPOT-131 separa alcance até alvo/centro de dimensão/formato da área.

Esses comentários indicam estrutura e intenção, mas não especificam cálculo executável para cada efeito de Arquétipo. Os cálculos de Ataque/CD da Individualidade em CALC-110/113–115 não constituem autorização para automatizar dano, cura, RD, área ou execução de uma Técnica. Cada fórmula/saída precisa de CALC próprio aprovado e casos-limite, cruzando regras referidas (§§1.3, 2.2, 4.7, 7.4, 7.6, 7.12 e outras) antes de codificar. Referências do Livro do Mestre permanecem bloqueadas por DECISION-033.

## Classificação candidata e rastreabilidade

| Conceito | Tipo | Classificação candidata |
| --- | --- | --- |
| Arquétipo | Catálogo/modelo | STRUCTURED_DATA + VALIDATION |
| DP e Maestria | Tabela/relação/cálculo | STRUCTURED_DATA; automação de efeitos não confirmada |
| Atributo por aplicação | Valor/relação | STRUCTURED_DATA + GM_DECISION |
| Ataque/CD base | Cálculo exibido em escopo próprio | AUTOMATIC_CALCULATION conforme CALC-110/113–115; não resolve efeito |
| Dano/cura/RD/alcance/área/condição | Regras do efeito | STRUCTURED_DATA / DISPLAY_ONLY até especificação CALC explícita |
| Resolução em mesa | Estado de sessão | SESSION_STATE / GM_DECISION |

Fontes: livro §§4.8 e alcance/área, pp. 64–68; Penpot PENPOT-128/129/131; [TECHNIQUES](TECHNIQUES.md); CALC-110/113–115; DECISION-027/033. O inventário não extrai todos os custos, efeitos, Modificações, Invocações ou condições; consultar seção de origem quando o RQ correspondente entrar em escopo.
