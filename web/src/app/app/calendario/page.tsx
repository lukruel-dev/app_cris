"use client";

import * as React from "react";
import { useRouter } from "next/navigation";
import {
  ChevronLeft,
  ChevronRight,
  Droplets,
  Coffee,
  Timer,
  Dumbbell,
  Moon,
  MonitorOff,
  Smile,
  Calendar as CalendarIcon,
  CheckCircle2,
  Sparkles,
} from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import { fetchAllUserEntries } from "@/lib/supabase/habit-service";
import {
  HABITS_CONFIG,
  MOOD_EMOJIS,
  countCompletedHabits,
  createEmptyEntry,
  type HabitConfig,
  type HabitEntryData,
} from "@/lib/habits";
import { formatDisplayDate, formatLocalDate } from "@/lib/dates";

const WEEKDAY_HEADERS = ["Dom", "Seg", "Ter", "Qua", "Qui", "Sex", "Sáb"];

const MONTH_NAMES_PT = [
  "Janeiro",
  "Fevereiro",
  "Março",
  "Abril",
  "Maio",
  "Junho",
  "Julho",
  "Agosto",
  "Setembro",
  "Outubro",
  "Novembro",
  "Dezembro",
];

function HabitIcon({
  name,
  className,
}: {
  name: HabitConfig["iconName"];
  className?: string;
}) {
  switch (name) {
    case "droplets":
      return <Droplets className={className} />;
    case "coffee":
      return <Coffee className={className} />;
    case "timer":
      return <Timer className={className} />;
    case "dumbbell":
      return <Dumbbell className={className} />;
    case "moon":
      return <Moon className={className} />;
    case "monitor-off":
      return <MonitorOff className={className} />;
    case "smile":
      return <Smile className={className} />;
  }
}

function getIntensityOpacity(completedCount: number): number {
  if (completedCount <= 0) return 0;
  // Scale from 0.18 (1/7) up to 1.0 (7/7)
  return Number((0.15 + (completedCount / 7) * 0.85).toFixed(2));
}

export default function CalendarioPage() {
  const router = useRouter();
  const todayStr = React.useMemo(() => formatLocalDate(new Date()), []);

  const [entriesByDate, setEntriesByDate] = React.useState<
    Record<string, HabitEntryData>
  >({});
  const [loading, setLoading] = React.useState(true);
  const [errorMsg, setErrorMsg] = React.useState<string | null>(null);

  const [viewDate, setViewDate] = React.useState(() => {
    const now = new Date();
    return new Date(now.getFullYear(), now.getMonth(), 1);
  });
  const [selectedDate, setSelectedDate] = React.useState<string>(todayStr);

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
              : "Não foi possível carregar o calendário."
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

  const year = viewDate.getFullYear();
  const month = viewDate.getMonth();

  const calendarCells = React.useMemo(() => {
    const firstDayOfWeek = new Date(year, month, 1).getDay();
    const daysInMonth = new Date(year, month + 1, 0).getDate();

    const cells: Array<{ dateStr: string; dayNumber: number } | null> = [];
    for (let i = 0; i < firstDayOfWeek; i++) {
      cells.push(null);
    }
    for (let d = 1; d <= daysInMonth; d++) {
      const dateStr = formatLocalDate(new Date(year, month, d));
      cells.push({ dateStr, dayNumber: d });
    }
    return cells;
  }, [year, month]);

  const handlePrevMonth = () => {
    setViewDate((prev) => new Date(prev.getFullYear(), prev.getMonth() - 1, 1));
  };

  const handleNextMonth = () => {
    setViewDate((prev) => new Date(prev.getFullYear(), prev.getMonth() + 1, 1));
  };

  const selectedEntry =
    entriesByDate[selectedDate] ?? createEmptyEntry(selectedDate);
  const selectedCompleted = countCompletedHabits(selectedEntry);

  return (
    <div className="min-h-screen bg-base text-structure">
      <div className="mx-auto max-w-5xl px-4 py-6 sm:px-6 lg:px-8 space-y-6">
        {/* Header */}
        <header className="flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <div className="flex items-center gap-2 text-muted text-xs font-medium uppercase tracking-wider">
              <CalendarIcon className="h-4 w-4 text-cta" />
              <span>Histórico Mensal</span>
            </div>
            <h1 className="text-2xl font-bold tracking-tight text-structure mt-1">
              Calendário de Hábitos
            </h1>
          </div>

          <button
            type="button"
            onClick={() => {
              const now = new Date();
              setViewDate(new Date(now.getFullYear(), now.getMonth(), 1));
              setSelectedDate(todayStr);
            }}
            className="self-start sm:self-auto rounded-xl border border-subtle bg-card px-3.5 py-2 text-xs font-semibold text-structure transition-colors hover:bg-card-hover cursor-pointer"
          >
            Ir para Hoje
          </button>
        </header>

        {errorMsg && (
          <div className="rounded-2xl border border-red-500/30 bg-red-500/10 px-4 py-3 text-sm text-red-500">
            {errorMsg}
          </div>
        )}

        <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
          {/* Calendar Card */}
          <section className="lg:col-span-7 rounded-2xl border border-subtle bg-card p-4 sm:p-5">
            {/* Month Navigation */}
            <div className="flex items-center justify-between mb-4">
              <button
                type="button"
                onClick={handlePrevMonth}
                aria-label="Mês anterior"
                className="inline-flex h-9 w-9 items-center justify-center rounded-xl border border-subtle bg-base text-structure transition-colors hover:bg-card-hover cursor-pointer"
              >
                <ChevronLeft className="h-4 w-4" />
              </button>

              <h2 className="text-base font-bold text-structure">
                {MONTH_NAMES_PT[month]} {year}
              </h2>

              <button
                type="button"
                onClick={handleNextMonth}
                aria-label="Próximo mês"
                className="inline-flex h-9 w-9 items-center justify-center rounded-xl border border-subtle bg-base text-structure transition-colors hover:bg-card-hover cursor-pointer"
              >
                <ChevronRight className="h-4 w-4" />
              </button>
            </div>

            {/* Weekday Headers */}
            <div className="grid grid-cols-7 gap-1.5 mb-2">
              {WEEKDAY_HEADERS.map((wd) => (
                <div
                  key={wd}
                  className="py-1 text-center text-[11px] font-semibold uppercase tracking-wider text-muted"
                >
                  {wd}
                </div>
              ))}
            </div>

            {/* Days Grid */}
            {loading ? (
              <div className="grid grid-cols-7 gap-1.5">
                {Array.from({ length: 35 }).map((_, idx) => (
                  <div
                    key={idx}
                    className="aspect-square rounded-xl bg-base/60 animate-pulse"
                  />
                ))}
              </div>
            ) : (
              <div className="grid grid-cols-7 gap-1.5">
                {calendarCells.map((cell, idx) => {
                  if (!cell) {
                    return <div key={`empty-${idx}`} className="aspect-square" />;
                  }

                  const entry = entriesByDate[cell.dateStr];
                  const completed = entry ? countCompletedHabits(entry) : 0;
                  const opacity = getIntensityOpacity(completed);
                  const isSelected = cell.dateStr === selectedDate;
                  const isToday = cell.dateStr === todayStr;

                  return (
                    <button
                      key={cell.dateStr}
                      type="button"
                      onClick={() => setSelectedDate(cell.dateStr)}
                      aria-label={`${cell.dateStr}: ${completed} de 7 hábitos`}
                      className={`relative flex aspect-square flex-col items-center justify-center rounded-xl border transition-all cursor-pointer ${
                        isSelected
                          ? "border-cta ring-2 ring-cta/40 bg-base"
                          : isToday
                          ? "border-structure/40 bg-base"
                          : "border-subtle bg-base/70 hover:bg-card-hover"
                      }`}
                    >
                      {/* Intensity fill layer */}
                      {completed > 0 && (
                        <span
                          aria-hidden="true"
                          className="pointer-events-none absolute inset-1 rounded-lg"
                          style={{
                            backgroundColor: "var(--cta-primary)",
                            opacity: opacity * 0.28,
                          }}
                        />
                      )}

                      <span
                        className={`relative z-10 text-xs sm:text-sm font-semibold tabular-nums ${
                          isSelected
                            ? "text-structure font-bold"
                            : "text-structure"
                        }`}
                      >
                        {cell.dayNumber}
                      </span>

                      {/* Dot indicator */}
                      <div className="relative z-10 mt-1 flex items-center gap-0.5">
                        {completed > 0 ? (
                          <span
                            className="h-1.5 w-1.5 rounded-full"
                            style={{
                              backgroundColor: "var(--cta-primary)",
                              opacity,
                            }}
                          />
                        ) : (
                          <span className="h-1.5 w-1.5 rounded-full bg-subtle" />
                        )}
                        {completed === 7 && (
                          <span
                            className="h-1.5 w-1.5 rounded-full bg-success"
                            title="Dia completo (7/7)"
                          />
                        )}
                      </div>
                    </button>
                  );
                })}
              </div>
            )}

            {/* Intensity Legend */}
            <div className="mt-5 flex flex-wrap items-center justify-between gap-2 border-t border-subtle pt-4 text-xs text-muted">
              <span>Intensidade (0/7 a 7/7)</span>
              <div className="flex items-center gap-1.5">
                <span>0</span>
                {[0, 2, 4, 6, 7].map((count) => (
                  <span
                    key={count}
                    className="h-3.5 w-3.5 rounded border border-subtle"
                    style={{
                      backgroundColor:
                        count === 0 ? "var(--bg-base)" : "var(--cta-primary)",
                      opacity: count === 0 ? 1 : getIntensityOpacity(count),
                    }}
                    title={`${count}/7 hábitos`}
                  />
                ))}
                <span>7</span>
              </div>
            </div>
          </section>

          {/* Selected Day Detail Panel */}
          <aside className="lg:col-span-5 flex flex-col gap-4">
            {/* Summary Banner */}
            <div className="rounded-2xl bg-hero p-5 text-on-hero">
              <div className="flex items-start justify-between gap-3">
                <div>
                  <p className="text-xs font-medium uppercase tracking-wider opacity-75">
                    Detalhes do dia
                  </p>
                  <h3 className="mt-1 text-lg font-bold capitalize">
                    {formatDisplayDate(selectedDate, todayStr)}
                  </h3>
                </div>
                <span className="inline-flex items-center gap-1 rounded-full bg-cta px-3 py-1 text-xs font-bold text-on-cta tabular-nums">
                  <Sparkles className="h-3.5 w-3.5" />
                  {selectedEntry.points} pts
                </span>
              </div>

              <div className="mt-4 flex items-center justify-between text-xs opacity-90">
                <span className="flex items-center gap-1.5">
                  <CheckCircle2 className="h-4 w-4 text-cta" />
                  {selectedCompleted} de {HABITS_CONFIG.length} hábitos concluídos
                </span>
                <span className="font-mono font-semibold">
                  {Math.round((selectedCompleted / HABITS_CONFIG.length) * 100)}%
                </span>
              </div>

              <div className="mt-2 h-2 w-full overflow-hidden rounded-full bg-base/20">
                <div
                  className="h-full rounded-full bg-cta transition-all duration-300"
                  style={{
                    width: `${Math.round(
                      (selectedCompleted / HABITS_CONFIG.length) * 100
                    )}%`,
                  }}
                />
              </div>
            </div>

            {/* 7 Habits Values & Notes */}
            <div className="rounded-2xl border border-subtle bg-card p-4 sm:p-5 space-y-3">
              <h4 className="text-xs font-semibold uppercase tracking-wider text-muted">
                Registros do Dia
              </h4>

              <div className="divide-y divide-subtle">
                {HABITS_CONFIG.map((habit) => {
                  const value = selectedEntry[habit.key];
                  const note = selectedEntry.notes?.[habit.key];
                  const moodEmoji =
                    habit.key === "mood" && value ? MOOD_EMOJIS[value] : null;

                  return (
                    <div key={habit.key} className="py-3 first:pt-1 last:pb-1">
                      <div className="flex items-center justify-between gap-3">
                        <div className="flex items-center gap-2.5">
                          <span
                            className="inline-flex h-8 w-8 items-center justify-center rounded-xl border border-subtle bg-base"
                            style={{ color: habit.accentHex }}
                          >
                            <HabitIcon
                              name={habit.iconName}
                              className="h-4 w-4"
                            />
                          </span>
                          <div>
                            <p className="text-sm font-semibold text-structure">
                              {habit.label}
                            </p>
                          </div>
                        </div>

                        {value ? (
                          <span className="inline-flex items-center gap-1.5 rounded-xl bg-base px-2.5 py-1 text-xs font-semibold text-structure border border-subtle">
                            {moodEmoji && <span>{moodEmoji}</span>}
                            <span>{value}</span>
                          </span>
                        ) : (
                          <span className="text-xs text-muted italic">
                            Não registrado
                          </span>
                        )}
                      </div>

                      {note && note.trim().length > 0 && (
                        <p className="mt-2 ml-10.5 rounded-xl bg-base px-3 py-2 text-xs text-muted border border-subtle">
                          “{note}”
                        </p>
                      )}
                    </div>
                  );
                })}
              </div>
            </div>
          </aside>
        </div>
      </div>
    </div>
  );
}
