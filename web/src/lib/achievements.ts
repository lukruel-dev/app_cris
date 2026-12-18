export type AchievementTier =
  | "bronze"
  | "silver"
  | "gold"
  | "platinum"
  | "diamond";

export type AchievementType = "streak" | "total_days" | "total_points";

export interface AchievementDefinition {
  id: string;
  title: string;
  description: string;
  requiredValue: number;
  type: AchievementType;
  tier: AchievementTier;
}

export const ACHIEVEMENTS: readonly AchievementDefinition[] = [
  // Streak milestones
  {
    id: "first_step",
    title: "Primeiro Passo",
    description: "Complete seu primeiro dia de registro",
    requiredValue: 1,
    type: "streak",
    tier: "bronze",
  },
  {
    id: "perfect_week",
    title: "Semana Perfeita",
    description: "Mantenha uma sequência de 7 dias",
    requiredValue: 7,
    type: "streak",
    tier: "silver",
  },
  {
    id: "consistent",
    title: "Consistente",
    description: "Mantenha uma sequência de 30 dias",
    requiredValue: 30,
    type: "streak",
    tier: "gold",
  },
  {
    id: "habit_master",
    title: "Mestre dos Hábitos",
    description: "Mantenha uma sequência de 90 dias",
    requiredValue: 90,
    type: "streak",
    tier: "platinum",
  },
  {
    id: "legendary",
    title: "Lendário",
    description: "Mantenha uma sequência de 365 dias",
    requiredValue: 365,
    type: "streak",
    tier: "diamond",
  },

  // Total days milestones
  {
    id: "explorer",
    title: "Explorador",
    description: "Registre 10 dias no total",
    requiredValue: 10,
    type: "total_days",
    tier: "bronze",
  },
  {
    id: "dedicated",
    title: "Dedicado",
    description: "Registre 50 dias no total",
    requiredValue: 50,
    type: "total_days",
    tier: "silver",
  },
  {
    id: "committed",
    title: "Comprometido",
    description: "Registre 100 dias no total",
    requiredValue: 100,
    type: "total_days",
    tier: "gold",
  },
  {
    id: "veteran",
    title: "Veterano",
    description: "Registre 200 dias no total",
    requiredValue: 200,
    type: "total_days",
    tier: "platinum",
  },

  // Total points milestones
  {
    id: "warming_up",
    title: "Aquecendo",
    description: "Acumule 500 pontos no total",
    requiredValue: 500,
    type: "total_points",
    tier: "bronze",
  },
  {
    id: "centurion",
    title: "Centenário",
    description: "Acumule 2.500 pontos no total",
    requiredValue: 2500,
    type: "total_points",
    tier: "silver",
  },
  {
    id: "champion",
    title: "Campeão",
    description: "Acumule 10.000 pontos no total",
    requiredValue: 10000,
    type: "total_points",
    tier: "gold",
  },
] as const;

export interface UserGamificationStats {
  currentStreak: number;
  totalDays: number;
  totalPoints: number;
}

export function evaluateUnlockedAchievements(
  stats: UserGamificationStats
): AchievementDefinition[] {
  return ACHIEVEMENTS.filter((ach) => {
    if (ach.type === "streak") return stats.currentStreak >= ach.requiredValue;
    if (ach.type === "total_days") return stats.totalDays >= ach.requiredValue;
    return stats.totalPoints >= ach.requiredValue;
  });
}

export function getAchievementProgress(
  achievement: AchievementDefinition,
  stats: UserGamificationStats
): { current: number; target: number; percentage: number } {
  const current =
    achievement.type === "streak"
      ? stats.currentStreak
      : achievement.type === "total_days"
      ? stats.totalDays
      : stats.totalPoints;

  const percentage = Math.min(
    100,
    Math.round((current / achievement.requiredValue) * 100)
  );
  return {
    current: Math.min(current, achievement.requiredValue),
    target: achievement.requiredValue,
    percentage,
  };
}
