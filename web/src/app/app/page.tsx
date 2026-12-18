"use client";

import * as React from "react";
import { useRouter } from "next/navigation";
import confetti from "canvas-confetti";
import { Trophy, X } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import {
  fetchAllUserEntries,
  getOrCreateEntry,
  syncUserAchievements,
  upsertHabitEntry,
} from "@/lib/supabase/habit-service";
import {
  HABITS_CONFIG,
  calculateDailyPoints,
  countCompletedHabits,
  type HabitEntryData,
  type HabitKey,
} from "@/lib/habits";
import { formatLocalDate } from "@/lib/dates";
import { DateNavigator } from "@/components/date-navigator";
import { HeroStatsCard } from "@/components/hero-stats-card";
import { HabitCard } from "@/components/habit-card";

function fireCelebrationConfetti() {
  confetti({
    particleCount: 70,
    spread: 65,
    origin: { y: 0.7 },
  });
}

export default function AppHomePage() {
  const router = useRouter();
  const [todayStr] = React.useState(() => formatLocalDate(new Date()));
  const [selectedDate, setSelectedDate] = React.useState(todayStr);
  const [userId, setUserId] = React.useState<string | null>(null);
  const [entriesByDate, setEntriesByDate] = React.useState<
    Record<string, HabitEntryData>
  >({});
  const [loading, setLoading] = React.useState(true);
  const [errorMsg, setErrorMsg] = React.useState<string | null>(null);
  const [achievementToast, setAchievementToast] = React.useState<string[]>([]);

  React.useEffect(() => {
    let cancelled = false;

    async function loadData() {
      try {
        const supabase = createClient();
        const {
          data: { user },
          error: authError,
        } = await supabase.auth.getUser();

        if (authError || !user) {
          if (!cancelled) {
            router.replace("/login");
          }
          return;
        }

        if (!cancelled) {
          setUserId(user.id);
        }

        const entries = await fetchAllUserEntries(user.id);
        if (!cancelled) {
          setEntriesByDate(entries);
          setLoading(false);
        }
      } catch (err) {
        if (!cancelled) {
          setErrorMsg(
            err instanceof Error
              ? err.message
              : "Não foi possível carregar seus hábitos."
          );
          setLoading(false);
        }
      }
    }

    loadData();
    return () => {
      cancelled = true;
    };
  }, [router]);

  React.useEffect(() => {
    if (achievementToast.length === 0) return;
    const timer = setTimeout(() => {
      setAchievementToast([]);
    }, 6000);
    return () => clearTimeout(timer);
  }, [achievementToast]);

  const currentEntry = getOrCreateEntry(entriesByDate, selectedDate);

  const persistEntryUpdate = async (
    updatedEntry: HabitEntryData,
    justCompletedAllHabits: boolean
  ) => {
    const nextEntries = {
      ...entriesByDate,
      [selectedDate]: updatedEntry,
    };
    setEntriesByDate(nextEntries);
    setErrorMsg(null);

    if (justCompletedAllHabits) {
      fireCelebrationConfetti();
    }

    if (!userId) return;

    try {
      await upsertHabitEntry(userId, updatedEntry);
      const newlyUnlocked = await syncUserAchievements(userId, nextEntries);
      if (newlyUnlocked.length > 0) {
        if (!justCompletedAllHabits) {
          fireCelebrationConfetti();
        }
        setAchievementToast(newlyUnlocked);
      }
    } catch (err) {
      setErrorMsg(
        err instanceof Error
          ? err.message
          : "Erro ao salvar alteração. Tente novamente."
      );
    }
  };

  const handleSelectOption = (habitKey: HabitKey, value: string | null) => {
    const prevCompleted = countCompletedHabits(currentEntry);
    const draft: HabitEntryData = {
      ...currentEntry,
      [habitKey]: value,
    };
    const updatedEntry: HabitEntryData = {
      ...draft,
      points: calculateDailyPoints(draft),
    };
    const nextCompleted = countCompletedHabits(updatedEntry);
    const justCompletedAllHabits =
      nextCompleted === HABITS_CONFIG.length &&
      prevCompleted < HABITS_CONFIG.length;

    void persistEntryUpdate(updatedEntry, justCompletedAllHabits);
  };

  const handleSaveNote = (habitKey: HabitKey, note: string) => {
    const nextNotes = { ...currentEntry.notes };
    if (note.trim().length > 0) {
      nextNotes[habitKey] = note;
    } else {
      delete nextNotes[habitKey];
    }

    const updatedEntry: HabitEntryData = {
      ...currentEntry,
      notes: nextNotes,
    };

    void persistEntryUpdate(updatedEntry, false);
  };

  return (
    <div className="space-y-5">
      {achievementToast.length > 0 && (
        <div
          role="status"
          aria-live="polite"
          className="fixed top-4 right-4 left-4 z-50 mx-auto flex max-w-md items-start justify-between gap-3 rounded-2xl border border-cta/40 bg-hero p-4 text-on-hero shadow-lg sm:left-auto"
        >
          <div className="flex items-start gap-3">
            <span className="mt-0.5 inline-flex h-8 w-8 shrink-0 items-center justify-center rounded-xl bg-cta text-on-cta">
              <Trophy className="h-4 w-4" />
            </span>
            <div>
              <p className="text-sm font-semibold">
                {achievementToast.length === 1
                  ? "Nova conquista desbloqueada!"
                  : "Novas conquistas desbloqueadas!"}
              </p>
              <p className="mt-0.5 text-xs opacity-85">
                {achievementToast.join(" • ")}
              </p>
            </div>
          </div>
          <button
            type="button"
            onClick={() => setAchievementToast([])}
            aria-label="Fechar aviso"
            className="rounded-lg p-1 opacity-75 transition-opacity hover:opacity-100 cursor-pointer"
          >
            <X className="h-4 w-4" />
          </button>
        </div>
      )}

      <DateNavigator
        selectedDate={selectedDate}
        todayStr={todayStr}
        onSelectDate={setSelectedDate}
      />

      {errorMsg && (
        <div
          role="alert"
          className="rounded-xl border border-red-500/30 bg-red-500/10 px-4 py-3 text-sm text-red-600 dark:text-red-400"
        >
          {errorMsg}
        </div>
      )}

      {loading ? (
        <div className="space-y-4">
          <div className="h-40 animate-pulse rounded-2xl bg-card" />
          {Array.from({ length: 4 }).map((_, idx) => (
            <div
              key={idx}
              className="h-36 animate-pulse rounded-2xl bg-card"
            />
          ))}
        </div>
      ) : (
        <>
          <HeroStatsCard
            entry={currentEntry}
            entriesByDate={entriesByDate}
            todayStr={todayStr}
          />

          <section aria-label="Checklist de hábitos" className="space-y-3.5">
            {HABITS_CONFIG.map((habit) => (
              <HabitCard
                key={`${habit.key}-${selectedDate}`}
                habit={habit}
                selectedValue={currentEntry[habit.key]}
                note={currentEntry.notes[habit.key] ?? ""}
                onSelectOption={handleSelectOption}
                onSaveNote={handleSaveNote}
              />
            ))}
          </section>
        </>
      )}
    </div>
  );
}
