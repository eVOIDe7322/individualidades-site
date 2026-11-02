import { createContext } from "react";
import type { IndividualidadesCatalogItem } from "@individualidades/contracts/systems/individualidades";

/** Reuses the module editors with an official-only, author-scoped catalog. */
export const TemplateContentContext = createContext<{ catalogItems: IndividualidadesCatalogItem[] } | null>(null);
