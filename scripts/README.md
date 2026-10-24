# Ferramentas da fundação

- `node scripts/check-docs.mjs` / `pnpm check`: verificação sem dependências de aplicação; lê links, IDs, fontes e hash. Não valida URLs remotos, semântica RPG, UI, RLS ou aprovação de design.
- `node scripts/trace-penpot.mjs`: atualiza associações de feature/regra/SPEC/épico das notas a partir do contexto dos boards capturados, preservando textos. Triagem inicial, não interpretação final. Após mudar associações, revisar o diff e rodar check; não substitui nova leitura pelo MCP.
- `python scripts/extract-book.py`: extração read-only de texto/outline/PNGs 1–4 em tmp/book; requer PyMuPDF. Nesta tarefa: CPython 3.13.5 e PyMuPDF 2.0 em tmp/pdf-tools via uv; não são dependências da SPA. Para reproduzir, usar ambiente Python isolado com essa versão do pacote. O check documental não depende disso.

Fontes JSON são evidências datadas; nenhuma ferramenta publica no Penpot ou altera o PDF. Extração não gera regra executável ou aprovação. Atualizar o livro exige novo hash e revisão explícita das referências.
