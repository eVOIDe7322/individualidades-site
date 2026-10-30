# Intensidade — mapeamento do livro

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Status: leitura textual e conferência visual de PDF pp. 73–74, §4.11. Fonte/hash em [SOURCES](../SOURCES.md). A seção define modos de execução e seus limites; não estabelece um resolvedor automático de Técnica.

## Modos e custos

| Intensidade | Custo | Benefício numérico principal |
| --- | ---: | --- |
| Básica | 2 PI | Valor normal. |
| Potencializada | 4 PI | Valor + metade. |
| Extrema | 8 PI + consequência | Dobro. |

O valor é conforme o efeito numérico principal da Técnica. Intensidade aumenta dados de dano, cura ou Barreira; RD; bônus de Suporte; distância de Mobilidade ou Controle. Multiplicar dados ocorre antes de rolar; arredondar frações para baixo. Alcance, área, CD, acerto, ações e severidade de condição não aumentam automaticamente.

## Ordem e regras de composição

Somar dados do Arquétipo, Maestria e Modificações e depois aplicar Intensidade. Para dano resolvido por resistência, conservar 75% dos dados (ver §4.8). Se houver dano normal de arma/golpe, usar metade dos dados técnicos e somar dano normal uma vez; não acumular as duas reduções. Arredondar para baixo, mínimo 1 dado. Bônus externos entram por último e uma vez por uso. Rajada divide o total sem duplicar dano da arma ou bônus externos.

Exemplo da p. 74: Disparo com 3d6 Básicos tem 4d6 Potencializados e 6d6 Extremos. Com Maestria de +1DP, base 4d6, os modos ficam 4d6, 6d6 e 8d6. Um bônus externo +1d4 soma uma vez, não multiplica com Intensidade.

## Efeitos sem escala numérica e Intensidade Extrema

Se a função principal não escala numericamente, registrar o que cada modo permite segundo modelo equivalente. Condição não muda de severidade com Intensidade maior. Efeito Excepcional pode exigir Extrema sem criar outra ficha. Opções que não mudam o efeito podem ser usadas em Básica se não houver requisito contrário.

Extrema leva aplicação ao limite da Base. Antes do uso, registrar consequência concreta: exemplo de perda adicional de 3 PE, Técnica indisponível até fim do próximo turno ou prejuízo de impacto equivalente. A consequência vale mesmo se PI for reduzido ou dispensado; não pode exceder Limites Fundamentais e não concede Espaços.

## Penpot e classificação

PENPOT-140 define Description como texto livre do efeito aprovado, manifestação, condições e consequência Extrema quando aplicável; esse texto é exibido no detalhe e não deve ser analisado para extrair bônus, ações ou descontos automaticamente. A ficha registra parâmetros, mas não foi localizado comentário Penpot que autorize a aplicação automática de Intensidade aos efeitos completos. Portanto a escolha/custo e execução em sessão são `SESSION_STATE`/manual nesta especificação; as relações numéricas aqui são referências mecânicas, não CALC aprovada.

| Conceito | Tipo | Classificação candidata | Observação |
| --- | --- | --- | --- |
| Intensidade | Enum/estado de uso | STRUCTURED_DATA / SESSION_STATE | Modo declarado ao executar; não cria outra ficha. |
| Custo de PI | Valor por modo | DISPLAY_ONLY / registro manual de uso | Livro define 2/4/8 PI; cadastrar/consultar Técnica não paga custo (PENPOT-135). |
| Escala numérica | Regra/cálculo contextual | VALIDATION; cálculo automático não aprovado | Só tipos listados escalam; outros campos ficam estáveis salvo regra expressa. |
| Consequência Extrema | Regra/estado | STRUCTURED_DATA + GM_DECISION | Deve estar registrada antes do uso e não gera Espaços. |

Fontes: livro §4.11 pp. 73–74; §§4.8, 4.10; [TECHNIQUES](TECHNIQUES.md), [ARCHETYPES](ARCHETYPES.md), [LIMITATIONS](LIMITATIONS.md); PENPOT-135/140; DECISION-027 quando houver CD/resistência pendente. Próxima seção: §4.12 Reações, duração e pagamento.
