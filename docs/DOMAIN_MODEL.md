# Modelo de domínio

Status: mapa conceitual inicial, sem compromisso com tabelas. Produto e livro têm proveniência separada. Inventário por capítulo: book/INVENTORY.md.

## Contextos e relações

| Contexto | Conceitos | Relações/invariantes conhecidas |
| --- | --- | --- |
| Acesso | Identidade, Conta, Autorização de email, Papel administrativo, Permissão de IA, Consumo | user_id identifica; allowlist não é ownership; estado da conta restringe acesso |
| Fichas | Ficha, Membro, Papel, Revisão, Registro de exclusão | Ficha 1:N membros; múltiplos OWNERs; EDITOR não exclui |
| Templates | Template, Versão de template | Versão 1:N fichas; vínculo inicial preservado; sem propagação silenciosa |
| Conteúdo | Definição oficial versionada, Definição privada, Snapshot de ficha | Usuário 1:N privados; ficha contém instâncias independentes da origem |
| Compartilhamento | Link, Sessão de link, Expiração, Revogação | Link N sessões; revogação conjunta; elegibilidade anônima pendente |
| RPG | Personagem, Atributos, Perícias, Progressão, Opções, Individualidade, Técnica, Inventário, Condição ativa | Regras abaixo; limites de agregados a validar |
| Histórico/sincronização | Revisão, Snapshot, Comando local, Conflito | Escrita com base esperada; retenção não é versão de template |

Ficha como arquivo colaborativo e Personagem como conteúdo RPG são conceitos distintos; podem integrar um agregado, mas não assumir tabela única.
Permissão de edição e validade mecânica são verificações distintas. Nenhuma presença na allowlist torna pessoa membro de todas as fichas.

## Conteúdo RPG verificado inicialmente

Livro 2.1–2.4 (PDF 8–17): sete atributos (FOR, VEL, INT, CAR, CON, TEC, POD), Variante Pessoal, Personalidade com habilidade, Objetivo narrativo. Nível/XP/proficiência em 3.1–3.4 (18–19). Campos e remoção visual de Objetivo exigem DECISION-REQUIRED, não eliminação do conceito.
Individualidade (4.1–4.5, 30–62): mapa conceitual inicial dos tipos Emissora/Transformação/Mutante; progressão comum e Emissora pp. 30–39 estão detalhadas em [SPECIALIZATIONS](book/SPECIALIZATIONS.md); Transformação/Mutante e Estilos ainda parciais. Base com Conceito/Limites/Qualidades/Defeitos, Fonte/Recuperação/Reserva, Potencial/Saldo e PI permanecem conceitos distintos.
Técnica (4.7–4.14, 63–78): Grau, Arquétipo, atributo, ativação, alvo/alcance/área, descrição, pagamento, duração, Modificações, Limitações, Aprimoramentos e orçamento em Espaços. Reação tem gatilho/momento/frequência. Custo de aprender em PT é separado do PI de uso e capacidade em Espaços.
Treinamento (89–95) tem mapeamento detalhado de custos, limites e 14 entradas de catálogo em [TRAINING](book/TRAINING.md); CALC-112 e regras de compra continuam pendentes. Perícias (96–97), combate (98–129), equipamento (130–144), interpretação (145–146) e condições (147–152) estão mapeados na extensão registrada em [book/README](book/README.md); a seção 10.1 foi mapeada textualmente e conferida visualmente, com validação contextual ainda por RQ.

## Mapa conceitual RPG após inventário dos capítulos 1–10

Os grupos abaixo são fronteiras conceituais para SPEC/RQ; não aprovam agregados físicos, tabelas ou estratégia de persistência. Cada relação usa apenas conceitos sustentados pelo inventário do livro e pelas decisões já registradas.

| Grupo conceitual | Conceitos e relações | Fonte de referência | Limites atuais |
| --- | --- | --- | --- |
| Personagem e progressão | Personagem pertence ao conteúdo RPG de uma Ficha. Possui atributos, Variante Pessoal, Personalidade/habilidade, campos narrativos e progressão por XP/nível/proficiência. Talentos e treinamentos são aquisições/seleções distintas; PT é recurso de compra, não XP nem PI. | [CHARACTER-PROGRESSION](book/CHARACTER-PROGRESSION.md); BOOK-007–018, 038 | Objetivo tem conflito fonte/design (DECISION-026); catálogos e efeitos individuais não estão todos validados; não inferir compra/automação.
| Individualidade e Base | Tipo de Individualidade relaciona especialização/Estilo, Base, qualidades/defeitos, Fonte, Reserva, Potencial, PI e manifestações. Capacidade de construção e saldo atual de recurso permanecem conceitos diferentes. | [SPECIALIZATIONS](book/SPECIALIZATIONS.md), [BASE](book/BASE.md), [ENERGY](book/ENERGY.md), [MANIFESTATIONS](book/MANIFESTATIONS.md); BOOK-019–029 | Transformação/Mutante, Estilos e seus gatilhos ainda requerem validação de detalhe; manter interpretações/efeitos manuais salvo automação explicitamente identificada.
| Técnica e construção | Técnica referencia personagem/Individualidade e contém campos próprios de construção: Grau, Arquétipo, atributo, ativação, alvo/alcance/área, efeito-base, Modificações, Limitações, duração, pagamento, consequência extrema e descrição; reação pode acrescentar gatilho/momento/frequência. Espaços de capacidade e PI/PE de uso são dimensões diferentes. | [TECHNIQUES](book/TECHNIQUES.md), [ARCHETYPES](book/ARCHETYPES.md), [MODIFICATIONS](book/MODIFICATIONS.md), [LIMITATIONS](book/LIMITATIONS.md), [INTENSITY](book/INTENSITY.md), [REACTIONS-DURATION](book/REACTIONS-DURATION.md); BOOK-027–037 | Campos condicionais, orçamento final e cálculos não autorizam um resolvedor geral; Grau depende de treinamentos e Livro do Mestre não está disponível.
| Perícias e treinamento | Perícia identifica capacidade testada e atributo associado; treinamento altera proficiência conforme regra. Compras, pré-requisitos, limites e efeitos pertencem ao registro específico do treinamento, não à definição geral de Perícia. | [TRAINING](book/TRAINING.md), [SKILLS](book/SKILLS.md); BOOK-038–039 | Exceções e CALC-105/112 precisam de validação no RQ que as usar; não duplicar treino em bônus derivados.
| Estado de combate/personagem | PV, PE/Estamina e PI têm atuais, máximos, reservas ou temporários conforme regras próprias. Manobras e efeitos podem produzir condições ativas. Definição de condição é distinta da instância associada ao personagem. | [STAMINA-PI-EXHAUSTION](book/STAMINA-PI-EXHAUSTION.md), [DAMAGE-TYPES](book/DAMAGE-TYPES.md), [CONDITIONS](book/CONDITIONS.md); BOOK-043–045, 052; COND-001–003 | Turno, Cena, resistência, dano recorrente, causa e encerramento não formam um relógio ou motor universal; estado persistente e comportamento offline dependem de SPEC/RQ.
| Equipamento e inventário | Catálogo/modelo de equipamento, propriedades, armas, munição, traje e suporte se relacionam a itens presentes no inventário do personagem. Quantidade, estado, dinheiro, compra, reparo e uso/empunhadura são conceitos distintos. | [SUPPORT-EQUIPMENT](book/SUPPORT-EQUIPMENT.md), [EQUIPMENT-PROPERTIES](book/EQUIPMENT-PROPERTIES.md); BOOK-046–048 | Aquisição, disponibilidade, custo, porte e estado de uso precisam respeitar regras/fontes aplicáveis; não derivar modelo de dados apenas do catálogo impresso.
| Campanha e interpretação | Popularidade registra avaliação pública contextual; Pontos de Sucesso são concedidos pelo Mestre e expiram na sessão; morte de aliado pode conceder efeitos distintos por personagem testemunha. | [POPULARITY](book/POPULARITY.md), [SUCCESS-POINTS](book/SUCCESS-POINTS.md), [ALLY-DEATH](book/ALLY-DEATH.md); BOOK-049–051 | Sessão/campanha não foram definidas como entidades digitais; saldos, testemunha e efeitos permanecem manuais até especificação própria.

### Relações entre catálogo e registros

- Definições oficiais, definições privadas e instâncias da ficha são origens/escopos diferentes de conteúdo; ver [CONTENT_MODEL](CONTENT_MODEL.md) e CONTENT-001–005.
- Aquisições do personagem não equivalem a definições de catálogo: conhecer/selecionar uma opção, adquiri-la, ativá-la, pagar recurso e produzir seu efeito são fatos distintos quando a regra os separa.
- Instância ativa guarda proveniência/contexto necessário à regra; não propagar mudanças de definição para uso anterior sem comando explícito.
- `Ficha` é arquivo/produto colaborativo; `Personagem` é conteúdo RPG. A relação conceitual não determina que sejam uma só tabela nem como as abas serão persistidas.

### Condições e instâncias ativas

- **Definição de condição:** entrada de catálogo com nome, efeito e, conforme a regra, tipo, severidade/custo de aplicação, resistência, duração, agravamento e encerramento. BOOK-052 e [CONDITIONS](book/CONDITIONS.md) são o inventário de referência; as 37 entradas do texto não constituem esquema ou catálogo de produto aprovado.
- **Instância ativa de condição:** ocorrência individual associada a um personagem, distinta da definição do catálogo. PENPOT-019/020 indicam identificador, nome, efeito, origem, duração e encerramento próprios por registro.
- **Operações sobre instâncias:** adicionar preserva registros existentes; editar afeta somente a instância selecionada; encerrar/remover uma linha não apaga a definição do catálogo nem altera as demais instâncias (PENPOT-019/020/176–178).
- **Relação com histórico:** alteração aceita de instância ativa pertence à ficha e segue sua `character_revision`/autoria; não se definiu versão própria por condição (SAVE-002/004; VERSION-001/002).
- **Limites:** regras e efeitos continuam específicos de cada condição e origem. Não generalizar agravamento/acúmulo nem recalcular penalidades em um motor universal. Persistência de instâncias encerradas, formatos finais dos campos e campos estruturados dependem de SPEC/RQ; este mapa não propõe tabelas.
- **Evidência Penpot:** as cinco threads relevantes foram revalidadas no MCP em 2026-10-24; estão abertas no board `RQ-045 / Sheet / Ficha geral / Review`. O board permanece em Review, sem aprovação visual registrada.

## Candidatos a objetos de valor

Atributo e valor; bônus assinado; recurso atual/máximo/temporário; quantidade com unidade; alcance e geometria da área; requisitos; custo e momento de pagamento; versão e revisão; expiração; origem de conteúdo.
Não fixar enums exaustivos ou campos obrigatórios sem seção/catálogo validado. Recursos PE/PI/PV/PT/XP/Potencial/Espaços não são intercambiáveis.
Livro e UI podem usar “Reserva” para capacidade e “PI reservado” para compromisso atual: manter conceitos separados.

## Próximos gates

O mapa conceitual detalhado do primeiro fluxo, com relações, invariantes, classificação de execução e fronteiras explícitas do modelo físico, está em [SPEC-003](spec/SPEC-003.md). Este documento continua sendo a visão geral dos contextos e do inventário mecânico; SPEC-011 ampliará o domínio depois da leitura sistemática das seções do livro.

Concluir glossário e inventário → invariantes e relações → matriz de permissões → versionamento → DATA_MODEL → schema. Modelo conceitual não autoriza criação de SQL. Compilação de mecânicas só para CALCs aprovados.
