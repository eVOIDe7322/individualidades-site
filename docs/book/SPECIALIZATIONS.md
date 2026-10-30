# Mapeamento focado — Tipos, progressão e Emissora

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Status: leitura textual e conferência visual de PDF pp. 30–56 (início de §4.2, Emissora, Transformação, Mutante e Estilos de Domínio). Fonte/hash da edição em [SOURCES](../SOURCES.md).

## Tipos e fronteira conceitual (§§4.1–4.2, pp. 30–31)

| Tipo | Definição resumida do livro | Dados/efeitos mecânicos nesta passagem |
| --- | --- | --- |
| Emissora | Produz substâncias, libera energia ou altera elementos externos; contato, alcance, concentração e consequências dependem do conceito com o Mestre. | Não atribui bônus universais. |
| Transformação | Altera temporariamente o corpo; ativação, duração e desgaste dependem do poder; atua principalmente no próprio usuário. | Não atribui bônus universais. |
| Mutante | Alterações corporais permanentes integram a anatomia e não precisam ser ativadas; não são desativadas por anulação; herança física não transmite necessariamente todas as funções do poder. | Não atribui bônus universais. |

Escolher uma especialização primária determina o catálogo de progressão, mas não altera valores básicos da ficha. Individualidade e Base são conceitos distintos; origem familiar explica Conceito e não concede benefício mecânico adicional (BOOK-019/021). Estilos ficam em §4.3; Base em §4.4; Fonte/PI em §4.5; Técnicas em §§4.7–4.14.

## Progressão compartilhada (§4.2, pp. 31–32)

- A especialização recebe habilidades básicas nos níveis 1, 3, 5, 7, 9 e 12, total de seis.
- Recebe uma habilidade escolhida por nível do 2 ao 12, total de onze. Faixas iniciais/intermediárias/avançadas abrem nos níveis 2/6/10; escolhas anteriores continuam disponíveis se requisitos forem atendidos. Nenhuma habilidade de especialização exige Rank.
- Estilo principal recebe Domínio Inicial no nível 1, Avançado no 6 e Máximo no 12. A habilitação de nível e os efeitos/alternativas internas são dimensões distintas.
- Ganhos de especialização são independentes dos Talentos gerais. A tabela também exibe os Talentos por nível; detalhes da regra permanecem em BOOK-018 e CHARACTER-PROGRESSION.
- CALC-111 cobre somente liberação/contagem das seis básicas por especialização e nível. Não seleciona habilidade escolhível nem aplica seus efeitos.

### Custos, frequência e limites comuns observados

- Técnicas e habilidades ativas de especialização pagam PI, salvo custo expresso em PE; Talentos físicos pagam Estamina. Transformação pode cobrar PE definido na criação da Base. Desconto afeta somente o recurso nomeado, não elimina custo positivo e não passa dos pisos de Eficiência; não converter recursos.
- Reação de especialização integra a defesa e não concede uma segunda Reação. Habilidades com o mesmo gatilho exigem escolha de uma salvo regra expressa.
- Alternativas de habilidade básica são escolhidas ao recebê-la e só a versão escolhida fica registrada. Repetição de teste ou dado ocorre no máximo uma vez.
- Usos por combate recuperam após o combate; fora de combate, a mesma quantidade vale por Cena definida pelo Mestre. Sair/entrar em combate não renova uso na mesma Cena.
- Recarga 2 usada no turno 1 volta no início do turno 4. Fora de combate, recargas de 1/2/3 turnos correspondem a 12/18/24 s. Fim de combate não zera contagem; recarga de especialização não concede Espaços.
- Habilidades que aprimoram Técnica/golpe/mutação/sentido herdam alcance final pela regra indicada; não somar segundo atributo de alcance pelo mesmo efeito. Benefícios não ampliam Base, não revelam informação inacessível, não ignoram Defeitos e não criam testes para tarefas automáticas. Dado extra entra por último salvo exceção e segue críticos; reduções de dano consultam §7.12.

Estas são regras do livro para validar uma capacidade futura. Não significam que o produto deva manter contadores de Cena/combate, temporizadores ou aplicar esses efeitos automaticamente.

## Habilidades básicas de Emissora (§4.2, pp. 33–34)

As seis habilidades são concedidas automaticamente nos níveis indicados, mantendo as anteriores. Classificação de efeito continua manual/contextual conforme UX-002; indicação para exibir a básica liberada é CALC-111 e UX-006. A leitura não cria cálculo novo nem aprova a aplicação automática dos efeitos.

| Básica / nível | Ativação, custo, frequência | Estrutura do efeito mapeada | Classificação candidata |
| --- | --- | --- | --- |
| Controle de Emissão / 1 | Passiva; sem custo adicional. | +1 em ataques da Individualidade e +2 em testes de controle usando perícia/atributo da tarefa. Se Base não produz ataques, substitui bônus de ataque por +1 CD das Técnicas ou +2 em perícia de resultado. “Controle” não afeta ataques, defesas, resistências ou CD. | STRUCTURED_DATA; bônus situacionais, sem aplicação automática presumida. |
| Concentração Estável / 3 | Passiva; sem custo adicional; escolha uma alternativa. | Sustentação: +2 Fortitude para manter concentração após dano. Regularidade: 1/Cena repetir um dado de dano/cura/PV de Barreira do poder. Leitura: 1/Cena repetir perícia falha na execução/interpretação do poder, exceto ataque/defesa/resistência. Usa melhor resultado. | STRUCTURED_DATA + SESSION_STATE; alternativas exclusivas registradas. |
| Foco de Aplicação / 5 | Passiva; sem custo adicional; 1/turno; escolha um bônus por uso. | +1 ataque de Técnica; +1 CD; +3 perícia de execução; ou +3 na próxima perícia de quem usar o resultado até fim do próximo turno. Perícias excluem ataque/defesa/resistência; último bônus não acumula com Apoio Direto. | STRUCTURED_DATA + SESSION_STATE; gatilho e validade contextuais. |
| Fluxo Econômico / 7 | Passiva; sem custo adicional; 1/turno. | Reduz 1 PI em um uso da Individualidade ou habilidade ativa de especialização, respeitando pisos de Eficiência (§5.4). | STRUCTURED_DATA; não aplicar desconto a outro recurso ou custo por inferência. |
| Canalização Rápida / 9 | Ação bônus; custo normal da Técnica + 2 PI; recarga 3 turnos. | Executa ou mantém Técnica/Manifestação Instintiva de ação padrão como bônus, inclusive concentrada/sustentada. Mantém concentração, custos e intervalos; não repete resultado nem reduz ação completa, preparação ou compromisso de Espaços. | SESSION_STATE + STRUCTURED_DATA; ação/custo/recarga explícitos. |
| Maestria de Emissão / 12 | Passiva; sem custo adicional; 1/combate; escolha uma alternativa para uma execução. | Vantagem nos ataques da execução ou desvantagem em resistência de cada alvo; +2 DP após Intensidade para dano/cura/PV de Barreira; repetir perícia falha de execução/uso do resultado usando melhor; ou desconto de 2 PI pelos pisos de Eficiência. Perícia exclui ataque/defesa/resistência. | STRUCTURED_DATA + SESSION_STATE; alternativas e limites não se somam. |

## Índice das habilidades escolhíveis Emissora (pp. 35–39)

O livro indica 27 opções, nove por faixa; requisitos devem ser cumpridos. Melhorias substituem valores anteriores. Esta passagem registra nomes/faixas como índice para rastreabilidade, sem catalogar efeito/requisito/custo por inteiro. As páginas visuais confirmam organização em duas colunas, com uma habilidade podendo iniciar no fim de uma página e continuar na seguinte.

| Faixa | Nível mínimo | Opções encontradas | Página física |
| --- | ---: | --- | ---: |
| Inicial | 2 | Potência Concentrada; Mãos Leves; Apoio Direto; Disparo Controlado; Reação de Emissão; Ritmo de Emissão; Aplicação Concentrada; Entrega Coordenada; Aviso Preciso | 35–36 |
| Intermediária | 6 | Emissão Focada; Foco Ininterrupto; Sequência Dirigida; Condução Simultânea; Traçado Ajustável; Modulação de Energia; Disparo de Interrupção; Apoio Redirecionado; Controle Persistente | 36–37 |
| Avançada | 10 | Emissão Decisiva; Técnica Reflexa; Pulso Duplo; Campo Compartilhado; Instabilidade Provocada; Controle Preciso; Uso Coordenado; Interposição Manifestada; Brecha na Defesa | 37–39 |

Não se presume que todas as opções sejam efeitos passivos, automáticos ou campos uniformes. RQ de catálogo deve extrair para cada entrada custo/recurso, ativação, frequência/recarga, pré-requisitos, alvo/alcance, duração, exceções e origem de cálculo quando presentes, validando contra demais seções citadas.

## Habilidades básicas de Transformação (§4.2, pp. 40–41)

As seis habilidades são liberadas nos níveis 1, 3, 5, 7, 9 e 12. Efeitos condicionados à forma só valem enquanto transformado, salvo indicação expressa. A liberação pode ser exibida conforme CALC-111/PENPOT-053/058; aplicar bônus, custos e duração permanece fora de automação presumida (UX-002/006; DECISION-029).

| Básica / nível | Ativação, custo, frequência | Estrutura do efeito mapeada | Classificação candidata |
| --- | --- | --- | --- |
| Forma Ativa / 1 | Passiva; sem custo adicional. | Transformado: +1 em ataques da forma e +2 em duas perícias compatíveis, exceto ataques/defesas/resistências. Se a Base não produz ataques, substitui bônus de ataque por +1 CD de Técnicas ou +1 em uma terceira perícia. | STRUCTURED_DATA; aplicação contextual não presumida. |
| Adaptação Motora / 3 | Passiva; sem custo adicional; escolha uma alternativa. | Estabilidade: +2 em resistências e testes opostos contra Caído ou Agarrado usando a forma. Precisão: 1/Cena, vantagem em perícia de controle fino/manutenção de disfarce permitido pela forma; exclui ataque/defesa/resistência. | STRUCTURED_DATA + SESSION_STATE; escolha exclusiva. |
| Transição Controlada / 5 | Parte da ativação conforme ação; custo normal da transformação; 1/combate. | Transformação de ação padrão/completa pode ser ativada como bônus; se já bônus ou livre, recebe +2 na próxima Esquiva ou Bloqueio até seu próximo turno. Não dispensa preparação nem compromisso que concedeu Espaços. | STRUCTURED_DATA + SESSION_STATE; custo e ação dependem da forma. |
| Economia de Forma / 7 | Passiva; sem custo adicional; 1/turno. | Reduz 1 PI em pagamento para ativar/manter/usar a forma, inclusive Técnica/habilidade ativa, respeitando pisos de Eficiência; alternativamente reduz 1 PE na mudança de forma, mínimo 1 quando positivo. Somente um pagamento/recurso por turno. | STRUCTURED_DATA + SESSION_STATE; não converter recursos. |
| Forma Persistente / 9 | Reação; 4 PI; 1/combate; escolha uma alternativa. | Permanência: ao falhar teste que encerraria forma, mantém até o fim do próximo turno e repete o teste; não protege contra anulação, falta de recursos, inconsciência e outras causas expressas. Continuidade: ao falhar perícia/resistência usando forma, repete com +2 e usa melhor resultado; exceto ataques. | STRUCTURED_DATA + SESSION_STATE; alternativas exclusivas. |
| Forma Máxima / 12 | Ação bônus; 3 PI; 1/combate; escolhe expressão. | Por 3 rodadas enquanto transformado: Ofensiva (+2 ataques e +1 DP após Intensidade para dano, 1/turno); Defensiva (+2 Esquiva/Bloqueio e +Proficiência à RD de Bloqueios); Funcional (vantagem e +2 em uma perícia da forma por rodada, exceto ataque/defesa/resistência). | STRUCTURED_DATA + SESSION_STATE; escolha e limites específicos. |

## Índice das habilidades escolhíveis Transformação (pp. 42–46)

O livro apresenta 27 opções, nove por faixa. Cada habilidade ocupa uma ou mais entradas visuais; a conferência das colunas e continuações foi feita nas páginas físicas abaixo. Este índice não substitui requisitos nem constitui catálogo pronto para implementação.

| Faixa | Nível mínimo | Opções encontradas | Página física |
| --- | ---: | --- | ---: |
| Inicial | 2 | Golpes Alterados; Postura Defensiva; Movimento Adaptado; Ajuste Fino de Forma; Recuperação de Equilíbrio; Fôlego de Ativação; Amortecimento da Forma; Entrada Discreta; Manejo de Transição | 42–43 |
| Intermediária | 6 | Impacto Amplificado; Postura Reforçada; Adaptação Física; Arranque de Forma; Barreira de Forma; Resistência de Forma; Retorno Tático; Ancoragem da Forma; Reconfiguração Fluida | 43–44 |
| Avançada | 10 | Potência de Forma; Defesa Adaptada; Ataque de Transição; Assimilação de Impacto; Persistência Reforçada; Corpo em Resposta; Guarda de Resgate; Reconfiguração Reflexa; Controle Minucioso | 44–46 |

Os requisitos de melhorias incluem Golpes Alterados → Impacto Amplificado → Potência de Forma; Postura Defensiva → Postura Reforçada → Defesa Adaptada; Forma Persistente → Persistência Reforçada; Barreira de Forma → Corpo em Resposta. Mudanças de configuração não criam formas nem renovam benefícios de primeira ativação. Reações integram a reação/defesa conforme o texto; não concedem uma segunda reação. Para regras de dano, movimento, ação e alcance, consultar as seções citadas pelo livro antes de qualquer RQ que implemente esses efeitos.

## Habilidades básicas de Mutante (§4.2, pp. 47–48)

Mutação integra permanentemente a anatomia e não precisa ser ativada. A Base é definida em §4.4; aplicações aprendidas utilizam Arquétipos e Técnicas (§§4.7–4.13). As seis habilidades básicas são liberadas nos níveis 1, 3, 5, 7, 9 e 12; a descrição abaixo não autoriza resolver mecanicamente as situações de mesa.

| Básica / nível | Ativação, custo, frequência | Estrutura do efeito mapeada | Classificação candidata |
| --- | --- | --- | --- |
| Corpo Integrado / 1 | Passiva; sem custo adicional. | +1 em ataques da mutação; escolha duas perícias compatíveis com +1 quando usar anatomia, exceto ataques/defesas/resistências. Se a Base não produz ataques, troca o bônus por +1 CD de Técnicas ou terceira perícia. | STRUCTURED_DATA; compatibilidade contextual. |
| Equilíbrio Orgânico / 3 | Passiva; sem custo adicional; escolha uma alternativa. | Vigor: +2 Fortitude contra venenos e esforço prolongado. Estabilidade: registra uma função anatômica e recebe +2 em testes já permitidos contra interferência direta. Estamina, exaustão e Defeitos conservam suas próprias regras. | STRUCTURED_DATA; escolha exclusiva. |
| Aptidões Naturais / 5 | Passiva; sem custo adicional. | +3 nas duas perícias originais de Corpo Integrado quando usa a anatomia; exclui ataques/defesas/resistências, inclusive Fortitude defensiva. Manobras sem dano podem usar bônus de perícia; golpes usam bônus de ataque. | STRUCTURED_DATA; compatibilidade contextual. |
| Defesa Instintiva / 7 | Reação ou parte da defesa; 2 PI; escolha uma resposta. | Proteção: reduz dano recebido em Poder, mínimo 1 (consultar §7.12). Evasão: +2 Esquiva. Antecipação: +2 Previsão. As duas últimas são declaradas antes da rolagem contra ameaça percebida e integram a defesa; Proteção consome a própria reação. Anatomia compatível; uma reação. | STRUCTURED_DATA + SESSION_STATE; resposta e janela declarativa. |
| Adaptação Contínua / 9 | Passiva; sem custo adicional. | Após sofrer condição, +2 em testes já permitidos para encerrá-la ou evitar reaplicação no mesmo combate quando anatomia/controle puder ajudar; só testes futuros. Não cria teste, remove automaticamente nem representa adaptação biológica. | STRUCTURED_DATA + SESSION_STATE; não cria/remedia estado automaticamente. |
| Expressão Completa / 12 | Passiva; sem custo adicional; 1/combate. | Ao usar mutação, ativa por 3 rodadas; uma vez por rodada, antes de ataque/perícia/resistência/defesa com anatomia, recebe vantagem e +2. Não exige ação, reação ou teste extra nem ativa a existência da anatomia; vantagens adicionais seguem §1.3. | STRUCTURED_DATA + SESSION_STATE; janela explícita. |

## Índice das habilidades escolhíveis Mutante (pp. 49–52)

O livro apresenta 27 opções, nove por faixa. A aquisição requer característica corporal compatível; a checagem dessa compatibilidade e os efeitos permanecem sem automação definida.

| Faixa | Nível mínimo | Opções encontradas | Página física |
| --- | ---: | --- | ---: |
| Inicial | 2 | Ataque Natural; Pele Fortalecida; Sentido Dirigido; Locomoção Natural; Habilidade de Membro; Instinto Defensivo; Preensão Treinada; Leitura de Vestígios; Impulso Anatômico | 49–50 |
| Intermediária | 6 | Predador Treinado; Estrutura Reforçada; Sentidos Especializados; Locomoção Aperfeiçoada; Contra Manobra; Resistência Biológica; Varredura Ágil; Autorregulação; Amparo Anatômico | 50–51 |
| Avançada | 10 | Predador Experiente; Estrutura Superior; Sensibilidade Completa; Contra-Ataque Corporal; Desvio Instintivo; Reação Adaptativa; Encadeamento Natural; Coordenação Paralela; Vigilância Compartilhada | 51–52 |

Melhorias encadeadas confirmadas no texto: Ataque Natural → Predador Treinado → Predador Experiente; Pele Fortalecida → Estrutura Reforçada → Estrutura Superior; Sentido Dirigido → Sentidos Especializados → Sensibilidade Completa; Locomoção Natural → Locomoção Aperfeiçoada. Contra-Ataque Corporal requer Contra Manobra; Desvio Instintivo e Reação Adaptativa requerem Defesa Instintiva. Cada outra dependência deve ser retirada da entrada individual antes de implementar validação.

## Estilos de Domínio (§4.3, pp. 53–56)

O personagem escolhe um Estilo da especialização no nível 1 e recebe estágios Inicial, Avançado e Máximo nos níveis 1, 6 e 12. Os estágios se acumulam, salvo substituição expressa. Há um único Estilo principal nessa progressão; não custa PT nem ocupa escolhas. O Estilo exige capacidade existente da Base e não altera PV ou Estamina básicos. A seção ainda determina que bônus numéricos seguem §1.3, um teste só pode ser repetido uma vez (usando melhor resultado salvo indicação contrária), maximizar dados substitui repetição e ocorre antes de críticos sem maximizar dados extras criados pelo crítico; ações, PI e PE são pagos normalmente salvo dispensa expressa.

| Especialização / Estilo | Inicial · nível 1 | Avançado · nível 6 | Máximo · nível 12 |
| --- | --- | --- | --- |
| Emissora · Potência | 1/turno, repete um dado de dano, cura ou PV de Barreira e usa o melhor. | Repete até dois dados do mesmo uso em vez de um; pode aplicá-los a Técnica de suporte que role dados. | 1/Cena, usa o valor máximo de até três dados de um efeito em vez das repetições deste Estilo nesse uso. |
| Emissora · Precisão | 1/turno, +1 em ataque ou CD de uma resistência da Técnica; pode declarar ataques não letais. | Pode poupar até Proficiência criaturas de uma área; se já puder poupar essa quantidade, ignora bônus de cobertura parcial do alvo em um ataque/turno (§7.17). | 1/Cena, repete ataque falho ou faz alvo repetir resistência bem-sucedida contra sua Técnica; conserva pior resultado do alvo. |
| Emissora · Controle | Deslocamentos forçados podem empurrar/puxar; 1/turno acrescenta 0,75 × atributo metros ao deslocamento de um alvo. | Como bônus, reposiciona centro de área sustentada até 1,5 × atributo metros ou muda orientação; conserva alcance, tamanho e pagamentos. | 1/Cena, prolonga condição não Excepcional por até dois turnos, sem PI adicional; alvo testa novamente ao fim de cada turno. |
| Transformação · Forma Ofensiva | 1/turno, repete um dado de dano de ataque com a forma e usa melhor resultado. | Ao aplicar repetição, pode também empurrar 0,5 × Força metros (mín. 1,5 m); alvo evita com Fortitude contra CD 10 + Proficiência + Força. | 1/Cena, usa máximo de dois dados de dano de ataque com a forma em vez da repetição desse uso. |
| Transformação · Forma Defensiva | Enquanto transformado: +1 Esquiva/Bloqueio e +3 em testes já permitidos para resistir deslocamento forçado ou derrubada. | 1/rodada, acrescenta Proficiência à RD de Bloqueio, mesmo na falha; pode usar Reação para aplicar RD Constituição + Proficiência a dano ambiental percebido/interceptável. Não aplica ambos ao mesmo dano. | 1/Cena, repete Bloqueio falho; se continuar falhando, dobra apenas RD de Constituição desse Bloqueio. |
| Transformação · Adaptação | 1/turno, vantagem antes da rolagem em perícia ligada à adaptação existente da forma, exceto ataque/defesa/resistência; 1/Cena pode usar vantagem em Fortitude ligada à adaptação em vez da perícia do turno. | Ignora terreno difícil superável por adaptação existente; pode alternar modalidades de forma já disponíveis durante o percurso, sem custo adicional. | 1/combate, ativa transformação como ação livre no próprio turno, pagando custos; até início do próximo turno +2 Esquiva/Bloqueio e vantagem na próxima perícia que use forma, exceto ataque/defesa/resistência; preserva preparação/compromissos de Espaços. |
| Mutante · Corpo Ofensivo | 1/turno, repete um dado de dano de ataque natural e usa melhor resultado. | 1/turno, ao vencer manobra corporal, também pode empurrar 0,5 × Força metros (mín. 1,5 m). | 1/Cena, após vencer manobra corporal, faz ataque natural comum ao alvo na mesma ação, sem Técnica personalizada. |
| Mutante · Mobilidade | +3 m contínuos em uma modalidade de anatomia; conta no teto de +9 m. | Ignora terreno difícil compatível com a modalidade; primeiros 3 m de movimento no turno não provocam Golpe Inesperado. | 1/rodada, após passar em Esquiva, percorre até 1,5 × Velocidade m na mesma Reação, pelas regras de movimento da §2.3. |
| Mutante · Sentidos | 1/Cena, repete Percepção ou Sobrevivência falha usando sentido mutante e usa melhor resultado; +3 iniciativa se perceber oponente por esse sentido antes do combate. | Ao localizar inimigo por sentido mutante, sua ocultação apenas visual não deixa você Desprevenido nem penaliza seus ataques; barreiras continuam valendo. | 1/Cena, repete Esquiva ou Previsão falha contra ameaça percebida pelo sentido; se passar, +2 na próxima Percepção da cena. |

Regras complementares ao quadro (p. 56): melhoria de Controle não produz dano, cura ou PV de Barreira ao reposicionar efeito mantido; área precisa continuar válida e intervalo de produção permanece o mesmo. Benefícios que integram Reação não fornecem outra; movimento reativo conserva limite de uma interceptação com movimento por rodada. Se habilidade escolhida já oferece a mesma função, vale a regra mais favorável, sem duplicar efeito.

### Penpot e limite de automação

PENPOT-035 associa o Estilo à Base e diz que efeitos aplicáveis são automáticos entre as opções da ficha, considerando nível, gatilho e alternativas sem aplicar todos os Estilos simultaneamente. PENPOT-052 descreve o seletor e alerta que o design ainda não contém catálogo completo. Como os frames seguem em Review e `DECISION-029` mantém pendente quais efeitos/campos condicionais são computáveis e como registrar gatilhos, registrar esta leitura como especificação mecânica, não como implementação aprovada. Relacionar a futura SPEC/RQ com UX-002/006, CALC correspondente e regra de domínio; não generalizar um motor de efeitos.

## Cruzamento Penpot e ambiguidades

- PENPOT-053/058: exibir básicas recebidas/futuras conforme nível e especialização, com escolhas internas; não conceder todas no nível 1. Vinculado a CALC-111.
- PENPOT-050/162 e UX-002/006: efeito de opção/escolhível permanece manual, salvo automação explicitamente especificada; disponibilidade não é aplicação de efeito.
- PENPOT-059–063 descreve catálogo e requisitos de escolhíveis; frame permanece Review e aprovação visual pendente. Comentários não autorizam implementação de tela nem ampliam automação.
- `DECISION-029` continua pendente para quais efeitos de Básicas/Estilo são computáveis e como registrar alternativas/gatilhos. Aplicar somente os efeitos específicos que a regra/design aprovarem; não transformar descrição em sistema genérico de efeitos.
- A leitura de pp. 40–56 mapeia Transformação, Mutante e Estilos, mas não extrai integralmente requisitos/efeitos de cada opção escolhível nem confirma sua aplicação automática. Habilidades e Estilos referem outras seções que devem ser consultadas quando entrarem em escopo.
