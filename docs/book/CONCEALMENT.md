# Ocultação e Alvos Não Vistos (§7.18)

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §7.18, pp. 128–129. Leitura textual e conferência visual da tabela, regra de acúmulo, ações e exemplos. Busca local nos comentários capturados (`docs/PENPOT_NOTES.md`) não encontrou nota específica; a consulta direta do MCP não foi possível neste lote porque a aba estava suspensa.

## Estado por observador e situação

Ocultação dificulta perceber uma criatura (por exemplo, fumaça ou escuridão). Avalie o que cada observador consegue enxergar: a mesma criatura pode estar visível para uma pessoa e oculta para outra.

| Situação | Efeito descrito no livro |
| --- | --- |
| Visibilidade prejudicada: ainda enxerga o alvo, mas com dificuldade. | Desvantagem nos ataques contra ele. |
| Alvo não visto; localização conhecida. | Pode atacar a posição dele com desvantagem. Fica Desprevenido contra os ataques desse inimigo, conforme a condição. |
| Alvo não visto; localização desconhecida. | Localize o alvo ou escolha uma posição para atacar; se ele não estiver naquela posição, o ataque erra. Fica Desprevenido contra os ataques desse inimigo. |

## Acúmulo, localização e sentidos

- Não conte a mesma dificuldade visual duas vezes. A desvantagem por atacar inimigo que não vê já faz parte da condição Desprevenido; não acrescente outra desvantagem pelo mesmo impedimento. Fontes independentes seguem acúmulo da §1.3.
- Esconder-se custa 9 m de movimento e usa Furtividade (Velocidade) oposta à Percepção (Inteligência) dos observadores.
- Procurar custa 4,5 m, uma vez por turno, e usa Percepção oposta à Furtividade do alvo. Os procedimentos completos de ambas as ações estão em §7.3.
- Localizar não significa enxergar; revelar a posição não elimina fumaça, escuridão ou outro efeito visual e não dissipa esses efeitos.
- Um sentido especial supera dificuldade visual quando sua descrição permitir. Detectar apenas a presença não informa automaticamente a posição exata.
- Coberturas físicas continuam sujeitas a §7.17.
- Exemplo do livro: localizar adversário em fumaça densa permite atacar sua posição, mas mantém desvantagem por não vê-lo e mantém Desprevenido contra os ataques dele. Se a fumaça apenas prejudica a visão e o alvo ainda pode ser visto, há somente a desvantagem por visibilidade prejudicada.

## Classificação e limites

- BOOK-045; estado de visibilidade por observador/alvo, candidato `SESSION_STATE`/`GM_DECISION`.
- A percepção, posição conhecida, sentido especial e descrição de cada fonte dependem da cena. Não inferir visibilidade global da ficha, detector automático, posição exata ou efeitos de um sentido além de sua descrição.
- A consulta direta no MCP Penpot falhou porque o plugin estava suspenso pelo navegador; `PENPOT_NOTES.md` não contém nota localizada para ocultação/alvos não vistos. Estado da evidência visual: `NOT_VERIFIED_IN_MCP`, não prova de ausência de comentário. Consultar boards/threads pertinentes antes de RQ de UI/comportamento relacionado.
- Dependências: §§1.3, 6.1, 7.3, 7.17 e 10.1. Sem automação de ações, percepção ou condição aprovada para a ficha.
