import { Navigate } from "react-router";
import type { ReactNode } from "react";
import { useAuthState } from "./AuthProvider";
import { AuthLoading } from "./pages";

export function AuthRoute({ children }: { children: ReactNode }) {
  const { loading, session, accessAllowed } = useAuthState();
  if (loading) return <AuthLoading label="Verificando acesso" />;
  if (session) return <Navigate to={accessAllowed ? "/" : "/auth/access-denied"} replace />;
  return children;
}

export function ProtectedRoute({ children }: { children: ReactNode }) {
  const { loading, session, accessAllowed } = useAuthState();
  if (loading) return <AuthLoading label="Verificando acesso" />;
  if (!session) return <Navigate to="/login" replace />;
  if (!accessAllowed) return <Navigate to="/auth/access-denied" replace />;
  return children;
}
