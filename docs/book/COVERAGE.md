# Cobertura (§7.17)

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §7.17, pp. 127–128. Leitura textual e conferência visual da tabela, regras de aplicação e exemplo.

## Critérios e efeitos

Cobertura é um obstáculo físico entre ataque e alvo (por exemplo, mureta, veículo ou parede). Avalie a partir da posição de quem ataca; mudança de posição pode alterar ou eliminar a proteção.

| Categoria | Exemplo/critério do livro | Efeito |
| --- | --- | --- |
| Parcial | Parte do corpo protegida por mureta ou objeto. | +2 na defesa contra ataques que cruzem a proteção. |
| Forte | Quase todo o corpo protegido, com pequena abertura. | +4 na defesa contra esses ataques. |
| Total | Parede fechada ou obstáculo que bloqueie completamente o ataque. | Impede ataques diretos através da proteção, salvo capacidade que permita atravessá-la. |

## Aplicação

- Bônus parcial/forte vale para Defesa Passiva e testes de defesa contra ataques que precisem cruzar a proteção.
- Aplique o bônus uma única vez à defesa usada; não aumenta RD nem resistência.
- Se houver várias coberturas, use apenas o maior bônus.
- Cobertura total impede ataque direto através do obstáculo, salvo capacidade que permita atravessá-lo. Efeitos que contornem a proteção ou cheguem ao alvo por outro caminho seguem a própria descrição.
- O bônus não se aplica automaticamente a testes de resistência.
- Fumaça, escuridão e outros efeitos que só dificultam enxergar são ocultação, não cobertura física; por si só, não concedem os bônus desta seção. Seguir §7.18.
- Exemplo do livro: uma mureta concede +2 contra disparo que a cruze; se o atacante se mover para um lado desprotegido, aquele disparo deixa de receber o bônus.

## Classificação, Penpot e limites

- BOOK-045; regra contextual de posição/cena, candidata a `GM_DECISION` e `SESSION_STATE`.
- A tabela define categorias qualitativas (“parte do corpo”, “quase todo”, “bloqueie completamente”), sem percentuais ou geometria de mapa. O Mestre avalia a situação a partir do atacante; não converter as descrições em coordenadas ou detector automático.
- A busca textual nos comentários Penpot já capturados (`docs/PENPOT_NOTES.md`) não encontrou nota específica sobre cobertura física. A consulta direta pelo MCP não foi possível neste lote porque a aba do Penpot estava suspensa pelo navegador. Portanto, o estado é `NOT_VERIFIED_IN_MCP`, não “sem comentário”; verificar threads/board pertinentes antes de qualquer RQ de UI/comportamento relacionado.
- Dependências: §§1.3, 7.2, 7.16 e 7.18. Não há cálculo ou execução automática da cobertura aprovada para a ficha.
