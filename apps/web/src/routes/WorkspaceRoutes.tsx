import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Navigate, Route, Routes } from "react-router";
import { getSupabaseClient, useAuthState } from "../features/authentication";
import { SheetEditor, SheetListPage, clearPendingCreation, type SheetRendererDefinition } from "../features/sheets";
import { NewSheetPage, TemplateListPage } from "../features/templates";
import { IndividualidadesSheet, individualidadesSheetPages, OfficialAbilitiesPage } from "../features/systems/individualidades";

const renderers: Readonly<Record<string, SheetRendererDefinition>> = {
  individualidades: {
    pages: individualidadesSheetPages,
    editable: true,
    render: (sheet, pageId, userId, onSaveStatus) => <IndividualidadesSheet sheetId={sheet.sheetId} pageId={pageId} userId={userId} canEdit={sheet.memberRole !== "VIEWER"} onSaveStatus={onSaveStatus} />,
  },
};

export function WorkspaceRoutes() {
  const { session } = useAuthState();
  const [signOutError, setSignOutError] = useState(false);
  const admin = useQuery({ queryKey: ["system-admin", session?.user.id], enabled: Boolean(session), queryFn: async () => {
    const response = await getSupabaseClient()!.rpc("current_user_is_system_admin");
    if (response.error) throw new Error("Perfil indisponível.");
    return response.data === true;
  }, retry: false, refetchInterval: 30000 });
  if (!session) return null;
  const userId = session.user.id;
  async function signOut() {
    try {
      const result = await getSupabaseClient()?.auth.signOut({ scope: "local" });
      if (result?.error) { setSignOutError(true); return; }
      clearPendingCreation(userId, sessionStorage);
    } catch { setSignOutError(true); }
  }
  const identity = { userId, userLabel: session.user.email ?? "Conta", onSignOut: () => { void signOut(); }, isSystemAdmin: admin.isSuccess && admin.data === true, adminLoading: admin.isPending };
  return <>{signOutError && <p role="alert">Não foi possível sair. Tente novamente.</p>}<Routes key={userId}>
    <Route path="/" element={<SheetListPage {...identity} />} />
    <Route path="/sheets" element={<SheetListPage {...identity} />} />
    <Route path="/templates" element={<TemplateListPage {...identity} />} />
    <Route path="/admin/official-abilities" element={<OfficialAbilitiesPage {...identity} />} />
    <Route path="/sheets/new" element={<NewSheetPage {...identity} />} />
    <Route path="/sheets/:sheetId" element={<SheetEditor {...identity} renderers={renderers} />} />
    <Route path="*" element={<Navigate to="/" replace />} />
  </Routes></>;
}
