# Contracts

# Contracts

Contratos Zod compartilhados entre frontend e operações server-side quando há consumidor real em mais de uma camada.

- Formatos de command, request, response, DTO e evento nascem de SPEC/RQ com comportamento e autorização fechados.
- Validação Zod verifica forma/valores do payload; não substitui autenticação, autorização, RLS ou invariantes do domínio no servidor.
- Não duplicar contrato entre web e Edge Function. Se uma validação for exclusiva de um formulário/feature, ela pode permanecer na feature.
- Não depender de React, DOM, browser, UI ou APIs internas de feature; sem ciclos entre contracts, domain e features.
- Tipos DB gerados não são contrato público automaticamente. Mapear para contrato de produto quando a fronteira não deve expor a forma física do banco.
- Não criar schema fictício, endpoint especulativo ou DTO genérico antes de RQ aprovado.
- Durante bootstrap, provar import/export e resolução no runtime Edge além do TypeScript do frontend.

Fronteiras: [SPEC-016](../../docs/spec/SPEC-016.md), arquitetura geral em [ARCHITECTURE](../../docs/ARCHITECTURE.md).

Arquitetura alvo: src/core para comandos/envelopes genéricos de Sheet e src/systems/individualidades para payloads/validações específicos. Reutilizar APIs públicas do domain quando necessário; domain não depende de contracts. Não usar enum global de conteúdo ou payload aberto como substituto de validação. Composição servidor deve provar a resolução específica e imports compatíveis com runtime.
