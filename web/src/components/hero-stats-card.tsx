"use client";

import { CheckCircle2, Flame, Sparkles } from "lucide-react";
import {
  HABITS_CONFIG,
  calculateStreak,
  calculateWeeklyProgress,
  countCompletedHabits,
  type HabitEntryData,
} from "@/lib/habits";

interface HeroStatsCardProps {
  entry: HabitEntryData;
  entriesByDate: Record<string, HabitEntryData>;
  todayStr: string;
}

export function HeroStatsCard({
  entry,
  entriesByDate,
  todayStr,
}: HeroStatsCardProps) {
  const totalHabits = HABITS_CONFIG.length;
  const completedCount = countCompletedHabits(entry);

  const completedDates = Object.values(entriesByDate)
    .filter((e) => countCompletedHabits(e) > 0)
    .map((e) => e.entry_date);

  const streak = calculateStreak(completedDates, todayStr);
  const weekly = calculateWeeklyProgress(entriesByDate, todayStr);

  return (
    <section
      aria-label="Resumo diário"
      className="rounded-2xl bg-hero p-5 text-on-hero shadow-sm sm:p-6"
    >
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div>
          <p className="text-xs font-medium uppercase tracking-wider opacity-75">
            Pontuação do dia
          </p>
          <div className="mt-1 flex items-baseline gap-2">
            <span className="font-mono text-3xl font-bold tracking-tight sm:text-4xl">
              {entry.points}
            </span>
            <span className="text-sm font-medium opacity-75">/ 100 pts</span>
          </div>
        </div>

        <div className="flex items-center gap-3">
          <div className="flex items-center gap-1.5 rounded-xl bg-white/10 px-3 py-2">
            <CheckCircle2 className="h-4 w-4 text-cta" />
            <span className="font-mono text-sm font-semibold">
              {completedCount}/{totalHabits}
            </span>
            <span className="text-xs opacity-80">hábitos</span>
          </div>

          <div className="flex items-center gap-1.5 rounded-xl bg-white/10 px-3 py-2">
            <Flame className="h-4 w-4 text-amber-400" />
            <span className="font-mono text-sm font-semibold">{streak}</span>
            <span className="text-xs opacity-80">
              {streak === 1 ? "dia" : "dias"}
            </span>
          </div>
        </div>
      </div>

      {completedCount === totalHabits && (
        <div className="mt-3 inline-flex items-center gap-1.5 rounded-full bg-cta/20 px-3 py-1 text-xs font-semibold text-cta">
          <Sparkles className="h-3.5 w-3.5" />
          <span>Dia completo! +30 pts de bônus</span>
        </div>
      )}

      <div className="mt-5">
        <div className="mb-1.5 flex items-center justify-between text-xs">
          <span className="font-medium opacity-80">Progresso semanal</span>
          <span className="font-mono font-semibold">
            {weekly.completedDays}/{weekly.goal} dias ({weekly.percentage}%)
          </span>
        </div>
        <div className="h-2 w-full overflow-hidden rounded-full bg-white/15">
          <div
            className="h-full rounded-full bg-cta transition-all duration-300"
            style={{ width: `${weekly.percentage}%` }}
          />
        </div>
      </div>
    </section>
  );
}
