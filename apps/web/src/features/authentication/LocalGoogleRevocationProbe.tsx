import { useState } from "react";
import { getSupabaseClient } from "./supabase";

// RQ-003 LOCAL integration harness only. App.tsx exposes it only under import.meta.env.DEV.
export function LocalGoogleRevocationProbe() {
  const [status, setStatus] = useState("Aguardando execução.");
  const [busy, setBusy] = useState(false);

  const run = async () => {
    setBusy(true);
    setStatus("Executando teste local. Aguarde...");
    try {
      const client = getSupabaseClient();
      if (!client) throw new Error("Cliente Supabase local não está configurado.");
      const { data: sessionData, error: sessionError } = await client.auth.getSession();
      if (sessionError || !sessionData.session) throw new Error("Entre pelo Google antes de executar este teste.");
      const response = await fetch("http://127.0.0.1:3211/session", {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ accessToken: sessionData.session.access_token }),
        cache: "no-store",
      });
      const result = await response.json() as { result?: string; checks?: string[]; error?: string };
      if (!response.ok || result.result !== "PASS") throw new Error(result.error ?? "O teste local não passou.");
      setStatus(`Concluído: ${result.checks?.length ?? 0} verificações passaram. O acesso local foi restaurado; pode fechar esta aba.`);
    } catch (error) {
      setStatus(error instanceof Error ? error.message : "Falha no teste local.");
    } finally {
      setBusy(false);
    }
  };

  return (
    <main style={{ maxWidth: 680, margin: "12vh auto", padding: 24, fontFamily: "system-ui, sans-serif" }}>
      <h1>Verificação local de acesso</h1>
      <p>Teste temporário do RQ-003. Revoga e restaura o acesso somente no Supabase LOCAL para confirmar que o JWT Google não mantém acesso à Data API.</p>
      <p>Não mostra nem envia o token para fora deste computador. Não execute se esta página não estiver em 127.0.0.1:5173.</p>
      <button type="button" disabled={busy} onClick={() => void run()}>
        {busy ? "Executando…" : "Executar teste local"}
      </button>
      <p role="status" aria-live="polite">{status}</p>
    </main>
  );
}
