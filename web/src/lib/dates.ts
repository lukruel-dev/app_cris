/**
 * Local-timezone safe date utilities (avoids UTC shift from toISOString).
 */

export function formatLocalDate(date: Date): string {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, "0");
  const day = String(date.getDate()).padStart(2, "0");
  return `${year}-${month}-${day}`;
}

export function parseLocalDate(dateStr: string): Date {
  const [year, month, day] = dateStr.split("-").map(Number);
  return new Date(year, month - 1, day);
}

export function addDays(dateStr: string, delta: number): string {
  const date = parseLocalDate(dateStr);
  date.setDate(date.getDate() + delta);
  return formatLocalDate(date);
}

const WEEKDAYS_PT = [
  "Domingo",
  "Segunda",
  "Terça",
  "Quarta",
  "Quinta",
  "Sexta",
  "Sábado",
];

export function formatDisplayDate(dateStr: string, todayStr: string): string {
  const date = parseLocalDate(dateStr);
  const weekday = WEEKDAYS_PT[date.getDay()];
  const day = String(date.getDate()).padStart(2, "0");
  const month = String(date.getMonth() + 1).padStart(2, "0");

  if (dateStr === todayStr) {
    return `Hoje — ${weekday}, ${day}/${month}`;
  }
  if (dateStr === addDays(todayStr, -1)) {
    return `Ontem — ${weekday}, ${day}/${month}`;
  }
  return `${weekday}, ${day}/${month}/${date.getFullYear()}`;
}

export function getWeekDateRange(referenceDateStr: string): string[] {
  const ref = parseLocalDate(referenceDateStr);
  const dayOfWeek = ref.getDay(); // 0 = Sunday
  const sunday = new Date(ref);
  sunday.setDate(ref.getDate() - dayOfWeek);

  return Array.from({ length: 7 }, (_, i) => {
    const d = new Date(sunday);
    d.setDate(sunday.getDate() + i);
    return formatLocalDate(d);
  });
}
