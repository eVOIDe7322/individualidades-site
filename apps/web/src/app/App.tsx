import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { createBrowserRouter, RouterProvider, Route, Routes } from "react-router";
import { lazy, Suspense } from "react";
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

function ApplicationRoutes() { return (        <AuthProvider>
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
        </AuthProvider>); }

const router = createBrowserRouter([{ path: "*", element: <ApplicationRoutes /> }]);

export function App() { return <QueryClientProvider client={queryClient}><RouterProvider router={router} /></QueryClientProvider>; }
