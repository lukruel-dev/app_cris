import { describe, it, expect } from "vitest";
import {
  formatLocalDate,
  addDays,
  formatDisplayDate,
  getWeekDateRange,
} from "../dates";
import {
  createEmptyEntry,
  calculateDailyPoints,
  calculateStreak,
  calculateWeeklyProgress,
  HABITS_CONFIG,
} from "../habits";

describe("dates utilities", () => {
  it("formats local date without UTC shift", () => {
    const lateNight = new Date(2026, 11, 18, 23, 55, 0);
    expect(formatLocalDate(lateNight)).toBe("2026-12-18");
  });

  it("adds and subtracts days accurately across month boundary", () => {
    expect(addDays("2026-03-01", -1)).toBe("2026-02-28");
    expect(addDays("2026-12-31", 1)).toBe("2027-01-01");
  });

  it("formats Hoje and Ontem labels", () => {
    expect(formatDisplayDate("2026-12-18", "2026-12-18")).toContain("Hoje —");
    expect(formatDisplayDate("2026-12-17", "2026-12-18")).toContain("Ontem —");
  });

  it("returns 7-day Sunday-to-Saturday week range", () => {
    const week = getWeekDateRange("2026-12-18");
    expect(week).toHaveLength(7);
    expect(week[0]).toBe("2026-12-13");
    expect(week[6]).toBe("2026-12-19");
  });
});

describe("habits domain logic", () => {
  it("has all 7 core habits configured", () => {
    expect(HABITS_CONFIG).toHaveLength(7);
  });

  it("calculates 0 for empty entry, 10 per habit, and 100 for 7/7", () => {
    const entry = createEmptyEntry("2026-12-18");
    expect(calculateDailyPoints(entry)).toBe(0);

    entry.water = "2L a 3L";
    entry.coffee = "1-2 xícaras";
    expect(calculateDailyPoints(entry)).toBe(20);

    entry.fasting = "16h";
    entry.exercise = "30min";
    entry.sleep = "7h-8h";
    entry.screen_hygiene = "1h antes";
    entry.mood = "Motivado";
    expect(calculateDailyPoints(entry)).toBe(100);
  });

  it("preserves streak when yesterday is logged and today is not yet logged", () => {
    const dates = ["2026-12-15", "2026-12-16", "2026-12-17"];
    expect(calculateStreak(dates, "2026-12-18")).toBe(3);
  });

  it("resets streak when a full day is missed", () => {
    const dates = ["2026-12-15", "2026-12-16"];
    expect(calculateStreak(dates, "2026-12-18")).toBe(0);
  });

  it("calculates weekly progress percentage", () => {
    const e1 = createEmptyEntry("2026-12-13");
    e1.water = "1L a 2L";
    const e2 = createEmptyEntry("2026-12-18");
    e2.mood = "Feliz";

    const progress = calculateWeeklyProgress(
      { "2026-12-13": e1, "2026-12-18": e2 },
      "2026-12-18",
      7
    );
    expect(progress.completedDays).toBe(2);
    expect(progress.percentage).toBe(29);
  });
});
