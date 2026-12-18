import { describe, it, expect } from "vitest";
import {
  ACHIEVEMENTS,
  evaluateUnlockedAchievements,
  getAchievementProgress,
} from "../achievements";

describe("achievements engine", () => {
  it("unlocks first_step and perfect_week at 7-day streak", () => {
    const unlocked = evaluateUnlockedAchievements({
      currentStreak: 7,
      totalDays: 7,
      totalPoints: 450,
    });
    const ids = unlocked.map((a) => a.id);
    expect(ids).toContain("first_step");
    expect(ids).toContain("perfect_week");
    expect(ids).not.toContain("consistent");
  });

  it("computes clamped progress percentage", () => {
    const consistent = ACHIEVEMENTS.find((a) => a.id === "consistent")!;
    const progress = getAchievementProgress(consistent, {
      currentStreak: 15,
      totalDays: 15,
      totalPoints: 1000,
    });
    expect(progress).toEqual({ current: 15, target: 30, percentage: 50 });
  });
});
