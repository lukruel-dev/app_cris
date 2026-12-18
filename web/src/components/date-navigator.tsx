"use client";

import { ChevronLeft, ChevronRight, RotateCcw } from "lucide-react";
import { addDays, formatDisplayDate } from "@/lib/dates";

interface DateNavigatorProps {
  selectedDate: string;
  todayStr: string;
  onSelectDate: (date: string) => void;
}

export function DateNavigator({
  selectedDate,
  todayStr,
  onSelectDate,
}: DateNavigatorProps) {
  const isToday = selectedDate === todayStr;
  const isFutureOrToday = selectedDate >= todayStr;

  return (
    <div className="space-y-2">
      <div className="flex items-center justify-between gap-2 rounded-2xl border border-subtle bg-card p-1.5">
        <button
          type="button"
          onClick={() => onSelectDate(addDays(selectedDate, -1))}
          aria-label="Dia anterior"
          className="inline-flex h-9 w-9 shrink-0 items-center justify-center rounded-xl border border-subtle bg-base text-structure transition-colors hover:bg-card-hover cursor-pointer"
        >
          <ChevronLeft className="h-4 w-4" />
        </button>

        <h1 className="min-w-0 flex-1 truncate text-center text-sm font-semibold tracking-tight text-structure sm:text-[1rem] sm:leading-6">
          {formatDisplayDate(selectedDate, todayStr)}
        </h1>

        <button
          type="button"
          onClick={() => onSelectDate(addDays(selectedDate, 1))}
          disabled={isFutureOrToday}
          aria-label="Próximo dia"
          className="inline-flex h-9 w-9 shrink-0 items-center justify-center rounded-xl border border-subtle bg-base text-structure transition-colors hover:bg-card-hover disabled:cursor-not-allowed disabled:opacity-40 cursor-pointer"
        >
          <ChevronRight className="h-4 w-4" />
        </button>
      </div>

      {!isToday && (
        <div className="flex justify-center">
          <button
            type="button"
            onClick={() => onSelectDate(todayStr)}
            className="inline-flex items-center gap-1.5 rounded-full bg-cta px-3.5 py-1 text-xs font-semibold text-on-cta transition-colors hover:bg-cta-hover cursor-pointer"
          >
            <RotateCcw className="h-3 w-3" />
            Voltar para hoje
          </button>
        </div>
      )}
    </div>
  );
}
