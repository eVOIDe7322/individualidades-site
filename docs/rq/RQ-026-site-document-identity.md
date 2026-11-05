# RQ-026 — Identidade do documento do site

## Status

IN_PROGRESS. Demanda do usuário em 2026-11-05; branch `rq/026-site-document-identity`.

Scope: CORE.

## Context

O HTML inicial apresenta o título “Individualidades — ambiente local” e uma descrição de desenvolvimento. Não há favicon declarado, e a SPA não atualiza o título do documento ao navegar entre áreas.

## Objective

Dar à plataforma uma identidade neutra no navegador, mostrar títulos úteis por rota e remover a indicação incorreta de ambiente local da experiência publicada.

## Scope

CORE. Afeta apenas os metadados do documento e a identidade visual compartilhada da navegação. Nenhum módulo RPG ou regra de sistema é alterado.

## Frontend Changes

- Nome da plataforma no título inicial e na descrição do documento.
- Favicon SVG próprio e símbolo de marca correspondente no shell do Core.
- Títulos de documento por rota; ao abrir uma ficha, usar o nome da ficha.

## Acceptance Criteria

- O título inicial e a descrição não identificam o produto como ambiente local ou como plataforma exclusiva de Individualidades.
- Rotas de autenticação, fichas, templates e administração recebem títulos próprios.
- A rota de uma ficha usa o nome carregado da ficha no título da aba.
- O favicon é um ativo vetorial local e não depende de serviço externo.
- Build de produção conclui sem erro.

## Out of Scope

Alterar configurações de ambiente, autenticação, branding de RPGs, metadados de compartilhamento social, hosting e políticas de produção.

## Database Changes

N/A — sem mudanças de dados ou backend.

## Security Impact

N/A — sem novas permissões, dados ou integrações.

## Tests Required

Build de produção e revisão do diff; não há lógica de domínio nem persistência.

## Definition of Done

Critérios aceitos pelo usuário, `git diff --check` e build de produção concluídos; status de publicação registrado separadamente da validação local.
