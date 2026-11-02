import { useEffect, useRef, type CSSProperties, type ReactNode } from "react";
import styles from "./ModalDialog.module.css";

export type ModalSize = "compact" | "standard" | "large" | "editor";

const dimensions: Record<ModalSize, CSSProperties> = {
  compact: { width: 640, height: 720 },
  standard: { width: 880, height: 800 },
  large: { width: 1040, height: 896 },
  editor: { width: 1440, height: 960 },
};

/** Shared dialog mechanics and dimensions. The caller owns all visual styling and content. */
export function ModalDialog({
  children,
  className,
  size,
  labelledBy,
  label,
  mode,
  dismissible = true,
  onRequestClose,
}: {
  children: ReactNode;
  className?: string | undefined;
  size: ModalSize;
  labelledBy?: string;
  label?: string;
  mode?: string;
  dismissible?: boolean;
  onRequestClose: () => void;
}) {
  const dialog = useRef<HTMLDialogElement>(null);
  const returnFocus = useRef<HTMLElement | null>(null);

  useEffect(() => {
    const element = dialog.current;
    returnFocus.current = document.activeElement instanceof HTMLElement ? document.activeElement : null;
    if (element && !element.open) element.showModal();
    return () => {
      if (element?.open) element.close();
      queueMicrotask(() => {
        if (returnFocus.current?.isConnected) returnFocus.current.focus();
      });
    };
  }, []);

  return (
    <dialog
      ref={dialog}
      className={`${styles["dialog"]} ${className ?? ""}`.trim()}
      data-size={size}
      data-mode={mode}
      aria-labelledby={labelledBy}
      aria-label={label}
      style={{ ...dimensions[size], maxWidth: "calc(100vw - 32px)", maxHeight: "calc(100dvh - 32px)" }}
      onCancel={event => {
        event.preventDefault();
        if (dismissible) onRequestClose();
      }}
    >
      {children}
    </dialog>
  );
}
