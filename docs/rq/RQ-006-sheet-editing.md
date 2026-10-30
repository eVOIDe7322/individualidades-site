# RQ-006 — Fidelidade da ficha e edição persistida

Scope: CROSS-CUTTING. Status: REVIEW. Branch rq/006-sheet-editing.

## Pedido e fontes

O usuário solicitou reprodução 1:1 do design aprovado, presença da tabela de perícias e interatividade real. Este pedido amplia explicitamente o recorte somente leitura do RQ-005. Fonte visual: frames atuais ffbf9315-a4ea-806d-8008-dbfd1c61ed5e, dbfd367f5806, dbfd5ac94211, dbfd4f9bbbc9 e dbfa41bf08f2 no arquivo Penpot db879e1e-2a0e-810a-8008-d4337802dd47. IDs completos e comentários preservados em [inspeção](../sources/rq006-penpot-inspection-2026-10-28.json). Comentários históricos são aplicados apenas onde não foram substituídos pela revisão atual. Atributos/perícias conferidos nas seções 2.3, 6.1 e 7.2 do PDF atual (pp. 8–9, 79–80 e 82). Nível/XP: CALC-122. Usuário confirmou nesta execução: arredondar sempre para baixo, somente no resultado final.

## Critérios fechados

1. Reproduzir hierarquia, cores, tipografia, dimensões e conteúdo estrutural do frame; dados demonstrativos nunca viram defaults. Manter 23 linhas reais de perícias mesmo sem treinamento.
2. Owner e Editor de Sheet ACTIVE podem editar os campos manuais; Viewer, outro usuário, anônimo e admin sem membership não podem. Acesso vigente é verificado no servidor.
3. Nome do personagem e campanha são compartilhados entre páginas. Nome do arquivo Core permanece independente. Nível somente leitura deriva de XP.
4. Treino é booleano independente por perícia, Outros é número assinado; total = atributo + proficiência se treinada + Outros. Texto de talentos/habilidades não é interpretado como efeito automático.
5. Campos manuais, condições, RD, notas e registros das páginas usam controles reais e persistem após reload. Controles de catálogo não podem simular consulta a bibliotecas inexistentes; registros manuais são identificados como tais e pertencem somente à Sheet.
6. Cada gravação é atômica, autoriza ator atual, valida campos/tipos/limites e avança revisão Core com autor/tempo/comando. Conflito não sobrescreve mudanças silenciosamente; repetir o mesmo comando não duplica revisão/registro.
7. Mostrar dirty/salvando/salvo/erro/conflito. Erro mantém a entrada para retry; nenhuma promessa de persistência offline sem implementação. Histórico é consultável por Owner/Editor, sem restauração neste recorte.
8. Conferir implementação e export Penpot em 1280 px de largura da ficha; validar fluxo em 1440×960, 1280×800 e 1024×768. Capturas não se tornam baseline aprovada automaticamente.

## Limites

Sem compartilhamento, mudança de membros, criação de bibliotecas privadas, publicação de catálogos oficiais, importação automática de efeitos, engine universal, migração de Template ou restauração. Registro manual de uma instância não concede acesso a biblioteca. Cálculos com condições/efeitos ainda sem contrato não serão inferidos de prosa.

## Banco e validação

Estado inicial imutável do RQ-005 é preservado. Estado corrente tipado do módulo e linhas filhas são modelados separadamente; não armazenar uma ficha universal em JSONB. Revisão, ator, tempo e comando são Core. Estado corrente e log são atualizados na mesma transação; só o servidor resolve identidade e sistema. Testes negativos de RLS/Data API e conflitos, testes de cálculo e jornadas de edição/reload são obrigatórios. Não resetar o banco de uso local.

## Entrega local e evidências

Implementados os critérios do recorte manual: 23 perícias com treino/Outros/totais, valores editáveis, condições/RD, Base, escolhas, técnicas como registros manuais, treinamento/equipamento/anotações e histórico. Alterações são confirmadas no blur/Enter ou no formulário; o indicador distingue dirty, envio, sucesso, erro e conflito. Retry de resposta perdida reutiliza o comando original. Leitor não recebe edição ou histórico. Seleção de especialização não interpreta efeitos de texto.

[Suíte integrada](../sources/rq006-editing-integration-2026-10-28.json): 132 asserções pgTAP, nove jornadas Chromium (três viewports, edição/reload, perda de resposta na criação e edição, conflito entre abas, acesso alheio e Viewer), replay das migrations e tipos gerados. `pnpm check` passou com 54 testes Node e 8 web. [Registro da entrega](../sources/rq006-delivery-2026-10-28.json) contém hashes e limites.

Conferência visual: export PNG do frame atual de 1280×1920 inspecionado antes da reconstrução e comparado com captura nativa da ficha. Foram corrigidos cabeçalho da tabela, cards de recursos e vazamento do CSS do shell sobre os botões do módulo. Os valores do teste são sintéticos e diferem da demonstração; não copiar máximos demonstrativos contra o livro. Captura é candidata para revisão, não baseline aprovada nem declaração de desvio zero.

As migrations do recorte foram aplicadas somente no projeto local, sem reset de usuários/Sheets/Vault. Código original preservado por hash; sem commit, publicação ou alterações remotas. Bibliotecas/catálogos completos, efeitos condicionais, construção avançada de Técnicas, offline e restauração permanecem explicitamente fora do recorte.

Validação final: as cinco páginas foram capturadas e inspecionadas. Tabela de perícias medida a (40,792), 640×676 na ficha 1280×1920, correspondendo à estrutura do frame (header 32 + 23×28). [Cores/tokens lidos diretamente no MCP](../sources/rq006-visual-tokens-2026-10-28.json). Smoke 1/1 e prova Edge passaram. Diagnóstico local de segurança executado com conexão explicitamente validada: zero achados no nível warn/error; a tentativa inicial por --local encerrou a conexão, sem alterar o banco. Não é garantia de segurança universal nem aprovação de baseline.
