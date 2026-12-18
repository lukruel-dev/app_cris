"use client";

import * as React from "react";
import { useRouter } from "next/navigation";
import { Trophy, Lock, CheckCircle2, Flame, Calendar, Sparkles } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import { fetchAllUserEntries } from "@/lib/supabase/habit-service";
import {
  ACHIEVEMENTS,
  getAchievementProgress,
  type AchievementTier,
  type UserGamificationStats,
} from "@/lib/achievements";
import { calculateStreak, countCompletedHabits } from "@/lib/habits";
import { formatLocalDate } from "@/lib/dates";

const TIER_CONFIG: Record<
  AchievementTier,
  { label: string; badgeClass: string }
> = {
  bronze: {
    label: "Bronze",
    badgeClass: "bg-amber-700/15 text-amber-700 dark:text-amber-400 border-amber-700/30",
  },
  silver: {
    label: "Prata",
    badgeClass: "bg-slate-400/15 text-slate-600 dark:text-slate-300 border-slate-400/30",
  },
  gold: {
    label: "Ouro",
    badgeClass: "bg-yellow-500/15 text-yellow-700 dark:text-yellow-400 border-yellow-500/30",
  },
  platinum: {
    label: "Platina",
    badgeClass: "bg-cyan-500/15 text-cyan-700 dark:text-cyan-300 border-cyan-500/30",
  },
  diamond: {
    label: "Diamante",
    badgeClass: "bg-violet-500/15 text-violet-700 dark:text-violet-300 border-violet-500/30",
  },
};

export default function ConquistasPage() {
  const router = useRouter();
  const todayStr = React.useMemo(() => formatLocalDate(new Date()), []);

  const [stats, setStats] = React.useState<UserGamificationStats>({
    currentStreak: 0,
    totalDays: 0,
    totalPoints: 0,
  });
  const [unlockedDates, setUnlockedDates] = React.useState<
    Record<string, string>
  >({});
  const [loading, setLoading] = React.useState(true);
  const [errorMsg, setErrorMsg] = React.useState<string | null>(null);

  React.useEffect(() => {
    let active = true;
    async function load() {
      try {
        const supabase = createClient();
        const {
          data: { user },
        } = await supabase.auth.getUser();

        if (!user) {
          router.replace("/login");
          return;
        }

        const [entriesByDate, { data: userAchievements, error: achError }] =
          await Promise.all([
            fetchAllUserEntries(user.id),
            supabase
              .from("user_achievements")
              .select("achievement_id, unlocked_at")
              .eq("user_id", user.id),
          ]);

        if (achError) throw achError;

        const completedDates = Object.values(entriesByDate)
          .filter((e) => countCompletedHabits(e) > 0)
          .map((e) => e.entry_date);

        const currentStreak = calculateStreak(completedDates, todayStr);
        const totalDays = completedDates.length;
        const totalPoints = Object.values(entriesByDate).reduce(
          (sum, e) => sum + (e.points || 0),
          0
        );

        const unlockedMap: Record<string, string> = {};
        for (const row of userAchievements ?? []) {
          unlockedMap[row.achievement_id] = row.unlocked_at;
        }

        if (active) {
          setStats({ currentStreak, totalDays, totalPoints });
          setUnlockedDates(unlockedMap);
        }
      } catch (err) {
        if (active) {
          setErrorMsg(
            err instanceof Error
              ? err.message
              : "Não foi possível carregar suas conquistas."
          );
        }
      } finally {
        if (active) setLoading(false);
      }
    }
    load();
    return () => {
      active = false;
    };
  }, [router, todayStr]);

  const unlockedCount = React.useMemo(() => {
    return ACHIEVEMENTS.filter((ach) => {
      const progress = getAchievementProgress(ach, stats);
      return Boolean(unlockedDates[ach.id]) || progress.percentage >= 100;
    }).length;
  }, [stats, unlockedDates]);

  return (
    <div className="min-h-screen bg-base text-structure">
      <div className="mx-auto max-w-5xl px-4 py-6 sm:px-6 lg:px-8 space-y-6">
        {/* Header */}
        <header>
          <div className="flex items-center gap-2 text-muted text-xs font-medium uppercase tracking-wider">
            <Trophy className="h-4 w-4 text-cta" />
            <span>Marcos & Gamificação</span>
          </div>
          <h1 className="text-2xl font-bold tracking-tight text-structure mt-1">
            Conquistas
          </h1>
        </header>

        {errorMsg && (
          <div className="rounded-2xl border border-red-500/30 bg-red-500/10 px-4 py-3 text-sm text-red-500">
            {errorMsg}
          </div>
        )}

        {/* Hero Summary */}
        <section className="rounded-2xl bg-hero p-5 sm:p-6 text-on-hero">
          <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
            <div>
              <p className="text-xs font-medium uppercase tracking-wider opacity-75">
                Progresso Geral
              </p>
              <h2 className="mt-1 text-2xl sm:text-3xl font-extrabold tabular-nums">
                {loading ? "—" : `${unlockedCount} / ${ACHIEVEMENTS.length}`}{" "}
                <span className="text-[1rem] leading-6 font-medium text-on-hero opacity-80">
                  desbloqueadas
                </span>
              </h2>
            </div>

            <div className="grid grid-cols-3 gap-3 sm:gap-5">
              <div className="rounded-xl bg-base/10 px-3 py-2">
                <div className="flex items-center gap-1 text-[11px] opacity-75">
                  <Flame className="h-3.5 w-3.5 text-cta" />
                  <span>Streak</span>
                </div>
                <p className="mt-0.5 text-lg font-bold tabular-nums">
                  {loading ? "—" : stats.currentStreak}d
                </p>
              </div>
              <div className="rounded-xl bg-base/10 px-3 py-2">
                <div className="flex items-center gap-1 text-[11px] opacity-75">
                  <Calendar className="h-3.5 w-3.5 text-cta" />
                  <span>Dias</span>
                </div>
                <p className="mt-0.5 text-lg font-bold tabular-nums">
                  {loading ? "—" : stats.totalDays}
                </p>
              </div>
              <div className="rounded-xl bg-base/10 px-3 py-2">
                <div className="flex items-center gap-1 text-[11px] opacity-75">
                  <Sparkles className="h-3.5 w-3.5 text-cta" />
                  <span>Pontos</span>
                </div>
                <p className="mt-0.5 text-lg font-bold tabular-nums">
                  {loading ? "—" : stats.totalPoints.toLocaleString("pt-BR")}
                </p>
              </div>
            </div>
          </div>
        </section>

        {/* Achievements Grid */}
        {loading ? (
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {Array.from({ length: 6 }).map((_, i) => (
              <div
                key={i}
                className="h-44 rounded-2xl border border-subtle bg-card animate-pulse"
              />
            ))}
          </div>
        ) : (
          <section className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {ACHIEVEMENTS.map((ach) => {
              const progress = getAchievementProgress(ach, stats);
              const unlockedAt = unlockedDates[ach.id];
              const isUnlocked =
                Boolean(unlockedAt) || progress.percentage >= 100;
              const tierInfo = TIER_CONFIG[ach.tier];

              return (
                <article
                  key={ach.id}
                  className={`flex flex-col justify-between rounded-2xl border p-5 transition-colors ${
                    isUnlocked
                      ? "border-cta/50 bg-card"
                      : "border-subtle bg-card/70 opacity-85"
                  }`}
                >
                  <div>
                    <div className="flex items-start justify-between gap-2">
                      <span
                        className={`inline-flex items-center rounded-full border px-2.5 py-0.5 text-[11px] font-semibold uppercase tracking-wide ${tierInfo.badgeClass}`}
                      >
                        {tierInfo.label}
                      </span>

                      {isUnlocked ? (
                        <span className="inline-flex items-center gap-1 rounded-full bg-cta/15 px-2.5 py-0.5 text-[11px] font-semibold text-cta">
                          <CheckCircle2 className="h-3.5 w-3.5" />
                          Desbloqueada
                        </span>
                      ) : (
                        <span className="inline-flex items-center gap-1 rounded-full bg-base px-2.5 py-0.5 text-[11px] font-medium text-muted border border-subtle">
                          <Lock className="h-3 w-3" />
                          Bloqueada
                        </span>
                      )}
                    </div>

                    <h3 className="mt-3 text-base font-bold text-structure">
                      {ach.title}
                    </h3>
                    <p className="mt-1 text-xs text-muted leading-relaxed">
                      {ach.description}
                    </p>
                  </div>

                  <div className="mt-5">
                    <div className="flex items-center justify-between text-xs font-mono">
                      <span className="text-muted">
                        {progress.current.toLocaleString("pt-BR")} /{" "}
                        {progress.target.toLocaleString("pt-BR")}
                      </span>
                      <span className="font-bold text-structure">
                        {isUnlocked ? "100%" : `${progress.percentage}%`}
                      </span>
                    </div>

                    <div className="mt-1.5 h-2 w-full overflow-hidden rounded-full bg-base border border-subtle">
                      <div
                        className={`h-full rounded-full transition-all duration-300 ${
                          isUnlocked ? "bg-success" : "bg-cta"
                        }`}
                        style={{
                          width: `${isUnlocked ? 100 : progress.percentage}%`,
                        }}
                      />
                    </div>

                    {unlockedAt && (
                      <p className="mt-2 text-[11px] text-muted">
                        Conquistada em{" "}
                        {new Date(unlockedAt).toLocaleDateString("pt-BR")}
                      </p>
                    )}
                  </div>
                </article>
              );
            })}
          </section>
        )}
      </div>
    </div>
  );
}
