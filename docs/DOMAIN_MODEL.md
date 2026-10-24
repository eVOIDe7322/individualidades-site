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
Individualidade (4.1–4.5, 30–62): tipos Emissora/Transformação/Mutante; especialização, Estilo por estágios, Base com Conceito/Limites/Qualidades/Defeitos, Fonte/Recuperação/Reserva, Potencial/Saldo e PI distintos.
Técnica (4.7–4.14, 63–78): Grau, Arquétipo, atributo, ativação, alvo/alcance/área, descrição, pagamento, duração, Modificações, Limitações, Aprimoramentos e orçamento em Espaços. Reação tem gatilho/momento/frequência. Custo de aprender em PT é separado do PI de uso e capacidade em Espaços.
Treinamento (89–95), perícias (96–97), combate (98–129), equipamento (130–144), interpretação (145–146) e condições (147–152): inventário estrutural; leitura completa pendente.

## Candidatos a objetos de valor

Atributo e valor; bônus assinado; recurso atual/máximo/temporário; quantidade com unidade; alcance e geometria da área; requisitos; custo e momento de pagamento; versão e revisão; expiração; origem de conteúdo.
Não fixar enums exaustivos ou campos obrigatórios sem seção/catálogo validado. Recursos PE/PI/PV/PT/XP/Potencial/Espaços não são intercambiáveis.
Livro e UI podem usar “Reserva” para capacidade e “PI reservado” para compromisso atual: manter conceitos separados.

## Próximos gates

O mapa conceitual detalhado do primeiro fluxo, com relações, invariantes, classificação de execução e fronteiras explícitas do modelo físico, está em [SPEC-003](spec/SPEC-003.md). Este documento continua sendo a visão geral dos contextos e do inventário mecânico; SPEC-011 ampliará o domínio depois da leitura sistemática das seções do livro.

Concluir glossário e inventário → invariantes e relações → matriz de permissões → versionamento → DATA_MODEL → schema. Modelo conceitual não autoriza criação de SQL. Compilação de mecânicas só para CALCs aprovados.
