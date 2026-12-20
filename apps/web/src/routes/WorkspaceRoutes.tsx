import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Navigate, Route, Routes } from "react-router";
import { getSupabaseClient, useAuthState } from "../features/authentication";
import { SheetEditor, SheetListPage, clearPendingCreation, type SheetRendererDefinition } from "../features/sheets";
import { NewSheetPage, TemplateListPage, TemplateManagementPage, TemplatePreviewPage, CreateTemplatePage, type TemplatePreviewRendererDefinition } from "../features/templates";
import { SimplifiedSheetPage, simplifiedSheetTemplateVersion, TemplateAuthoringPage, PublishedTemplatePreview, IndividualidadesSheet, individualidadesSheetPages, OfficialAbilitiesPage } from "../features/systems/individualidades";
import { UserInvitationsPage } from "../features/admin";

const renderers: Readonly<Record<string, SheetRendererDefinition>> = {
  individualidades: {
    pages: individualidadesSheetPages,
    editable: true,
    render: (sheet, pageId, userId, onSaveStatus) => <IndividualidadesSheet sheetId={sheet.sheetId} pageId={pageId} userId={userId} canEdit={sheet.memberRole !== "VIEWER"} onSaveStatus={onSaveStatus} />,
  },
};

const templatePreviewRenderers: Readonly<Record<string, TemplatePreviewRendererDefinition>> = {
  individualidades: {
    pages: individualidadesSheetPages,
    render: (template, pageId, userId) => <PublishedTemplatePreview versionId={template.templateVersionId} pageId={pageId} userId={userId} />,
  },
};

const simplifiedPages = [{ id: "ficha", label: "Ficha simplificada" }];

const sheetVersionRenderers: Readonly<Record<string, SheetRendererDefinition>> = {
  [simplifiedSheetTemplateVersion]: {
    pages: simplifiedPages,
    editable: true,
    render: (sheet, _page, userId, onSaveStatus) =>
      <SimplifiedSheetPage key={sheet.sheetId} userId={userId} sheetId={sheet.sheetId} sheetName={sheet.name} canEdit={sheet.memberRole !== "VIEWER"} onSaveStatus={onSaveStatus} />,
  },
};

const templateVersionRenderers: Readonly<Record<string, TemplatePreviewRendererDefinition>> = {
  [simplifiedSheetTemplateVersion]: {
    pages: simplifiedPages,
    render: (_template, _page, userId) => <SimplifiedSheetPage userId={userId} preview />,
  },
};

const versionLabels = { [simplifiedSheetTemplateVersion]: "Simplificada" };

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
  async function switchAccount() {
    try {
      const result = await getSupabaseClient()?.auth.signInWithOAuth({ provider: "google", options: { redirectTo: `${window.location.origin}/auth/callback`, scopes: "openid email profile", queryParams: { prompt: "select_account" } } });
      if (result?.error) setSignOutError(true);
    } catch { setSignOutError(true); }
  }
  const metadata = session.user.user_metadata;
  const email = session.user.email ?? "Conta";
  const userName = [metadata["full_name"], metadata["name"]].find(value => typeof value === "string" && value.trim()) as string | undefined;
  const userPicture = [metadata["avatar_url"], metadata["picture"]].find(value => typeof value === "string" && value.trim()) as string | undefined;
  const isGoogleAccount = session.user.app_metadata["provider"] === "google";
  const identity = { userId, userLabel: email, ...(userName ? { userName } : {}), ...(userPicture ? { userPicture } : {}), isGoogleAccount, onSignOut: () => { void signOut(); }, onSwitchAccount: () => { void switchAccount(); }, isSystemAdmin: admin.isSuccess && admin.data === true, adminLoading: admin.isPending };
  return <>{signOutError && <p role="alert">Não foi possível sair. Tente novamente.</p>}<Routes key={userId}>
    <Route path="/" element={<SheetListPage {...identity} />} />
    <Route path="/sheets" element={<SheetListPage {...identity} />} />
    <Route path="/sheets/shared" element={<SheetListPage {...identity} view="shared" />} />
    <Route path="/templates" element={<TemplateListPage {...identity} versionLabels={versionLabels} />} />
    <Route path="/templates/individualidades-simplificada" element={<SimplifiedSheetPage userId={userId} />} />
    <Route path="/templates/preview/:templateVersionId" element={<TemplatePreviewPage {...identity} renderers={templatePreviewRenderers} versionRenderers={templateVersionRenderers} />} />
    <Route path="/templates/:templateId/versions/:versionId/edit" element={<TemplateAuthoringPage {...identity} />} />
    <Route path="/admin/templates/new" element={<CreateTemplatePage {...identity} />} />
    <Route path="/templates/manage" element={<TemplateManagementPage {...identity} />} />
    <Route path="/admin/official-abilities" element={<OfficialAbilitiesPage {...identity} />} />
    <Route path="/admin/users/invitations" element={<UserInvitationsPage {...identity} />} />
    <Route path="/sheets/new" element={<NewSheetPage {...identity} versionLabels={versionLabels} />} />
    <Route path="/sheets/:sheetId" element={<SheetEditor {...identity} renderers={renderers} versionRenderers={sheetVersionRenderers} />} />
    <Route path="*" element={<Navigate to="/" replace />} />
  </Routes></>;
}
