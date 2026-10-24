# Produto

Status: requisitos explícitos aceitos; detalhamento SPEC em DRAFT. Fonte: Produto §§1–66 e adendo de comentários.

Individualidades oferece fichas digitais de RPG com armazenamento na nuvem e colaboração. O livro governa mecânicas; Penpot governa a ficha visual e comportamento descrito nos comentários. Experiência inspirada no Drive, com regras próprias.

## Usuários e capacidades

Pessoas autorizadas por administrador autenticam com Google OAuth ou email/senha. Identidade e propriedade usam user_id, nunca email. Acesso ao app, consumo de IA paga e administração são permissões independentes.
Contas ACTIVE usam o sistema; DISABLED preservam dados e não acessam; DELETED representa remoção administrativa definitiva com política a especificar. Solicitação de exclusão pelo usuário deve preferencialmente desabilitar e permitir reativação por admin.

Fichas têm múltiplos OWNERs, EDITORs e VIEWERs. OWNER pode editar e excluir; EDITOR pode editar e não excluir; VIEWER só consulta. Administração não concede ownership.
Fichas nascem exclusivamente de templates, com template_id/template_version preservados. Sem duplicação arbitrária. Novas versões não migram fichas antigas silenciosamente.

## Conteúdo e histórico

Catálogo oficial administrado; biblioteca personalizada privada por usuário; inserção na ficha cria snapshot visível aos membros, sem expor a biblioteca. Edição da origem não propaga silenciosamente.
Autosave a cada 10 s somente enquanto dirty, com fila IndexedDB e detecção de conflitos. Cada ficha tem histórico atribuído ao autor; retenção aproximada de 30 dias. Lixeira por 30 dias, restauração antes de expirar e exclusão permanente com confirmação pelo nome em maiúsculas.

## Escopo desta entrega

Auditoria, mapa do domínio/livro, comentários rastreados, decisões, ADRs, SPECs e proposta de bootstrap. Check documental executável; diretórios orientados por responsabilidade.
Sem ficha funcional, catálogo completo, auth, migrations, RLS complexa, chamadas pagas, telas inferidas ou publicação.

## Futuro condicionado às SPECs

Dashboard, templates, edição de ficha, bibliotecas, colaboração/links, histórico, lixeira e /admin. Links podem ter senha, expiração, confiança no dispositivo e revogação. Relação com acesso anônimo/allowlist ainda exige decisão.
IA terá autenticação, allowlist, permissão, quota/rate limit e consumo por usuário no servidor; integração está fora desta fase.
LOCAL e PRODUCTION; staging opcional. Backend Supabase Cloud; hospedagem SPA pendente.

## Aceite e prioridades

Pixel-perfect formal após aprovação do design, com IDs, tokens, viewport e regressão visual. Protótipos e dados de Akira não constituem catálogo ou fluxo executável aprovado.
Toda regra importante tem ID em BUSINESS_RULES ou SECURITY; detalhes abertos em OPEN_DECISIONS. Não atribuir data de entrega aos épicos antes de fechar dependências.

## Primeiro fluxo proposto para especificação

Como próximo recorte de trabalho, especificar acesso de usuários autorizados, seleção de uma versão oficial de template, criação/consulta de fichas e edição de nome, campanha, nível e atributos. Campos e cálculos indicados pelo Penpot seguem SPEC-001/003 e `CALCULATIONS.md`; cálculos estão identificados como não prontos para implementação.

Este recorte orienta a especificação, não constitui aprovação do limite do primeiro release nem libera implementação. Primeiro administrador, provisionamento, governança do template, ownership inicial, Objetivo e política de autosave/conflito continuam gates nos DECISION-018/019/022/034/026/007/009/030.
