# Domain

Regras puras futuras: TypeScript sem React, browser, DOM, CSS ou Supabase. Não há cálculos implementados. Cada função exige BR/BOOK/CALC e teste significativo; automação precisa de autorização explícita no design/especificação. Ver ../../docs/DOMAIN_MODEL.md.

Arquitetura alvo: src/core/{access,users,sheets,systems,templates,sharing,permissions,history,trash,content} e src/systems/individualidades/{attributes,skills,talents,techniques,quirks,equipment,progression,rules}. Pastas só com implementação autorizada. APIs públicas por subdomínio; Core não importa systems, nem por barrel. RPG modules podem importar Core; ambos puros. Nenhuma UI/registry React no domain.
