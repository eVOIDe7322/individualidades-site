# RQ-017 — Base funcional compartilhada para modais

Scope: CROSS-CUTTING. Status: REVIEW.

## Objetivo

Oferecer comportamentos e dimensões comuns para modais usados por Core e módulos de RPG, preservando a identidade visual e as regras de cada módulo.

## Critérios

- `apps/web/src/shared/ui/ModalDialog.tsx` oferece tamanhos compact, standard, large e editor, com limites responsivos descritos em [MODAL_CONTRACT](../core/MODAL_CONTRACT.md).
- A base abre modal nativo, mantém Escape como pedido de fechamento, respeita bloqueios enquanto há salvamento/operação pendente, não fecha por clique externo e devolve foco ao elemento que abriu o modal.
- Os módulos podem fornecer seus próprios estilos e conteúdo sem herdar paleta, tipografia, ícones ou regras de Individualidades.
- Os modais atuais de Individualidades para Técnica, catálogo, registros, escolhas de combate, fórmulas e habilidades oficiais usam a base compartilhada.
- Campos, conteúdo, validações, cálculos, operações de salvar e fluxos específicos permanecem nos módulos correspondentes; nenhuma regra de RPG é movida ao Core.
- A navegação móvel do Drive permanece um drawer próprio, pois sua função é navegação do shell, não edição/seleção de conteúdo em modal.

## Fora de escopo

Construtor dinâmico de formulários, catálogo universal, runtime de plugins, uniformização da aparência dos sistemas, compartilhamento de lógica mecânica entre RPGs e refatoração de regras de Individualidades.

## Evidência

Os modais nativos de Individualidades repetiam abertura, tratamento de Escape e restauração de foco. A extração usa a API compartilhada e tamanhos nomeados sem introduzir dependência ou mudar regras.
