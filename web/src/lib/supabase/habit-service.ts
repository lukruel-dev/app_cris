import { createClient } from "./client";
import {
  calculateDailyPoints,
  calculateStreak,
  countCompletedHabits,
  createEmptyEntry,
  type HabitEntryData,
} from "../habits";
import { evaluateUnlockedAchievements } from "../achievements";
import { formatLocalDate } from "../dates";

export async function fetchAllUserEntries(
  userId: string
): Promise<Record<string, HabitEntryData>> {
  const supabase = createClient();
  const { data, error } = await supabase
    .from("habit_entries")
    .select("*")
    .eq("user_id", userId)
    .order("entry_date", { ascending: false });

  if (error) throw error;

  const map: Record<string, HabitEntryData> = {};
  for (const row of data ?? []) {
    map[row.entry_date] = {
      entry_date: row.entry_date,
      water: row.water,
      coffee: row.coffee,
      fasting: row.fasting,
      exercise: row.exercise,
      sleep: row.sleep,
      screen_hygiene: row.screen_hygiene,
      mood: row.mood,
      notes: (row.notes as HabitEntryData["notes"]) ?? {},
      points: row.points ?? 0,
    };
  }
  return map;
}

export async function upsertHabitEntry(
  userId: string,
  entry: HabitEntryData
): Promise<HabitEntryData> {
  const supabase = createClient();
  const points = calculateDailyPoints(entry);
  const payload = {
    user_id: userId,
    entry_date: entry.entry_date,
    water: entry.water,
    coffee: entry.coffee,
    fasting: entry.fasting,
    exercise: entry.exercise,
    sleep: entry.sleep,
    screen_hygiene: entry.screen_hygiene,
    mood: entry.mood,
    notes: entry.notes ?? {},
    points,
    updated_at: new Date().toISOString(),
  };

  const { error } = await supabase
    .from("habit_entries")
    .upsert(payload, { onConflict: "user_id,entry_date" });

  if (error) throw error;
  return { ...entry, points };
}

export async function syncUserAchievements(
  userId: string,
  entriesByDate: Record<string, HabitEntryData>
): Promise<string[]> {
  const supabase = createClient();
  const completedDates = Object.values(entriesByDate)
    .filter((e) => countCompletedHabits(e) > 0)
    .map((e) => e.entry_date);

  const todayStr = formatLocalDate(new Date());
  const currentStreak = calculateStreak(completedDates, todayStr);
  const totalDays = completedDates.length;
  const totalPoints = Object.values(entriesByDate).reduce(
    (sum, e) => sum + (e.points || 0),
    0
  );

  const shouldUnlock = evaluateUnlockedAchievements({
    currentStreak,
    totalDays,
    totalPoints,
  });

  if (shouldUnlock.length === 0) return [];

  const { data: existing } = await supabase
    .from("user_achievements")
    .select("achievement_id")
    .eq("user_id", userId);

  const existingIds = new Set((existing ?? []).map((r) => r.achievement_id));
  const newlyUnlocked = shouldUnlock.filter((a) => !existingIds.has(a.id));

  if (newlyUnlocked.length > 0) {
    await supabase.from("user_achievements").upsert(
      newlyUnlocked.map((a) => ({
        user_id: userId,
        achievement_id: a.id,
      })),
      { onConflict: "user_id,achievement_id" }
    );
  }

  return newlyUnlocked.map((a) => a.title);
}

export function getOrCreateEntry(
  entriesByDate: Record<string, HabitEntryData>,
  dateStr: string
): HabitEntryData {
  return entriesByDate[dateStr] ?? createEmptyEntry(dateStr);
}
