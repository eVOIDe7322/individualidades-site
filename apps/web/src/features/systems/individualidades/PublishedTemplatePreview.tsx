import { useQuery } from "@tanstack/react-query";
import { readPublishedTemplate } from "./template-authoring-api";
import { templatePreview } from "./template-authoring-model";
import { IndividualidadesSheet } from "./sheet";

export function PublishedTemplatePreview({ versionId, userId, pageId }: { versionId: string; userId: string; pageId: string }) {
  const query = useQuery({ queryKey: ["published-template-content", userId, versionId], queryFn: () => readPublishedTemplate(versionId), retry: false });
  if (query.isPending) return <p role="status">Carregando prévia da versão…</p>;
  if (!query.data) return <p role="alert">Não foi possível carregar o conteúdo desta versão. <button onClick={() => void query.refetch()}>Tentar novamente</button></p>;
  try { const state = templatePreview(query.data.definition, query.data.catalog, query.data.basicAbilities); return <IndividualidadesSheet sheetId={`template-preview-${versionId}`} userId={userId} pageId={pageId} canEdit={false} onSaveStatus={() => undefined} previewData={state} />; }
  catch { return <p role="alert">Uma referência desta versão está indisponível.</p>; }
}
