import { useLayoutEffect, useRef } from "react";
import { Link } from "react-router";
import { getSupabaseClient } from "../../authentication";
import { exchangeSheet, isSheetRequest, sheetChannel } from "./simplified-sheet-bridge";
import documentHtml from "./simplified-sheet.html?raw";
import styles from "./SimplifiedSheetPage.module.css";

export function SimplifiedSheetPage({ userId }: { userId: string }) {
  const frame = useRef<HTMLIFrameElement>(null);

  useLayoutEffect(() => {
    const client = getSupabaseClient();
    let active = true;

    async function receive(event: MessageEvent<unknown>) {
      const source = frame.current?.contentWindow;
      if (!source || event.source !== source || event.origin !== "null" || !isSheetRequest(event.data)) return;

      const request = event.data;
      try {
        const session = await client?.auth.getSession();
        if (!client || session?.error || session?.data.session?.user.id !== userId) throw new Error("Entre novamente no Fichas.");
        const access = await client.rpc("current_user_access");
        if (access.error || access.data !== true) throw new Error("Sua conta precisa de acesso ao Fichas.");
        if (!active) return;
        const result = await exchangeSheet(client, userId, request);
        if (active) source.postMessage({ channel: sheetChannel, id: request.id, ...result }, "*");
      } catch (error) {
        const message = error instanceof Error ? error.message : "Não foi possível acessar as fichas na nuvem.";
        if (active) source.postMessage({ channel: sheetChannel, id: request.id, error: message }, "*");
      }
    }

    window.addEventListener("message", receive);
    return () => {
      active = false;
      window.removeEventListener("message", receive);
    };
  }, [userId]);

  const html = documentHtml.replace("__FICHAS_PARENT_ORIGIN__", JSON.stringify(window.location.origin));

  return <main className={styles["page"]}>
    <header className={styles["header"]}>
      <Link to="/templates/">Voltar aos modelos</Link>
      <span>Individualidades · Versão simplificada</span>
    </header>
    <iframe
      ref={frame}
      className={styles["frame"]}
      sandbox="allow-scripts allow-modals allow-downloads"
      title="Ficha simplificada de Individualidades"
      srcDoc={html}
    />
  </main>;
}
