import { useEffect, useState, type FormEvent, type ReactNode } from "react";
import { Link, useNavigate } from "react-router";
import classStyles from "./pages.module.css";
import { getSupabaseClient } from "./supabase";

type AuthStyle =
  | "backLink" | "brand" | "card" | "divider" | "error" | "footer" | "frame" | "helper"
  | "inlineLink" | "input" | "intro" | "label" | "notice" | "primaryButton"
  | "primaryLinkButton" | "progress" | "secondaryButton";
const styles = classStyles as unknown as Record<AuthStyle, string>;

function AuthFrame({ children, brand = true }: { children: ReactNode; brand?: boolean }) {
  return (
    <main className={styles.frame}>
      {brand && <a className={styles.brand} href="/login" aria-label="Fichas — início"><span aria-hidden="true">▤</span> Fichas</a>}
      <section className={styles.card}>{children}</section>
      <p className={styles.footer}>Uma plataforma para suas mesas de RPG.</p>
    </main>
  );
}

export function LoginPage() {
  const client = getSupabaseClient();
  const navigate = useNavigate();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [busy, setBusy] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!client || busy) return;
    setBusy(true);
    let error: unknown;
    try {
      ({ error } = await client.auth.signInWithPassword({ email: email.trim(), password }));
    } catch {
      error = true;
    }
    setBusy(false);
    if (error) {
      navigate("/auth/login-failed", { replace: true });
      return;
    }
    navigate("/", { replace: true });
  }

  async function signInWithGoogle() {
    if (!client || busy) return;
    setBusy(true);
    let error: unknown;
    try {
      ({ error } = await client.auth.signInWithOAuth({
        provider: "google",
        options: { redirectTo: `${window.location.origin}/auth/callback`, scopes: "openid email profile" },
      }));
    } catch {
      error = true;
    }
    if (error) {
      setBusy(false);
      navigate("/auth/login-failed", { replace: true });
    }
  }

  return (
    <AuthFrame>
      <h1>Acesse suas fichas</h1>
      <p className={styles.intro}>Entre com sua conta autorizada.</p>
      {!client && <p className={styles.notice} role="status">O acesso ainda não está configurado neste ambiente.</p>}
      <button className={styles.secondaryButton} type="button" onClick={signInWithGoogle} disabled={!client || busy}>
        {busy ? "Aguarde…" : "Continuar com Google"}
      </button>
      <div className={styles.divider}><span>ou</span></div>
      <form onSubmit={submit}>
        <label className={styles.label} htmlFor="email">Email</label>
        <input className={styles.input} id="email" name="email" type="email" autoComplete="username" required value={email} onChange={(event) => setEmail(event.target.value)} />
        <label className={styles.label} htmlFor="password">Senha</label>
        <input className={styles.input} id="password" name="password" type="password" autoComplete="current-password" required value={password} onChange={(event) => setPassword(event.target.value)} />
        <Link className={styles.inlineLink} to="/auth/recovery">Esqueci minha senha</Link>
        <button className={styles.primaryButton} type="submit" disabled={!client || busy}>{busy ? "Verificando…" : "Entrar"}</button>
      </form>
      <p className={styles.helper}>O acesso é concedido pelo administrador.</p>
      <p className={styles.helper}>Não existe cadastro público.</p>
    </AuthFrame>
  );
}

export function AuthCallbackPage() {
  const client = getSupabaseClient();
  const navigate = useNavigate();
  const [done, setDone] = useState(false);
  useEffect(() => {
    if (!client) {
      navigate("/login", { replace: true });
      return;
    }
    let active = true;
    let settled = false;
    const finish = (hasSession: boolean) => {
      if (!active || settled) return;
      settled = true;
      if (hasSession) setDone(true);
      navigate(hasSession ? "/" : "/auth/login-failed", { replace: true });
    };
    const { data: subscription } = client.auth.onAuthStateChange((event, session) => {
      if (event === "INITIAL_SESSION") finish(Boolean(session));
      else if (event === "SIGNED_IN" && session) finish(true);
    });
    return () => {
      active = false;
      subscription.subscription.unsubscribe();
    };
  }, [client, navigate]);
  return <AuthFrame><h1>Verificando acesso</h1><p className={styles.intro}>{done ? "Acesso confirmado." : "Aguarde enquanto confirmamos sua entrada."}</p><div className={styles.progress} role="status" aria-label="Verificando acesso" /></AuthFrame>;
}

export function RecoveryPage() {
  const client = getSupabaseClient();
  const navigate = useNavigate();
  const [email, setEmail] = useState("");
  const [busy, setBusy] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!client || busy) return;
    setBusy(true);
    try {
      await client.auth.resetPasswordForEmail(email.trim(), { redirectTo: `${window.location.origin}/auth/reset-password` });
    } catch {
      // Public acknowledgment remains uniform if the provider is unavailable.
    }
    setBusy(false);
    // Always acknowledge the request the same way; do not expose lookup or delivery results.
    navigate("/auth/recovery-sent", { replace: true });
  }

  return <AuthFrame brand={false}><h1>Recuperar senha</h1><p className={styles.intro}>Informe seu email para receber as instruções.</p><form onSubmit={submit}><label className={styles.label} htmlFor="recovery-email">Email</label><input className={styles.input} id="recovery-email" type="email" autoComplete="email" required value={email} onChange={(event) => setEmail(event.target.value)} /><button className={styles.primaryButton} type="submit" disabled={!client || busy}>{busy ? "Enviando…" : "Enviar instruções"}</button></form><Link className={styles.backLink} to="/login">← Voltar para entrar</Link></AuthFrame>;
}

export function RecoverySentPage() {
  return <AuthFrame brand={false}><h1>Confira sua caixa de entrada</h1><p className={styles.intro}>Se houver uma conta para este endereço, você receberá instruções para recuperar o acesso.</p><Link className={styles.backLink} to="/login">← Voltar para entrar</Link></AuthFrame>;
}

export function ResetPasswordPage() {
  const client = getSupabaseClient();
  const navigate = useNavigate();
  const [valid, setValid] = useState(false);
  const [checked, setChecked] = useState(false);
  const [password, setPassword] = useState("");
  const [confirmation, setConfirmation] = useState("");
  const [failed, setFailed] = useState(false);
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    if (!client) { setChecked(true); return; }
    let active = true;
    void client.auth.getSession().then(({ data }) => {
      if (active) { setValid(Boolean(data.session)); setChecked(true); }
    });
    return () => { active = false; };
  }, [client]);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!client || !valid || busy) return;
    if (password !== confirmation) { setFailed(true); return; }
    setBusy(true);
    setFailed(false);
    let error: unknown;
    try {
      ({ error } = await client.auth.updateUser({ password }));
    } catch {
      error = true;
    }
    setBusy(false);
    if (error) { setValid(false); setFailed(true); return; }
    await client.auth.signOut({ scope: "local" });
    navigate("/auth/password-updated", { replace: true });
  }

  if (!checked) return <AuthFrame><h1>Verificando link</h1><div className={styles.progress} role="status" aria-label="Verificando link" /></AuthFrame>;
  if (!valid) return <AuthFrame><h1>Este link não está disponível</h1><p className={styles.intro}>Solicite novas instruções para recuperar sua senha.</p><Link className={styles.backLink} to="/auth/recovery">Solicitar novo link</Link></AuthFrame>;
  return <AuthFrame><h1>Definir nova senha</h1><p className={styles.intro}>Escolha uma nova senha para concluir a recuperação.</p><form onSubmit={submit}><label className={styles.label} htmlFor="new-password">Nova senha</label><input className={styles.input} id="new-password" type="password" autoComplete="new-password" required value={password} onChange={(event) => setPassword(event.target.value)} /><label className={styles.label} htmlFor="confirm-password">Confirmar nova senha</label><input className={styles.input} id="confirm-password" type="password" autoComplete="new-password" required value={confirmation} onChange={(event) => setConfirmation(event.target.value)} />{failed && <p className={styles.error} role="alert">Não foi possível atualizar a senha. Solicite novas instruções ou tente novamente.</p>}<button className={styles.primaryButton} type="submit" disabled={busy}>{busy ? "Atualizando…" : "Atualizar senha"}</button></form><Link className={styles.backLink} to="/login">← Voltar para entrar</Link></AuthFrame>;
}

export function AuthLoading({ label }: { label: string }) {
  return <AuthFrame><h1>{label}</h1><div className={styles.progress} role="status" aria-label={label} /></AuthFrame>;
}

export function LoginFailedPage() {
  return <AuthFrame><h1>Não foi possível entrar</h1><p className={styles.intro}>Confira os dados e tente novamente.</p><p className={styles.helper}>Se precisar, recupere sua senha na tela de entrada.</p><Link className={styles.primaryLinkButton} to="/login">Voltar para entrar</Link></AuthFrame>;
}

export function AccessDeniedPage() {
  const client = getSupabaseClient();
  const navigate = useNavigate();
  async function leave() {
    await client?.auth.signOut({ scope: "local" });
    navigate("/login", { replace: true });
  }
  return <AuthFrame><h1>Sua conta não possui acesso à plataforma</h1><p className={styles.intro}>Entre em contato com o administrador caso considere isto um erro.</p><button className={styles.secondaryButton} onClick={leave}>Sair</button></AuthFrame>;
}

export function PasswordUpdatedPage() {
  return <AuthFrame><h1>Senha atualizada</h1><p className={styles.intro}>Sua senha foi atualizada. Agora você pode entrar.</p><Link className={styles.primaryLinkButton} to="/login">Voltar para entrar</Link></AuthFrame>;
}
