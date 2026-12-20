import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { createBrowserRouter, RouterProvider, Route, Routes, useLocation } from "react-router";
import { lazy, Suspense, useEffect } from "react";
import {
  AuthProvider,
  AuthRoute,
  ProtectedRoute,
  LocalGoogleRevocationProbe,
  LoginPage,
  RecoveryPage,
  RecoverySentPage,
  ResetPasswordPage,
  AuthCallbackPage,
  LoginFailedPage,
  PasswordUpdatedPage,
  AccessDeniedPage,
} from "../features/authentication";
const WorkspaceRoutes = lazy(() => import("../routes/WorkspaceRoutes").then(m => ({ default: m.WorkspaceRoutes })));

const queryClient = new QueryClient();

const platformName = "Fichas";

function pageTitle(pathname: string) {
  const path = pathname.replace(/\/+$/, "") || "/";
  if (path === "/" || path === "/sheets") return "Minhas fichas";
  if (path === "/sheets/shared") return "Compartilhadas comigo";
  if (path === "/sheets/new") return "Nova ficha";
  if (/^\/sheets\/[^/]+$/.test(path)) return "Ficha";
  if (path === "/templates") return "Templates";
  if (path === "/templates/individualidades-simplificada") return "Ficha simplificada de Individualidades";
  if (path === "/templates/manage") return "Gerenciar templates";
  if (/^\/templates\/preview\/[^/]+$/.test(path)) return "Visualizar template";
  if (/^\/templates\/[^/]+\/versions\/[^/]+\/edit$/.test(path)) return "Editar template";
  if (path === "/admin/templates/new") return "Criar template";
  if (path === "/admin/users/invitations") return "Usuários e acesso";
  if (path === "/admin/official-abilities") return "Habilidades oficiais";
  if (path === "/login") return "Entrar";
  if (path === "/auth/callback") return "Autenticando";
  if (path === "/auth/login-failed") return "Falha ao entrar";
  if (path === "/auth/access-denied") return "Acesso não autorizado";
  if (path === "/auth/recovery") return "Recuperar senha";
  if (path === "/auth/recovery-sent") return "Email enviado";
  if (path === "/auth/reset-password") return "Redefinir senha";
  if (path === "/auth/password-updated") return "Senha atualizada";
  if (path === "/__local-rq003-google-revocation") return "Verificação local de autenticação";
  return "Plataforma de RPG";
}

function RouteDocumentTitle() {
  const { pathname } = useLocation();
  useEffect(() => {
    document.title = `${pageTitle(pathname)} · ${platformName}`;
  }, [pathname]);
  return null;
}

function ApplicationRoutes() {
  return <AuthProvider>
    <RouteDocumentTitle />
    <Routes>
      {import.meta.env.DEV && <Route path="/__local-rq003-google-revocation" element={<LocalGoogleRevocationProbe />} />}
      <Route path="/login" element={<AuthRoute><LoginPage /></AuthRoute>} />
      <Route path="/auth/callback" element={<AuthRoute><AuthCallbackPage /></AuthRoute>} />
      <Route path="/auth/login-failed" element={<AuthRoute><LoginFailedPage /></AuthRoute>} />
      <Route path="/auth/access-denied" element={<AccessDeniedPage />} />
      <Route path="/auth/recovery" element={<AuthRoute><RecoveryPage /></AuthRoute>} />
      <Route path="/auth/recovery-sent" element={<AuthRoute><RecoverySentPage /></AuthRoute>} />
      <Route path="/auth/reset-password" element={<ResetPasswordPage />} />
      <Route path="/auth/password-updated" element={<PasswordUpdatedPage />} />
      <Route path="/*" element={<ProtectedRoute><Suspense fallback={<main role="status">Carregando fichas…</main>}><WorkspaceRoutes /></Suspense></ProtectedRoute>} />
    </Routes>
  </AuthProvider>;
}

const router = createBrowserRouter([{ path: "*", element: <ApplicationRoutes /> }]);

export function App() { return <QueryClientProvider client={queryClient}><RouterProvider router={router} /></QueryClientProvider>; }
