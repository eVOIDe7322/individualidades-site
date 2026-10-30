# Disparos e Escudos (§7.16)

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §7.16, p. 127. Leitura textual e conferência visual; a página inicia §7.17 Cobertura. Comentários Penpot pertinentes foram consultados no MCP da página `04 — Experiments` (`ebd0af5f-910d-80f4-8008-d45c69a7c160`): threads 17, 165 e 166.

## Disparos

- Disparos seguem as faixas de alcance dobrado de §7.3 e o acúmulo de §1.3.
- Disparos não impõem penalidade automática à Esquiva nem à Defesa Passiva.

## Bloqueio

- Bloqueio não exige escudo.
- Quando puder interceptar, o personagem recebe RD igual à Constituição contra o ataque mesmo se falhar no teste.
- No sucesso, recebe resistência ao dano antes de aplicar RD. Previsão conserva penalidade, risco e recompensa definidos em §7.2.
- A RD de Constituição pertence à reação/Bloqueio e é condicional a ela; não convertê-la em RD permanente da tabela contextual.

## Escudo

- Escudo é proteção adicional, mas não é requisito para Bloqueio.
- Ao interceptar o ataque com escudo, some a RD do escudo à RD de Constituição recebida por Bloqueio.
- No sucesso, aplique primeiro resistência e depois a RD combinada. Em caso de falha, aplique a RD recebida por Bloqueio conforme a regra acima; não conceda resistência por sucesso que não ocorreu.
- Acúmulo segue as exceções expressas de §7.12; não somar fontes adicionais sem autorização normativa.

## Relação com Penpot e limites

- **PENPOT-017 / RQ-043 GERAL-17:** modificador de Bloqueio usa Técnica e treinamento em Luta, Outros/automáticos aplicáveis e bônus adicional de Bloqueio, sem duplicar valores já incluídos em Luta. RD de Constituição é condicional à reação e não vira RD permanente.
- **PENPOT-165 / RQ-044 RD-02:** RD específica é manual, contextual e não negativa; RD de Bloqueio segue condicional à reação e barreiras com PV próprios são registros distintos.
- **PENPOT-166 / RQ-044 RD-03:** resistência é estado por tipo/contexto, reduz dano correspondente à metade antes de RD e respeita gatilho/duração da origem; não é bônus de teste de resistência.
- `CALC-109` cobre somente o modificador de Bloqueio como leitura da ficha e permanece `DESIGN_INDICATED / NOT_IMPLEMENTATION_READY`. Não cobre rolagem, elegibilidade da Reação, mitigação, RD do escudo ou resolução de dano.
- Sem indicação de resolver ataque/disparo automaticamente, aplicar penalidade por distância, registrar reações, ou calcular dano final. Essas regras dependem do contexto de combate e de §§1.3, 7.2, 7.3 e 7.12.
- Dependências adicionais: [DEFENSES](DEFENSES.md), [DAMAGE-TYPES](DAMAGE-TYPES.md), PENPOT-017/024 e PENPOT-165/166. Nenhuma ambiguidade mecânica desta seção exige decisão para o mapeamento; execução de combate continua fora do escopo.
