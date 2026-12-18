"use client";

import * as React from "react";
import { useRouter } from "next/navigation";
import { useTheme } from "next-themes";
import {
  Settings,
  Sun,
  Moon,
  Monitor,
  Target,
  Bell,
  Clock,
  LogOut,
  Check,
  Save,
} from "lucide-react";
import { createClient } from "@/lib/supabase/client";

type ThemeOption = "light" | "dark" | "system";

const THEME_OPTIONS: Array<{
  value: ThemeOption;
  label: string;
  icon: React.ReactNode;
}> = [
  { value: "light", label: "Claro", icon: <Sun className="h-4 w-4" /> },
  { value: "dark", label: "Escuro", icon: <Moon className="h-4 w-4" /> },
  { value: "system", label: "Sistema", icon: <Monitor className="h-4 w-4" /> },
];

const emptySubscribe = () => () => {};

export default function AjustesPage() {
  const router = useRouter();
  const { theme, setTheme } = useTheme();
  const mounted = React.useSyncExternalStore(
    emptySubscribe,
    () => true,
    () => false
  );

  const [userId, setUserId] = React.useState<string | null>(null);
  const [userEmail, setUserEmail] = React.useState<string | null>(null);
  const [weeklyGoal, setWeeklyGoal] = React.useState<number>(7);
  const [reminderTime, setReminderTime] = React.useState<string>("20:00");
  const [notificationPermission, setNotificationPermission] = React.useState<
    NotificationPermission | "unsupported"
  >("default");

  const [loading, setLoading] = React.useState(true);
  const [saving, setSaving] = React.useState(false);
  const [signingOut, setSigningOut] = React.useState(false);
  const [statusMessage, setStatusMessage] = React.useState<{
    type: "success" | "error";
    text: string;
  } | null>(null);

  React.useEffect(() => {
    let active = true;
    async function load() {
      if (active) {
        if (typeof window !== "undefined" && "Notification" in window) {
          setNotificationPermission(Notification.permission);
        } else {
          setNotificationPermission("unsupported");
        }
      }
      try {
        const supabase = createClient();
        const {
          data: { user },
        } = await supabase.auth.getUser();

        if (!user) {
          router.replace("/login");
          return;
        }

        if (active) {
          setUserId(user.id);
          setUserEmail(user.email ?? null);
        }

        const { data: profile, error } = await supabase
          .from("profiles")
          .select("weekly_goal, reminder_time, theme_preference")
          .eq("id", user.id)
          .maybeSingle();

        if (error) throw error;

        if (active && profile) {
          if (
            typeof profile.weekly_goal === "number" &&
            profile.weekly_goal >= 1 &&
            profile.weekly_goal <= 7
          ) {
            setWeeklyGoal(profile.weekly_goal);
          }
          if (profile.reminder_time) {
            setReminderTime(profile.reminder_time);
          }
        }
      } catch (err) {
        if (active) {
          setStatusMessage({
            type: "error",
            text:
              err instanceof Error
                ? err.message
                : "Erro ao carregar preferências.",
          });
        }
      } finally {
        if (active) setLoading(false);
      }
    }
    load();
    return () => {
      active = false;
    };
  }, [router]);

  const handleSavePreferences = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!userId) return;

    setSaving(true);
    setStatusMessage(null);
    try {
      const supabase = createClient();
      const themePref: ThemeOption =
        theme === "light" || theme === "dark" || theme === "system"
          ? theme
          : "system";

      const { error } = await supabase
        .from("profiles")
        .upsert(
          {
            id: userId,
            weekly_goal: weeklyGoal,
            reminder_time: reminderTime,
            theme_preference: themePref,
            updated_at: new Date().toISOString(),
          },
          { onConflict: "id" }
        );

      if (error) throw error;

      setStatusMessage({
        type: "success",
        text: "Preferências salvas com sucesso!",
      });
    } catch (err) {
      setStatusMessage({
        type: "error",
        text:
          err instanceof Error
            ? err.message
            : "Não foi possível salvar suas preferências.",
      });
    } finally {
      setSaving(false);
    }
  };

  const handleTestNotifications = async () => {
    setStatusMessage(null);
    if (typeof window === "undefined" || !("Notification" in window)) {
      setNotificationPermission("unsupported");
      setStatusMessage({
        type: "error",
        text: "Este navegador não suporta notificações.",
      });
      return;
    }

    try {
      const permission = await Notification.requestPermission();
      setNotificationPermission(permission);

      if (permission === "granted") {
        new Notification("Ritmo — Lembrete de Hábitos", {
          body: `Tudo certo! Seus lembretes estão configurados para ${reminderTime}.`,
        });
        setStatusMessage({
          type: "success",
          text: "Permissão concedida e notificação de teste enviada!",
        });
      } else if (permission === "denied") {
        setStatusMessage({
          type: "error",
          text: "Permissão de notificações bloqueada no navegador.",
        });
      }
    } catch {
      setStatusMessage({
        type: "error",
        text: "Erro ao solicitar permissão de notificações.",
      });
    }
  };

  const handleSignOut = async () => {
    setSigningOut(true);
    try {
      const supabase = createClient();
      await supabase.auth.signOut();
      router.push("/login");
      router.refresh();
    } finally {
      setSigningOut(false);
    }
  };

  const activeTheme = mounted ? theme ?? "system" : "system";

  return (
    <div className="min-h-screen bg-base text-structure">
      <div className="mx-auto max-w-3xl px-4 py-6 sm:px-6 lg:px-8 space-y-6">
        {/* Header */}
        <header>
          <div className="flex items-center gap-2 text-muted text-xs font-medium uppercase tracking-wider">
            <Settings className="h-4 w-4 text-cta" />
            <span>Preferências & Conta</span>
          </div>
          <h1 className="text-2xl font-bold tracking-tight text-structure mt-1">
            Ajustes
          </h1>
          {userEmail && (
            <p className="mt-1 text-xs text-muted">
              Conectado como <span className="font-semibold">{userEmail}</span>
            </p>
          )}
        </header>

        {statusMessage && (
          <div
            role="status"
            className={`rounded-2xl border px-4 py-3 text-sm font-medium ${
              statusMessage.type === "success"
                ? "border-success/40 bg-success/10 text-success"
                : "border-red-500/30 bg-red-500/10 text-red-500"
            }`}
          >
            {statusMessage.text}
          </div>
        )}

        {/* Theme Section */}
        <section className="rounded-2xl border border-subtle bg-card p-5 space-y-4">
          <div>
            <h2 className="text-base font-bold text-structure">Aparência</h2>
            <p className="text-xs text-muted">
              Escolha o tema visual do Ritmo
            </p>
          </div>

          <div className="grid grid-cols-3 gap-2.5">
            {THEME_OPTIONS.map((opt) => {
              const isSelected = activeTheme === opt.value;
              return (
                <button
                  key={opt.value}
                  type="button"
                  onClick={() => setTheme(opt.value)}
                  className={`flex items-center justify-center gap-2 rounded-xl border px-3 py-2.5 text-sm font-semibold transition-colors cursor-pointer ${
                    isSelected
                      ? "border-cta bg-cta text-on-cta"
                      : "border-subtle bg-base text-structure hover:bg-card-hover"
                  }`}
                >
                  {opt.icon}
                  <span>{opt.label}</span>
                </button>
              );
            })}
          </div>
        </section>

        {/* Goals & Reminders Form */}
        <form
          onSubmit={handleSavePreferences}
          className="rounded-2xl border border-subtle bg-card p-5 space-y-6"
        >
          {/* Weekly Goal */}
          <div className="space-y-3">
            <div className="flex items-center justify-between">
              <div>
                <h2 className="text-base font-bold text-structure flex items-center gap-2">
                  <Target className="h-4 w-4 text-cta" />
                  Meta Semanal
                </h2>
                <p className="text-xs text-muted">
                  Quantos dias por semana você quer registrar hábitos (1 a 7)
                </p>
              </div>
              <span className="rounded-full bg-hero px-3 py-1 text-xs font-bold text-on-hero tabular-nums">
                {weeklyGoal} {weeklyGoal === 1 ? "dia" : "dias"}
              </span>
            </div>

            <div className="grid grid-cols-7 gap-2">
              {[1, 2, 3, 4, 5, 6, 7].map((num) => {
                const selected = weeklyGoal === num;
                return (
                  <button
                    key={num}
                    type="button"
                    disabled={loading}
                    onClick={() => setWeeklyGoal(num)}
                    className={`flex h-10 items-center justify-center rounded-xl border text-sm font-bold tabular-nums transition-colors cursor-pointer ${
                      selected
                        ? "border-cta bg-cta text-on-cta"
                        : "border-subtle bg-base text-structure hover:bg-card-hover"
                    }`}
                  >
                    {num}
                  </button>
                );
              })}
            </div>
          </div>

          {/* Reminder Time */}
          <div className="space-y-3 border-t border-subtle pt-5">
            <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
              <div>
                <h2 className="text-base font-bold text-structure flex items-center gap-2">
                  <Clock className="h-4 w-4 text-cta" />
                  Horário do Lembrete
                </h2>
                <p className="text-xs text-muted">
                  Horário preferido para sua notificação diária
                </p>
              </div>

              <input
                type="time"
                value={reminderTime}
                disabled={loading}
                onChange={(e) => setReminderTime(e.target.value)}
                aria-label="Horário do lembrete"
                className="rounded-xl border border-subtle bg-base px-3.5 py-2 text-sm font-mono font-semibold text-structure focus:border-cta focus:outline-none"
              />
            </div>
          </div>

          {/* Save Button */}
          <div className="flex justify-end border-t border-subtle pt-4">
            <button
              type="submit"
              disabled={loading || saving}
              className="inline-flex items-center gap-2 rounded-xl bg-cta px-5 py-2.5 text-sm font-bold text-on-cta transition-colors hover:bg-cta-hover disabled:opacity-50 cursor-pointer"
            >
              {saving ? (
                <span>Salvando...</span>
              ) : (
                <>
                  <Save className="h-4 w-4" />
                  <span>Salvar Preferências</span>
                </>
              )}
            </button>
          </div>
        </form>

        {/* Browser Notifications */}
        <section className="rounded-2xl border border-subtle bg-card p-5 space-y-4">
          <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
            <div>
              <h2 className="text-base font-bold text-structure flex items-center gap-2">
                <Bell className="h-4 w-4 text-cta" />
                Notificações do Navegador
              </h2>
              <p className="text-xs text-muted">
                Status atual:{" "}
                <span className="font-semibold text-structure">
                  {notificationPermission === "granted"
                    ? "Permitido"
                    : notificationPermission === "denied"
                    ? "Bloqueado"
                    : notificationPermission === "unsupported"
                    ? "Não suportado"
                    : "Não configurado"}
                </span>
              </p>
            </div>

            <button
              type="button"
              onClick={handleTestNotifications}
              className="inline-flex items-center justify-center gap-2 rounded-xl border border-subtle bg-base px-4 py-2 text-xs font-semibold text-structure transition-colors hover:bg-card-hover cursor-pointer"
            >
              {notificationPermission === "granted" ? (
                <Check className="h-4 w-4 text-success" />
              ) : (
                <Bell className="h-4 w-4 text-cta" />
              )}
              <span>Testar Notificações</span>
            </button>
          </div>
        </section>

        {/* Sign Out */}
        <section className="rounded-2xl border border-subtle bg-card p-5">
          <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
            <div>
              <h2 className="text-base font-bold text-structure">Sessão</h2>
              <p className="text-xs text-muted">
                Encerrar sua sessão atual neste dispositivo
              </p>
            </div>

            <button
              type="button"
              onClick={handleSignOut}
              disabled={signingOut}
              className="inline-flex items-center justify-center gap-2 rounded-xl border border-red-500/30 bg-red-500/10 px-4 py-2 text-xs font-bold text-red-500 transition-colors hover:bg-red-500/20 disabled:opacity-50 cursor-pointer"
            >
              <LogOut className="h-4 w-4" />
              <span>{signingOut ? "Saindo..." : "Sair da conta"}</span>
            </button>
          </div>
        </section>
      </div>
    </div>
  );
}
