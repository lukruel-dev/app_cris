"use client";

import * as React from "react";
import Link from "next/link";
import { RitmoLogo } from "@/components/ritmo-logo";
import { useRouter, useSearchParams } from "next/navigation";
import { ArrowLeft, Loader2, Mail, Lock } from "lucide-react";
import { ThemeToggle } from "@/components/theme-toggle";
import { createClient } from "@/lib/supabase/client";

function translateAuthError(message: string): string {
  const lower = message.toLowerCase();
  if (lower.includes("invalid login credentials")) {
    return "E-mail ou senha incorretos.";
  }
  if (lower.includes("email not confirmed")) {
    return "Confirme seu e-mail antes de entrar.";
  }
  if (lower.includes("user already registered")) {
    return "Este e-mail já está cadastrado. Tente entrar.";
  }
  if (lower.includes("password should be at least")) {
    return "A senha deve ter pelo menos 6 caracteres.";
  }
  if (lower.includes("unable to validate email address")) {
    return "Informe um endereço de e-mail válido.";
  }
  if (lower.includes("rate limit")) {
    return "Muitas tentativas em sequência. Aguarde alguns instantes.";
  }
  return "Não foi possível autenticar. Verifique seus dados e tente novamente.";
}

function LoginForm() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const [mode, setMode] = React.useState<"signin" | "signup">("signin");
  const [email, setEmail] = React.useState("");
  const [password, setPassword] = React.useState("");
  const [loading, setLoading] = React.useState(false);
  const [googleLoading, setGoogleLoading] = React.useState(false);
  const [errorMessage, setErrorMessage] = React.useState<string | null>(() =>
    searchParams.get("error") === "auth"
      ? "Não foi possível concluir o login. Tente novamente."
      : null
  );
  const [infoMessage, setInfoMessage] = React.useState<string | null>(null);

  async function handleGoogleLogin() {
    setErrorMessage(null);
    setInfoMessage(null);
    setGoogleLoading(true);

    try {
      const supabase = createClient();
      const { error } = await supabase.auth.signInWithOAuth({
        provider: "google",
        options: {
          redirectTo: `${window.location.origin}/auth/callback`,
        },
      });

      if (error) {
        setErrorMessage(translateAuthError(error.message));
        setGoogleLoading(false);
      }
    } catch {
      setErrorMessage("Erro ao iniciar login com o Google.");
      setGoogleLoading(false);
    }
  }

  async function handleEmailSubmit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setErrorMessage(null);
    setInfoMessage(null);

    const trimmedEmail = email.trim();
    if (!trimmedEmail || !trimmedEmail.includes("@")) {
      setErrorMessage("Informe um endereço de e-mail válido.");
      return;
    }

    if (password.length < 6) {
      setErrorMessage("A senha deve ter pelo menos 6 caracteres.");
      return;
    }

    setLoading(true);

    try {
      const supabase = createClient();

      if (mode === "signin") {
        const { error } = await supabase.auth.signInWithPassword({
          email: trimmedEmail,
          password,
        });

        if (error) {
          setErrorMessage(translateAuthError(error.message));
          return;
        }

        router.push("/app");
        router.refresh();
      } else {
        const { data, error } = await supabase.auth.signUp({
          email: trimmedEmail,
          password,
          options: {
            emailRedirectTo: `${window.location.origin}/auth/callback`,
          },
        });

        if (error) {
          setErrorMessage(translateAuthError(error.message));
          return;
        }

        if (data.session) {
          router.push("/app");
          router.refresh();
        } else {
          setInfoMessage(
            "Conta criada! Verifique sua caixa de entrada para confirmar o e-mail."
          );
        }
      }
    } catch {
      setErrorMessage("Erro inesperado ao conectar. Tente novamente.");
    } finally {
      setLoading(false);
    }
  }

  function toggleMode() {
    setMode((prev) => (prev === "signin" ? "signup" : "signin"));
    setErrorMessage(null);
    setInfoMessage(null);
  }

  return (
    <div className="min-h-screen flex flex-col bg-base text-structure">
      {/* Top Bar */}
      <header className="mx-auto flex h-16 w-full max-w-5xl items-center justify-between px-4 sm:px-6">
        <Link
          href="/"
          className="inline-flex items-center gap-2 text-sm font-medium text-muted transition-colors hover:text-structure"
        >
          <ArrowLeft className="h-4 w-4" />
          <span>Voltar para o início</span>
        </Link>
        <ThemeToggle />
      </header>

      {/* Auth Card */}
      <main className="flex flex-1 items-center justify-center px-4 py-10">
        <div className="w-full max-w-md rounded-3xl border border-subtle bg-card p-6 shadow-sm sm:p-8">
          <div className="flex flex-col items-center text-center">
            <RitmoLogo className="h-14 w-14 rounded-2xl p-1.5" />
            <h1 className="mt-4 text-2xl font-bold tracking-tight text-structure">
              {mode === "signin" ? "Entrar no Ritmo" : "Criar conta no Ritmo"}
            </h1>
            <p className="mt-1.5 text-sm text-muted">
              {mode === "signin"
                ? "Continue sua sequência diária de saúde e constância."
                : "Comece hoje a acompanhar seus 7 pilares essenciais."}
            </p>
          </div>

          {/* Google OAuth Button */}
          <button
            type="button"
            onClick={handleGoogleLogin}
            disabled={googleLoading || loading}
            className="mt-6 flex h-11 w-full items-center justify-center gap-2.5 rounded-xl border border-subtle bg-base px-4 text-sm font-semibold text-structure transition-colors hover:bg-card-hover disabled:opacity-60 cursor-pointer"
          >
            {googleLoading ? (
              <Loader2 className="h-4 w-4 animate-spin" />
            ) : (
              <svg className="h-4 w-4" viewBox="0 0 24 24" aria-hidden="true">
                <path
                  fill="#4285F4"
                  d="M23.745 12.27c0-.7-.06-1.4-.19-2.07H12v4.51h6.6c-.29 1.52-1.14 2.82-2.4 3.68v3.05h3.88c2.27-2.09 3.665-5.17 3.665-9.17Z"
                />
                <path
                  fill="#34A853"
                  d="M12 24c3.24 0 5.95-1.08 7.93-2.91l-3.88-3.05c-1.08.72-2.45 1.16-4.05 1.16-3.12 0-5.77-2.11-6.72-4.96H1.29v3.14C3.26 21.3 7.31 24 12 24Z"
                />
                <path
                  fill="#FBBC05"
                  d="M5.28 14.24c-.24-.72-.38-1.49-.38-2.24s.14-1.52.38-2.24V6.62H1.29C.47 8.24 0 10.06 0 12s.47 3.76 1.29 5.38l3.99-3.14Z"
                />
                <path
                  fill="#EA4335"
                  d="M12 4.75c1.77 0 3.35.61 4.6 1.8l3.42-3.42C17.95 1.19 15.24 0 12 0 7.31 0 3.26 2.7 1.29 6.62l3.99 3.14c.95-2.85 3.6-4.96 6.72-4.96Z"
                />
              </svg>
            )}
            <span>Continuar com Google</span>
          </button>

          <div className="my-6 flex items-center gap-3">
            <div className="h-px flex-1 bg-subtle" />
            <span className="text-xs font-medium text-muted">ou com e-mail</span>
            <div className="h-px flex-1 bg-subtle" />
          </div>

          {/* Email / Password Form */}
          <form onSubmit={handleEmailSubmit} noValidate className="space-y-4">
            <div>
              <label
                htmlFor="email"
                className="mb-1.5 block text-xs font-semibold text-structure"
              >
                E-mail
              </label>
              <div className="relative">
                <Mail className="pointer-events-none absolute top-1/2 left-3.5 h-4 w-4 -translate-y-1/2 text-muted" />
                <input
                  id="email"
                  name="email"
                  type="email"
                  autoComplete="email"
                  required
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="voce@exemplo.com"
                  className="h-11 w-full rounded-xl border border-subtle bg-base pr-3.5 pl-10 text-sm text-structure placeholder:text-muted/60 focus:border-cta focus:outline-none"
                />
              </div>
            </div>

            <div>
              <label
                htmlFor="password"
                className="mb-1.5 block text-xs font-semibold text-structure"
              >
                Senha
              </label>
              <div className="relative">
                <Lock className="pointer-events-none absolute top-1/2 left-3.5 h-4 w-4 -translate-y-1/2 text-muted" />
                <input
                  id="password"
                  name="password"
                  type="password"
                  autoComplete={mode === "signin" ? "current-password" : "new-password"}
                  required
                  minLength={6}
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="Mínimo de 6 caracteres"
                  className="h-11 w-full rounded-xl border border-subtle bg-base pr-3.5 pl-10 text-sm text-structure placeholder:text-muted/60 focus:border-cta focus:outline-none"
                />
              </div>
            </div>

            {errorMessage && (
              <div
                role="alert"
                className="rounded-xl border border-red-500/30 bg-red-500/10 px-3.5 py-2.5 text-xs font-medium text-red-600 dark:text-red-400"
              >
                {errorMessage}
              </div>
            )}

            {infoMessage && (
              <div
                role="status"
                className="rounded-xl border border-success/30 bg-success/10 px-3.5 py-2.5 text-xs font-medium text-success"
              >
                {infoMessage}
              </div>
            )}

            <button
              type="submit"
              disabled={loading || googleLoading}
              className="flex h-11 w-full items-center justify-center gap-2 rounded-xl bg-cta text-sm font-semibold text-on-cta transition-colors hover:bg-cta-hover disabled:opacity-60 cursor-pointer"
            >
              {loading && <Loader2 className="h-4 w-4 animate-spin" />}
              <span>{mode === "signin" ? "Entrar" : "Criar conta"}</span>
            </button>
          </form>

          {/* Toggle Sign-in / Sign-up */}
          <div className="mt-6 border-t border-subtle pt-5 text-center text-xs text-muted">
            {mode === "signin" ? (
              <>
                Ainda não tem conta?{" "}
                <button
                  type="button"
                  onClick={toggleMode}
                  className="font-semibold text-structure underline-offset-4 hover:underline cursor-pointer"
                >
                  Criar conta
                </button>
              </>
            ) : (
              <>
                Já possui uma conta?{" "}
                <button
                  type="button"
                  onClick={toggleMode}
                  className="font-semibold text-structure underline-offset-4 hover:underline cursor-pointer"
                >
                  Entrar agora
                </button>
              </>
            )}
          </div>
        </div>
      </main>
    </div>
  );
}

export default function LoginPage() {
  return (
    <React.Suspense
      fallback={
        <div className="min-h-screen flex items-center justify-center bg-base text-muted">
          <Loader2 className="h-5 w-5 animate-spin" />
        </div>
      }
    >
      <LoginForm />
    </React.Suspense>
  );
}
