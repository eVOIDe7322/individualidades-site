import { useLayoutEffect, useRef } from "react";
import { Link } from "react-router";
import { getSupabaseClient } from "../../authentication";
import { exchangeNativeSheet, exchangeSheet, isSheetRequest, sheetChannel } from "./simplified-sheet-bridge";
import documentHtml from "./simplified-sheet.html?raw";
import styles from "./SimplifiedSheetPage.module.css";

export const simplifiedSheetTemplateVersion = "49beeba3-cbe6-426b-9d79-f6bac47f798f";

type SaveStatus = "saved" | "dirty" | "saving" | "error" | "conflict";
type Props = {
  userId: string;
  sheetId?: string;
  sheetName?: string;
  canEdit?: boolean;
  preview?: boolean;
  onSaveStatus?: (status: SaveStatus) => void;
};

export function SimplifiedSheetPage({ userId, sheetId, sheetName, canEdit = true, preview = false, onSaveStatus }: Props) {
  const frame = useRef<HTMLIFrameElement>(null);

  useLayoutEffect(() => {
    const client = getSupabaseClient();
    let active = true;

    async function receive(event: MessageEvent<unknown>) {
      const source = frame.current?.contentWindow;
      if (!source || event.source !== source || event.origin !== "null") return;
      const data = event.data;
      if (data && typeof data === "object" && "channel" in data && data.channel === sheetChannel
        && "operation" in data && data.operation === "status" && "status" in data) {
        const status = data.status;
        if (!preview && sheetId && (status === "dirty" || status === "saving" || status === "saved"
          || status === "error" || status === "conflict")) onSaveStatus?.(status);
        return;
      }
      if (!isSheetRequest(event.data)) return;

      const request = event.data;
      try {
        if (preview) {
          if (request.operation !== "read") throw new Error("A prévia é somente para consulta.");
          source.postMessage({ channel: sheetChannel, id: request.id, revision: 0, data: null }, "*");
          return;
        }
        const session = await client?.auth.getSession();
        if (!client || session?.error || session?.data.session?.user.id !== userId) throw new Error("Entre novamente no Fichas.");
        const access = await client.rpc("current_user_access");
        if (access.error || access.data !== true) throw new Error("Sua conta precisa de acesso ao Fichas.");
        if (!active) return;
        if (sheetId && request.operation === "write" && !canEdit) throw new Error("Esta ficha está disponível para leitura.");

        const result = sheetId ? await exchangeNativeSheet(client, sheetId, request) : await exchangeSheet(client, userId, request);
        if (active) {

          source.postMessage({ channel: sheetChannel, id: request.id, ...result }, "*");
        }
      } catch (error) {
        const message = error instanceof Error ? error.message : "Não foi possível acessar as fichas na nuvem.";
        if (active) {

          source.postMessage({ channel: sheetChannel, id: request.id, error: message }, "*");
        }
      }
    }

    window.addEventListener("message", receive);
    return () => {
      active = false;
      window.removeEventListener("message", receive);
    };
  }, [userId, sheetId, canEdit, preview, onSaveStatus]);

  // Escape markup before inserting a player-provided name in the embedded document.
  const presentation = JSON.stringify({ id: sheetId ?? null, name: sheetName ?? "", canEdit, preview }).replaceAll("<", "\\u003c");
  const html = documentHtml.replace("__FICHAS_PRESENTATION__", () => presentation)
    .replace("__FICHAS_PARENT_ORIGIN__", () => JSON.stringify(window.location.origin));

  return <div className={styles["page"]}>
    {!sheetId && !preview && <header className={styles["header"]}>
      <Link to="/templates/">Voltar aos modelos</Link>
      <span>Individualidades · Versão simplificada</span>
    </header>}
    <iframe
      ref={frame}
      className={styles["frame"]}
      sandbox="allow-scripts allow-modals allow-downloads"
      title="Ficha simplificada de Individualidades"
      srcDoc={html}
    />
  </div>;
}
