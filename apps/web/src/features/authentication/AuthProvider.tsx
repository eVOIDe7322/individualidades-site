import { createContext, useContext, useEffect, useMemo, useRef, useState, type ReactNode } from "react";
import { useQueryClient } from "@tanstack/react-query";
import type { Session } from "@supabase/supabase-js";
import { getSupabaseClient } from "./supabase";

type AuthState = {
  configured: boolean;
  loading: boolean;
  session: Session | null;
  accessAllowed: boolean;
};

const AuthContext = createContext<AuthState>({
  configured: false,
  loading: true,
  session: null,
  accessAllowed: false,
});

export function AuthProvider({ children }: { children: ReactNode }) {
  const client = getSupabaseClient();
  const queryClient = useQueryClient();
  const lastIdentity = useRef<string | null>(null);
  const [state, setState] = useState<AuthState>({
    configured: Boolean(client), loading: true, session: null, accessAllowed: false,
  });

  useEffect(() => {
    if (!client) {
      setState({ configured: false, loading: false, session: null, accessAllowed: false });
      return;
    }

    let current = true;
    let checkSequence = 0;
    const verify = async (session: Session | null) => {
      const sequence = ++checkSequence;
      const identity = session?.user.id ?? null;
      if (current && lastIdentity.current !== identity) {
        queryClient.clear();
        lastIdentity.current = identity;
      }
      if (!session) {
        if (current) setState({ configured: true, loading: false, session: null, accessAllowed: false });
        return;
      }
      if (current) setState((previous) => {
        const sameAuthorizedUser = previous.session?.user.id === identity && previous.accessAllowed;
        return {
          ...previous,
          configured: true,
          // A token refresh for the current user must not unmount the workspace.
          // Keep it mounted while access is revalidated so open editors and dialogs survive focus changes.
          loading: !sameAuthorizedUser,
          session,
        };
      });
      const { data, error } = await client.rpc("current_user_access");
      if (current && sequence === checkSequence) {
        if (error || data !== true) queryClient.clear();
        setState({
          configured: true,
          loading: false,
          session,
          accessAllowed: !error && data === true,
        });
      }
    };

    void client.auth.getSession().then(({ data }) => verify(data.session));
    const { data: listener } = client.auth.onAuthStateChange((_event, session) => {
      window.setTimeout(() => { void verify(session); }, 0);
    });
    return () => {
      current = false;
      listener.subscription.unsubscribe();
    };
  }, [client, queryClient]);

  const value = useMemo(() => state, [state]);
  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuthState() {
  return useContext(AuthContext);
}
