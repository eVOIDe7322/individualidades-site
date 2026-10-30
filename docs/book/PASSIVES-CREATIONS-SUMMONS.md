# Passivas, criações e invocações

> **Edição histórica (152 páginas, SHA f4341707…b199530).** Este mapeamento permanece preservado como evidência anterior. A fonte atual recebida em 2026-10-28 tem 122 páginas; consulte [reconciliação e cobertura atuais](../systems/individualidades/CURRENT_RULESET.md) antes de usar páginas, taxonomia ou regras deste documento na implementação.

Fonte: [Individualidades.pdf](../../references/Individualidades.pdf), §4.13, pp. 76–77. Este mapa registra regras de construção e limites de sessão; não implementa resolução de combate ou controle de ajudantes.

## Passivas

| Funcionamento | Regra do livro | Candidato de classificação |
| --- | --- | --- |
| Natural/Livre | Anatomia inerente ou benefício pequeno sem custo contínuo; não concede uma Técnica ativa completa gratuitamente. | STRUCTURED_DATA / DISPLAY_ONLY |
| Reserva | Benefício relevante com PI comprometido; vale metade do equivalente ativo, arredondada para baixo, mínimo 1. | SESSION_STATE; a fração não é cálculo de ficha aprovado |
| Condicional | Registra gatilho; consome ou reserva PI conforme o resultado. | STRUCTURED_DATA + SESSION_STATE |
| Reativa | Usa Reações e compartilha a quantidade disponível. | SESSION_STATE |
| Automática | Não usa ação nem Reação; requer Modificação Excepcional, até dois gatilhos alternativos independentes e uma ativação por rodada. | STRUCTURED_DATA + SESSION_STATE |

Passivas são Técnicas normais e utilizam os mesmos PT e Aprimoramentos. Não comprar novamente como Passiva um membro, sentido ou característica já existente na Base: registrar funções naturais. Vantagens excepcionais permanecem Qualidades. Proteção ou benefício relevante aprendido usa o pagamento correspondente.

## Ajudantes, criações e invocações

- Clones, criaturas e extensões usam por padrão as ações do usuário. Aparência, membros ou quantidade não concedem turno completo, ação Padrão, ação Bônus, Reação ou movimento independente.
- Registrar quem realiza a ação, de onde o alcance é medido e o limite de controle em relação ao usuário.
- Ação Independente ocupa 3 Espaços e concede uma única ação registrada por rodada para a manifestação inteira. Com vários ajudantes, distribuir essa ação entre eles.
- Cada resultado ativo paga Consumo ou Consumo Contínuo no intervalo registrado. Manter a criatura pode exigir Reserva separada.
- A ação independente usa a potência integral do modelo equivalente; aplicam-se Intensidade, reduções por arma/resistência e pagamentos. Melhorar potência/função exige o Aprimoramento correspondente, sem pagar novamente pelo mesmo benefício.
- Ajudantes não criam outros ajudantes, não copiam reservas e não reiniciam ações ao serem desfeitos e recriados.

## Estruturas

Estruturas começam com RD 0 e PV do modelo de Barreira. Reforço, reparo ou ataques adicionais exigem o resultado correspondente, sem cobrar duas vezes pelo mesmo efeito. Geometria física, obstáculos e destruição continuam relevantes.

## Relação com design e automação

- PENPOT-079 descreve PI reservado como comprometimento indisponível para outros gastos e alerta para não descontar a reserva novamente de um saldo que já representa energia livre. PENPOT-135 registra recurso, quantidade e momento de pagamento e afirma que criar/editar Técnica não executa o pagamento.
- PENPOT-153 veda desconto em Espaços para Automática e Ação Independente; isso é evidência de orçamento de construção, não uma autorização para automatizar sua execução.
- PENPOT-082 e PENPOT-086 distinguem cadastrar/consultar uma Técnica de executar seu efeito. A ficha ainda não tem fluxo aprovado de invocação/turnos independentes.
- Os tipos de passiva e parâmetros de criação são candidatos a `STRUCTURED_DATA`; pagamentos, gatilhos, ações e limites de sessão são candidatos a `SESSION_STATE`. A fórmula de metade do equivalente ativo e a ação independente não viram automação genérica apenas por estarem no livro.
- Não inferir comportamento a partir de aparência, nome, número de membros ou quantidade de criaturas. Não conceder turnos ou reservas independentes por conveniência de interface.

## Rastreabilidade

- Livro: BOOK-035; §4.13, pp. 76–77.
- Penpot: PENPOT-079, PENPOT-082, PENPOT-086, PENPOT-135 e PENPOT-153. IDs `RQ-040`/`RQ-043` citados em comentários são IDs externos do Penpot, não RQs deste repositório.
- SPEC: [SPEC-011](../spec/SPEC-011.md). Catálogo completo de estruturas/criações, estado de sessão e permissões fica pendente de SPEC/RQ específicos.

## Evidência e limites

Texto integral de pp. 76–77 conferido e renderizações visuais revisadas. A p. 76 contém a tabela de passivas e início da seção; p. 77 completa Automática e descreve ajudantes e estruturas. Não foram revalidados o modelo de Barreira ou todos os pagamentos de Técnica referidos nas seções anteriores.
