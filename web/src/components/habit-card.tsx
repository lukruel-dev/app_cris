"use client";

import * as React from "react";
import {
  Check,
  ChevronDown,
  Coffee,
  Droplets,
  Dumbbell,
  MessageSquare,
  MonitorOff,
  Moon,
  Smile,
  Timer,
} from "lucide-react";
import {
  MOOD_EMOJIS,
  type HabitConfig,
  type HabitKey,
} from "@/lib/habits";
import { cn } from "@/lib/utils";

const HABIT_ICONS: Record<
  HabitConfig["iconName"],
  React.ComponentType<{ className?: string; style?: React.CSSProperties }>
> = {
  droplets: Droplets,
  coffee: Coffee,
  timer: Timer,
  dumbbell: Dumbbell,
  moon: Moon,
  "monitor-off": MonitorOff,
  smile: Smile,
};

interface HabitCardProps {
  habit: HabitConfig;
  selectedValue: string | null;
  note: string;
  onSelectOption: (habitKey: HabitKey, value: string | null) => void;
  onSaveNote: (habitKey: HabitKey, note: string) => void;
}

export function HabitCard({
  habit,
  selectedValue,
  note,
  onSelectOption,
  onSaveNote,
}: HabitCardProps) {
  const Icon = HABIT_ICONS[habit.iconName];
  const [notesOpen, setNotesOpen] = React.useState(Boolean(note));
  const [draftNote, setDraftNote] = React.useState(note);

  const handleBlur = () => {
    if (draftNote !== note) {
      onSaveNote(habit.key, draftNote);
    }
  };

  return (
    <article className="rounded-2xl border border-subtle bg-card p-4 transition-colors sm:p-5">
      <div className="flex items-start justify-between gap-3">
        <div className="flex items-center gap-3">
          <div
            className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-base border border-subtle"
            style={{ color: habit.accentHex }}
          >
            <Icon className="h-5 w-5" />
          </div>
          <div>
            <h2 className="text-base font-semibold leading-tight text-structure">
              {habit.label}
            </h2>
            <p className="mt-0.5 text-xs text-muted">{habit.description}</p>
          </div>
        </div>

        {selectedValue !== null && (
          <span
            aria-label="Hábito preenchido"
            className="inline-flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-success/15 text-success"
          >
            <Check className="h-3.5 w-3.5" />
          </span>
        )}
      </div>

      {/* 1-tap inline pill options */}
      <div className="mt-4 flex flex-wrap gap-2">
        {habit.options.map((opt) => {
          const isSelected = selectedValue === opt;
          const emoji = habit.key === "mood" ? MOOD_EMOJIS[opt] : undefined;

          return (
            <button
              key={opt}
              type="button"
              onClick={() =>
                onSelectOption(habit.key, isSelected ? null : opt)
              }
              aria-pressed={isSelected}
              className={cn(
                "inline-flex items-center gap-1.5 rounded-full px-3.5 py-1.5 text-xs sm:text-sm transition-colors cursor-pointer",
                isSelected
                  ? "bg-cta text-on-cta font-semibold"
                  : "border border-subtle bg-base/80 text-structure hover:bg-card-hover"
              )}
            >
              {emoji && <span aria-hidden="true">{emoji}</span>}
              <span>{opt}</span>
            </button>
          );
        })}
      </div>

      {/* Expandable optional notes */}
      <div className="mt-3.5 border-t border-subtle/60 pt-2.5">
        <button
          type="button"
          onClick={() => setNotesOpen((prev) => !prev)}
          aria-expanded={notesOpen}
          className="inline-flex items-center gap-1.5 text-xs font-medium text-muted transition-colors hover:text-structure cursor-pointer"
        >
          <MessageSquare className="h-3.5 w-3.5" />
          <span>Observações</span>
          <ChevronDown
            className={cn(
              "h-3.5 w-3.5 transition-transform",
              notesOpen && "rotate-180"
            )}
          />
        </button>

        {notesOpen && (
          <textarea
            value={draftNote}
            onChange={(e) => setDraftNote(e.target.value)}
            onBlur={handleBlur}
            rows={2}
            placeholder={`Anotações sobre ${habit.label.toLowerCase()}...`}
            className="mt-2 w-full resize-none rounded-xl border border-subtle bg-base px-3 py-2 text-sm text-structure placeholder:text-muted/70 focus:border-cta focus:outline-none"
          />
        )}
      </div>
    </article>
  );
}
