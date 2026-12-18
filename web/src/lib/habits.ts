import { addDays, getWeekDateRange } from "./dates";

export type HabitKey =
  | "water"
  | "coffee"
  | "fasting"
  | "exercise"
  | "sleep"
  | "screen_hygiene"
  | "mood";

export interface HabitConfig {
  key: HabitKey;
  label: string;
  description: string;
  iconName:
    | "droplets"
    | "coffee"
    | "timer"
    | "dumbbell"
    | "moon"
    | "monitor-off"
    | "smile";
  options: readonly string[];
  accentHex: string;
}

export const MOOD_EMOJIS: Record<string, string> = {
  Feliz: "😊",
  Animado: "🤩",
  Calmo: "😌",
  Motivado: "💪",
  Triste: "😢",
  Ansioso: "😰",
  Estressado: "😤",
  Cansado: "😴",
};

export const HABITS_CONFIG: readonly HabitConfig[] = [
  {
    key: "water",
    label: "Água",
    description: "Quantidade de água consumida",
    iconName: "droplets",
    options: ["Menos de 1L", "1L a 2L", "2L a 3L", "Mais de 3L"],
    accentHex: "#42B9EB",
  },
  {
    key: "coffee",
    label: "Café",
    description: "Quantidade de café consumido",
    iconName: "coffee",
    options: ["Nenhum", "1-2 xícaras", "3-4 xícaras", "Mais de 5 xícaras"],
    accentHex: "#B47B4C",
  },
  {
    key: "fasting",
    label: "Jejum",
    description: "Tempo de jejum intermitente",
    iconName: "timer",
    options: ["0h", "12h", "14h", "16h", "18h+"],
    accentHex: "#E59838",
  },
  {
    key: "exercise",
    label: "Exercício",
    description: "Tempo de exercício físico",
    iconName: "dumbbell",
    options: ["Nenhum", "15min", "30min", "1h", "1h30+"],
    accentHex: "#22C55E",
  },
  {
    key: "sleep",
    label: "Sono",
    description: "Horas de sono na noite anterior",
    iconName: "moon",
    options: ["Menos de 6h", "6h-7h", "7h-8h", "Mais de 8h"],
    accentHex: "#8B5CF6",
  },
  {
    key: "screen_hygiene",
    label: "Higiene do Sono",
    description: "Tempo sem telas antes de dormir",
    iconName: "monitor-off",
    options: ["Imediato", "30min antes", "1h antes", "2h+ antes"],
    accentHex: "#14B8A6",
  },
  {
    key: "mood",
    label: "Humor",
    description: "Como você está se sentindo hoje",
    iconName: "smile",
    options: [
      "Feliz",
      "Animado",
      "Calmo",
      "Motivado",
      "Triste",
      "Ansioso",
      "Estressado",
      "Cansado",
    ],
    accentHex: "#EC4899",
  },
] as const;

export type HabitNotes = Partial<Record<HabitKey, string>>;

export interface HabitEntryData {
  entry_date: string;
  water: string | null;
  coffee: string | null;
  fasting: string | null;
  exercise: string | null;
  sleep: string | null;
  screen_hygiene: string | null;
  mood: string | null;
  notes: HabitNotes;
  points: number;
}

export function createEmptyEntry(entryDate: string): HabitEntryData {
  return {
    entry_date: entryDate,
    water: null,
    coffee: null,
    fasting: null,
    exercise: null,
    sleep: null,
    screen_hygiene: null,
    mood: null,
    notes: {},
    points: 0,
  };
}

export function countCompletedHabits(entry: HabitEntryData): number {
  return HABITS_CONFIG.reduce((acc, h) => {
    return acc + (entry[h.key] ? 1 : 0);
  }, 0);
}

/**
 * 10 points per completed habit + 30 bonus points when all 7/7 are filled (max 100).
 */
export function calculateDailyPoints(entry: HabitEntryData): number {
  const completed = countCompletedHabits(entry);
  if (completed === 0) return 0;
  return completed * 10 + (completed === HABITS_CONFIG.length ? 30 : 0);
}

/**
 * Calculates active consecutive streak ending today or yesterday.
 */
export function calculateStreak(
  completedDates: readonly string[],
  todayStr: string
): number {
  const validSet = new Set(completedDates);
  if (validSet.size === 0) return 0;

  let cursor = validSet.has(todayStr) ? todayStr : addDays(todayStr, -1);
  if (!validSet.has(cursor)) return 0;

  let streak = 0;
  while (validSet.has(cursor)) {
    streak += 1;
    cursor = addDays(cursor, -1);
  }
  return streak;
}

export function calculateWeeklyProgress(
  entriesByDate: Record<string, HabitEntryData>,
  referenceDateStr: string,
  weeklyGoal = 7
): { completedDays: number; goal: number; percentage: number } {
  const weekDates = getWeekDateRange(referenceDateStr);
  const completedDays = weekDates.filter((d) => {
    const entry = entriesByDate[d];
    return entry && countCompletedHabits(entry) > 0;
  }).length;

  const safeGoal = Math.max(1, weeklyGoal);
  const percentage = Math.min(100, Math.round((completedDays / safeGoal) * 100));
  return { completedDays, goal: safeGoal, percentage };
}
