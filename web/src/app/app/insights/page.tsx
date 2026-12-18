"use client";

import * as React from "react";
import { useRouter } from "next/navigation";
import {
  AreaChart,
  Area,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
} from "recharts";
import {
  BarChart3,
  Flame,
  TrendingUp,
  CalendarCheck,
  Smile,
} from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import { fetchAllUserEntries } from "@/lib/supabase/habit-service";
import {
  MOOD_EMOJIS,
  countCompletedHabits,
  type HabitEntryData,
} from "@/lib/habits";
import { addDays, formatLocalDate, parseLocalDate } from "@/lib/dates";

type PeriodDays = 7 | 30 | 90;

const PERIOD_OPTIONS: Array<{ value: PeriodDays; label: string }> = [
  { value: 7, label: "7 dias" },
  { value: 30, label: "30 dias" },
  { value: 90, label: "90 dias" },
];

function computeBestStreak(sortedDatesAsc: string[]): number {
  if (sortedDatesAsc.length === 0) return 0;
  let best = 1;
  let current = 1;
  for (let i = 1; i < sortedDatesAsc.length; i++) {
    if (addDays(sortedDatesAsc[i - 1], 1) === sortedDatesAsc[i]) {
      current += 1;
      if (current > best) best = current;
    } else {
      current = 1;
    }
  }
  return best;
}

export default function InsightsPage() {
  const router = useRouter();
  const todayStr = React.useMemo(() => formatLocalDate(new Date()), []);

  const [entriesByDate, setEntriesByDate] = React.useState<
    Record<string, HabitEntryData>
  >({});
  const [period, setPeriod] = React.useState<PeriodDays>(30);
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

        const entries = await fetchAllUserEntries(user.id);
        if (active) {
          setEntriesByDate(entries);
        }
      } catch (err) {
        if (active) {
          setErrorMsg(
            err instanceof Error
              ? err.message
              : "Não foi possível carregar os insights."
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
  }, [router]);

  const {
    chartData,
    avgPoints,
    bestStreak,
    registeredDays,
    moodBreakdown,
    totalMoodEntries,
  } = React.useMemo(() => {
    const startOffset = -(period - 1);
    const dates: string[] = [];
    for (let i = startOffset; i <= 0; i++) {
      dates.push(addDays(todayStr, i));
    }

    const series = dates.map((dateStr) => {
      const entry = entriesByDate[dateStr];
      const parsed = parseLocalDate(dateStr);
      const shortLabel = `${String(parsed.getDate()).padStart(2, "0")}/${String(
        parsed.getMonth() + 1
      ).padStart(2, "0")}`;

      return {
        date: dateStr,
        label: shortLabel,
        points: entry?.points ?? 0,
        completed: entry ? countCompletedHabits(entry) : 0,
      };
    });

    const completedDates = dates.filter((d) => {
      const entry = entriesByDate[d];
      return entry && countCompletedHabits(entry) > 0;
    });

    const totalPoints = series.reduce((sum, item) => sum + item.points, 0);
    const avg =
      completedDates.length > 0
        ? Math.round(totalPoints / completedDates.length)
        : 0;

    const streak = computeBestStreak(completedDates);

    // Mood distribution in period
    const moodCounts: Record<string, number> = {};
    let moodTotal = 0;
    for (const d of dates) {
      const mood = entriesByDate[d]?.mood;
      if (mood) {
        moodCounts[mood] = (moodCounts[mood] ?? 0) + 1;
        moodTotal += 1;
      }
    }

    const moodList = Object.entries(moodCounts)
      .map(([mood, count]) => ({
        mood,
        emoji: MOOD_EMOJIS[mood] ?? "🙂",
        count,
        percentage: moodTotal > 0 ? Math.round((count / moodTotal) * 100) : 0,
      }))
      .sort((a, b) => b.count - a.count);

    return {
      chartData: series,
      avgPoints: avg,
      bestStreak: streak,
      registeredDays: completedDates.length,
      moodBreakdown: moodList,
      totalMoodEntries: moodTotal,
    };
  }, [entriesByDate, period, todayStr]);

  return (
    <div className="min-h-screen bg-base text-structure">
      <div className="mx-auto max-w-5xl px-4 py-6 sm:px-6 lg:px-8 space-y-6">
        {/* Header + Period Selector */}
        <header className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <div className="flex items-center gap-2 text-muted text-xs font-medium uppercase tracking-wider">
              <BarChart3 className="h-4 w-4 text-cta" />
              <span>Análise de Evolução</span>
            </div>
            <h1 className="text-2xl font-bold tracking-tight text-structure mt-1">
              Insights
            </h1>
          </div>

          <div
            role="group"
            aria-label="Selecionar período"
            className="inline-flex rounded-xl border border-subtle bg-card p-1 self-start sm:self-auto"
          >
            {PERIOD_OPTIONS.map((opt) => {
              const active = period === opt.value;
              return (
                <button
                  key={opt.value}
                  type="button"
                  onClick={() => setPeriod(opt.value)}
                  className={`rounded-lg px-3.5 py-1.5 text-xs font-semibold transition-colors cursor-pointer ${
                    active
                      ? "bg-cta text-on-cta"
                      : "text-muted hover:text-structure"
                  }`}
                >
                  {opt.label}
                </button>
              );
            })}
          </div>
        </header>

        {errorMsg && (
          <div className="rounded-2xl border border-red-500/30 bg-red-500/10 px-4 py-3 text-sm text-red-500">
            {errorMsg}
          </div>
        )}

        {/* KPI Cards */}
        <section className="grid grid-cols-1 gap-4 sm:grid-cols-3">
          <div className="rounded-2xl bg-hero p-5 text-on-hero">
            <div className="flex items-center justify-between">
              <span className="text-xs font-medium uppercase tracking-wider opacity-75">
                Média de pontos
              </span>
              <TrendingUp className="h-4 w-4 text-cta" />
            </div>
            <p className="mt-3 text-3xl font-extrabold tabular-nums">
              {loading ? "—" : avgPoints}
            </p>
            <p className="mt-1 text-xs opacity-75">
              pts por dia registrado ({period}d)
            </p>
          </div>

          <div className="rounded-2xl border border-subtle bg-card p-5">
            <div className="flex items-center justify-between">
              <span className="text-xs font-medium uppercase tracking-wider text-muted">
                Melhor streak
              </span>
              <Flame className="h-4 w-4 text-cta" />
            </div>
            <p className="mt-3 text-3xl font-extrabold tabular-nums text-structure">
              {loading ? "—" : bestStreak}
            </p>
            <p className="mt-1 text-xs text-muted">
              dias consecutivos no período
            </p>
          </div>

          <div className="rounded-2xl border border-subtle bg-card p-5">
            <div className="flex items-center justify-between">
              <span className="text-xs font-medium uppercase tracking-wider text-muted">
                Dias registrados
              </span>
              <CalendarCheck className="h-4 w-4 text-cta" />
            </div>
            <p className="mt-3 text-3xl font-extrabold tabular-nums text-structure">
              {loading ? "—" : registeredDays}
              <span className="text-base font-medium text-muted">
                /{period}
              </span>
            </p>
            <p className="mt-1 text-xs text-muted">
              {Math.round((registeredDays / period) * 100)}% de constância
            </p>
          </div>
        </section>

        {/* Daily Points Evolution Chart */}
        <section className="rounded-2xl border border-subtle bg-card p-5">
          <div className="mb-4 flex items-center justify-between">
            <div>
              <h2 className="text-base font-bold text-structure">
                Evolução Diária de Pontos
              </h2>
              <p className="text-xs text-muted">
                Pontuação diária (máximo 100 pts com bônus 7/7)
              </p>
            </div>
          </div>

          {loading ? (
            <div className="h-64 w-full rounded-xl bg-base/60 animate-pulse" />
          ) : (
            <div className="h-64 w-full">
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart
                  data={chartData}
                  margin={{ top: 8, right: 8, left: -20, bottom: 0 }}
                >
                  <defs>
                    <linearGradient
                      id="pointsGradient"
                      x1="0"
                      y1="0"
                      x2="0"
                      y2="1"
                    >
                      <stop
                        offset="5%"
                        stopColor="var(--cta-primary)"
                        stopOpacity={0.35}
                      />
                      <stop
                        offset="95%"
                        stopColor="var(--cta-primary)"
                        stopOpacity={0.02}
                      />
                    </linearGradient>
                  </defs>
                  <CartesianGrid
                    strokeDasharray="3 3"
                    stroke="var(--border-subtle)"
                    vertical={false}
                  />
                  <XAxis
                    dataKey="label"
                    tick={{ fill: "var(--fg-muted)", fontSize: 11 }}
                    tickLine={false}
                    axisLine={false}
                    minTickGap={16}
                  />
                  <YAxis
                    domain={[0, 100]}
                    tick={{ fill: "var(--fg-muted)", fontSize: 11 }}
                    tickLine={false}
                    axisLine={false}
                  />
                  <Tooltip
                    contentStyle={{
                      backgroundColor: "var(--bg-base)",
                      borderColor: "var(--border-subtle)",
                      borderRadius: "12px",
                      color: "var(--fg-structure)",
                      fontSize: "12px",
                    }}
                    formatter={(value) => [`${value} pts`, "Pontuação"]}
                    labelFormatter={(label) => `Dia ${label}`}
                  />
                  <Area
                    type="monotone"
                    dataKey="points"
                    stroke="var(--cta-primary)"
                    strokeWidth={2.5}
                    fill="url(#pointsGradient)"
                    activeDot={{ r: 5, fill: "var(--cta-primary)" }}
                  />
                </AreaChart>
              </ResponsiveContainer>
            </div>
          )}
        </section>

        {/* Mood Distribution Breakdown */}
        <section className="rounded-2xl border border-subtle bg-card p-5">
          <div className="mb-4 flex items-center justify-between">
            <div>
              <h2 className="text-base font-bold text-structure flex items-center gap-2">
                <Smile className="h-4 w-4 text-cta" />
                Distribuição de Humor
              </h2>
              <p className="text-xs text-muted">
                {totalMoodEntries > 0
                  ? `${totalMoodEntries} registros de humor nos últimos ${period} dias`
                  : `Nenhum humor registrado nos últimos ${period} dias`}
              </p>
            </div>
          </div>

          {loading ? (
            <div className="space-y-3">
              {Array.from({ length: 4 }).map((_, i) => (
                <div
                  key={i}
                  className="h-10 rounded-xl bg-base/60 animate-pulse"
                />
              ))}
            </div>
          ) : moodBreakdown.length === 0 ? (
            <div className="rounded-xl border border-subtle bg-base p-6 text-center text-sm text-muted">
              Registre seu humor no checklist diário para visualizar a
              distribuição aqui.
            </div>
          ) : (
            <div className="space-y-3">
              {moodBreakdown.map((item) => (
                <div
                  key={item.mood}
                  className="rounded-xl border border-subtle bg-base p-3"
                >
                  <div className="flex items-center justify-between text-sm">
                    <div className="flex items-center gap-2 font-semibold text-structure">
                      <span className="text-lg">{item.emoji}</span>
                      <span>{item.mood}</span>
                    </div>
                    <div className="flex items-center gap-2 text-xs font-mono text-muted">
                      <span>
                        {item.count} {item.count === 1 ? "dia" : "dias"}
                      </span>
                      <span className="font-bold text-structure">
                        {item.percentage}%
                      </span>
                    </div>
                  </div>
                  <div className="mt-2 h-2 w-full overflow-hidden rounded-full bg-card">
                    <div
                      className="h-full rounded-full bg-cta transition-all duration-300"
                      style={{ width: `${item.percentage}%` }}
                    />
                  </div>
                </div>
              ))}
            </div>
          )}
        </section>
      </div>
    </div>
  );
}
