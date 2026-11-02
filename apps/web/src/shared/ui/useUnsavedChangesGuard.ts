import { useEffect, useRef } from "react";
import { useBlocker } from "react-router";

/** The router handles links and history; beforeunload covers document exits. */
export function useUnsavedChangesGuard(dirty: boolean) {
  const changed = useRef(dirty); changed.current = dirty;
  const blocker = useBlocker(({ currentLocation, nextLocation }) => changed.current && (currentLocation.pathname !== nextLocation.pathname || currentLocation.search !== nextLocation.search));
  useEffect(() => {
    if (blocker.state !== "blocked") return;
    if (window.confirm("Há alterações não salvas. Sair e descartar essas alterações?")) blocker.proceed();
    else blocker.reset();
  }, [blocker]);
  useEffect(() => {
    const beforeUnload = (event: BeforeUnloadEvent) => { if (changed.current) event.preventDefault(); };
    window.addEventListener("beforeunload", beforeUnload);
    return () => window.removeEventListener("beforeunload", beforeUnload);
  }, []);
}
