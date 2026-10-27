# Compartilhamento

Scope: CORE. Sharing é único para todas as Sheets, por sheet_id; não depende de personagem, Técnica ou renderer. Nenhum módulo implementa seu próprio mecanismo de links/sessões/permissões.

Regras SHARE-001–004, CHAR-001–004, SEC-001/004/005/009/014/019. A especificação da capacidade está em [SPEC-007](spec/SPEC-007.md) e depende da matriz [SPEC-006](spec/SPEC-006.md).

Compartilhamento individual usa membership OWNER/EDITOR/VIEWER. Convite, aceite, mudança de papel, saída e autoridade de compartilhar continuam indefinidos. Links são concessões revogáveis, com senha/expiração/persistência opcionais; não equivalem automaticamente a membership permanente, identidade autenticada ou acesso allowlisted. Elegibilidade e capacidade do link dependem de DECISION-017.

## Fluxo protegido esperado

Abrir link → servidor verifica link/ficha/expiração/revogação → solicitar senha se aplicável → validar hash no servidor → emitir sessão de compartilhamento com escopo → autorizar cada acesso.
Senha nunca entra no URL/log/analytics. Armazenar somente representação derivada segura; algoritmo e parâmetros definidos na implementação com documentação atual. Limitar tentativas no servidor.
“Confiar neste dispositivo” muda persistência de sessão, sem credencial permanente exposta. Sessão deve expirar e poder ser revogada; revogar link invalida suas sessões.

Sessão é distinta do acesso de conta e precisa revalidar link, estado da ficha e autorização atual. O que ocorre após mudança de senha está pendente em DECISION-035; efeito da lixeira em DECISION-005; armazenamento entre SPA/domínios em DECISION-023; dados locais revogados em DECISION-030.

## Fronteira a provar

Preferir cookie Secure/HttpOnly/SameSite adequado quando viável. SPA estática + domínio de Edge Functions pode envolver origens diferentes: fazer prova de CORS/cookies/domínios antes de prometer sessão inacessível ao JavaScript. Não escolher token em localStorage por conveniência.
Tokens devem ser aleatórios e seguros; armazenamento/verificação/revogação e escopo precisam de SPEC e testes. Não transportar credencial do owner nem usar Service Role como sessão.

## Decisões que bloqueiam esta capacidade

Links permitem anônimos ou apenas usuários allowlisted? Link concede leitura ou edição? Quem cria/revoga? Senha alterada invalida sessões? O que ocorre ao ir à lixeira ou desabilitar emissor? Ver DECISION-003/005/017/018/020/023/030/035 em OPEN_DECISIONS.
UI inspirada no Drive não responde a essas perguntas. Nenhum endpoint de compartilhamento será implementado antes dessas definições.
