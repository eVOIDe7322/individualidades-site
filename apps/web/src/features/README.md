# Features

Árvore conceitual revisada por ADR-018; criar diretórios somente conforme RQs autorizados. Core: authentication, dashboard, sheets, templates, sharing, permissions, history, trash, library, settings, admin. Sistemas: systems/individualidades/{sheet,equipment,techniques,talents,quirks,progression}. APIs públicas index.ts, sem ciclos/imports internos. Registry de renderers fica na composição src/app; UI específica não é feature global nem shared/ui.
