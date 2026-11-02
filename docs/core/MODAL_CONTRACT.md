# Contrato de modais compartilhados

Scope: CROSS-CUTTING.

## Responsabilidades compartilhadas

- Abrir como modal nativo e manter a modalidade modal do navegador.
- Tratar Escape como pedido de fechamento, respeitando bloqueio durante operações pendentes.
- Não fechar por clique no backdrop.
- Devolver o foco ao acionador quando o modal for fechado.
- Aplicar tamanhos responsivos padronizados, limitados pela viewport.

## Tamanhos

| Tamanho | Dimensão-base | Uso esperado |
| --- | --- | --- |
| `compact` | 640 × 720 px | Escolha curta ou formulário pequeno |
| `standard` | 880 × 800 px | Edição ou configuração comum |
| `large` | 1040 × 896 px | Catálogos, seleção e painéis com preview |
| `editor` | 1440 × 960 px | Editor de ficha com múltiplas regiões |

As dimensões são máximos na prática: o modal respeita a largura e altura disponíveis, mantendo 16 px de margem em cada lado da viewport.

## Responsabilidade de cada sistema

O componente `apps/web/src/shared/ui/ModalDialog.tsx` oferece ciclo de abertura/fechamento, Escape, retorno de foco, bloqueio de fechamento e tamanho. Ele não define cores, tipografia, bordas, ícones, conteúdo, formulários, fluxo de seleção, validação, cálculos ou regras. Cada módulo fornece essas partes e pode manter identidade visual própria.

Os fluxos de produto comuns, como salvar uma ficha, aplicar permissões, versionar, compartilhar e registrar histórico, continuam sob responsabilidade das features Core. Um módulo RPG fornece apenas as operações e regras específicas do seu sistema.

Não usar este contrato para criar um construtor de formulários universal ou um runtime de plugins.
