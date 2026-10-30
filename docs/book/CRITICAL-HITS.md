# Acertos críticos

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §7.6, pp. 118–119. A resolução e a tabela ocorrem durante ataques; não há comentário Penpot que indique exibição ou automação de críticos na ficha.

## 20 natural e margem ampliada

- **20 natural no ataque:** acerto automático, dobra os dados de dano e permite rolar `1d20` na tabela de benefícios críticos.
- **Crítico por margem ampliada abaixo de 20 natural:** não garante acerto. O defensor sofre −2 no teste de defesa; se o ataque acertar, dobra os dados de dano, sem rolar na tabela.
- Atributos e bônus fixos entram uma vez, salvo regra expressa. Dados adicionais recebidos da tabela entram depois do multiplicador do crítico e não são multiplicados novamente.
- A tabela de benefícios só deve ser rolada em situações de ataque.

## Tabela de benefícios

| d20 | Benefício | Limite/fonte |
| ---: | --- | --- |
| 1 | Acrescenta um dado de dano ao ataque. | §1.1 (dado adicional). |
| 2–3 | Recebe um Ponto de Sucesso. | Recurso de sessão. |
| 4–5 | Recebe uma ação padrão extra neste turno. | §7.3; não alterar outros custos salvo regra específica. |
| 6–7 | Próxima Técnica dispensa o Consumo de PI desta ativação. | Não elimina PI Reservado, pagamentos contínuos posteriores, custos de Limitações ou consequência de Intensidade Extrema. |
| 8–9 | Recupera `1d8 + Constituição` de Vida. | Recurso de sessão. |
| 10 | Reduz em 1 PI o custo de Técnicas até o fim da Cena. | Respeitar pisos de Eficiência da §5.4. |
| 11–12 | Recupera `1d6 + Poder` de Estamina. | Recurso de sessão. |
| 13–14 | Duplica o bônus de atributo que já participa do dano. | Não concede atributo a ataque que normalmente não o utiliza. |
| 15–16 | Recebe uma Reação adicional neste turno. | Compartilhamento/consumo segue regra de Reações. |
| 17–18 | No próximo Ataque em Conjunto de que participar nesta Cena, não pode ser escolhido para o contra-ataque provocado por falha. | Custos e requisitos da manobra permanecem. |
| 19 | Recebe `1d10` de redução de dano até o início do próximo turno. | Estado temporário. |
| 20 | Aumenta o multiplicador de crítico em +1 somente neste ataque (ex.: ×2 vira ×3). | Apenas este ataque. |

## Classificação, rastreabilidade e limites

- Tabela, rolagens, dano e benefícios são candidatos `SESSION_STATE`; não há automação de ficha indicada. Não criar teste automatizado de domínio ou CALC até SPEC/RQ definir uma experiência de sessão.
- Livro: BOOK-042; §7.6, pp. 118–119. A mesma entrada BOOK-042 inclui §§7.5–7.9; ver [CREATURE-SIZES](CREATURE-SIZES.md) para §7.5.
- Penpot: nenhum comentário específico localizado para críticos ou tabela de benefícios; ausência de comentário não autoriza desenhar interface.
- Dependências: §§1.1 (dados), 5.4 (Eficiência), 7.2 (defesas), 7.3 (ações), 7.14 (Ataque em Conjunto), além de recursos/condições aplicáveis. Consultar as fontes no RQ pertinente.
- SPEC: [SPEC-011](../spec/SPEC-011.md). Falhas críticas estão na seção seguinte (§7.7) e não são cobertas por este mapa.

## Evidência

Texto e tabela de pp. 118–119 conferidos visualmente. A p. 119 confirma o fim de §7.6 e a transição para §7.7; falhas críticas permanecem fora do escopo deste lote.
