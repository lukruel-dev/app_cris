"use client";

import * as React from "react";
import Link from "next/link";
import { RitmoLogo } from "@/components/ritmo-logo";
import {
  ArrowRight,
  Check,
  Coffee,
  Droplets,
  Dumbbell,
  Flame,
  MonitorOff,
  Moon,
  Smile,
  Sparkles,
  Timer,
  Trophy,
} from "lucide-react";
import { ThemeToggle } from "@/components/theme-toggle";
import { HABITS_CONFIG, MOOD_EMOJIS, type HabitConfig, type HabitKey } from "@/lib/habits";

const HABIT_ICONS: Record<HabitConfig["iconName"], React.ComponentType<{ className?: string }>> = {
  droplets: Droplets,
  coffee: Coffee,
  timer: Timer,
  dumbbell: Dumbbell,
  moon: Moon,
  "monitor-off": MonitorOff,
  smile: Smile,
};

const INITIAL_PREVIEW_SELECTIONS: Record<HabitKey, string> = {
  water: "2L a 3L",
  coffee: "1-2 xícaras",
  fasting: "16h",
  exercise: "30min",
  sleep: "7h-8h",
  screen_hygiene: "1h antes",
  mood: "Motivado",
};

export default function HomePage() {
  const [selectedHabitKey, setSelectedHabitKey] = React.useState<HabitKey>("water");
  const [previewSelections, setPreviewSelections] = React.useState<
    Partial<Record<HabitKey, string>>
  >(INITIAL_PREVIEW_SELECTIONS);

  const activeHabit =
    HABITS_CONFIG.find((habit) => habit.key === selectedHabitKey) ?? HABITS_CONFIG[0];

  const completedCount = HABITS_CONFIG.filter((h) => Boolean(previewSelections[h.key])).length;
  const isFullDay = completedCount === HABITS_CONFIG.length;
  const previewPoints =
    completedCount === 0 ? 0 : completedCount * 10 + (isFullDay ? 30 : 0);

  function handleSelectOption(habitKey: HabitKey, option: string) {
    setPreviewSelections((prev) => ({
      ...prev,
      [habitKey]: prev[habitKey] === option ? undefined : option,
    }));
  }

  return (
    <div className="min-h-screen flex flex-col bg-base text-structure">
      {/* Header */}
      <header className="sticky top-0 z-30 border-b border-subtle bg-base/85 backdrop-blur-md">
        <div className="mx-auto flex h-16 max-w-6xl items-center justify-between px-4 sm:px-6">
          <Link
            href="/"
            className="flex items-center gap-2.5 text-structure transition-opacity hover:opacity-85"
          >
            <RitmoLogo className="h-10 w-10" />
            <span className="text-lg font-bold tracking-tight">Ritmo</span>
          </Link>

          <div className="flex items-center gap-3">
            <ThemeToggle />
            <Link
              href="/login"
              className="inline-flex h-9 items-center justify-center rounded-full bg-cta px-4 text-sm font-semibold text-on-cta transition-colors hover:bg-cta-hover"
            >
              Entrar
            </Link>
          </div>
        </div>
      </header>

      <main className="flex-1">
        {/* Hero Section */}
        <section className="mx-auto max-w-6xl px-4 pt-12 pb-16 sm:px-6 sm:pt-20 sm:pb-24">
          <div className="grid items-center gap-12 lg:grid-cols-12 lg:gap-10">
            {/* Editorial Copy */}
            <div className="lg:col-span-6 space-y-6">
              <div className="inline-flex items-center gap-2 rounded-full border border-subtle bg-card px-3.5 py-1.5 text-xs font-medium text-muted">
                <Sparkles className="h-3.5 w-3.5 text-cta" />
                <span>7 pilares essenciais · menos de 30s por dia</span>
              </div>

              <h1 className="text-4xl font-extrabold tracking-tight text-structure sm:text-5xl lg:text-[3.25rem] lg:leading-[1.08]">
                Seu ritmo diário de saúde e constância.
              </h1>

              <p className="max-w-xl text-base leading-relaxed text-muted sm:text-lg">
                Sem planilhas complexas ou notificações invasivas. Registre seus 7 hábitos
                fundamentais em segundos, acompanhe sua sequência ativa e enxergue sua
                evolução real ao longo das semanas.
              </p>

              <div className="flex flex-col gap-3 pt-2 sm:flex-row sm:items-center">
                <Link
                  href="/login"
                  className="inline-flex h-12 items-center justify-center gap-2 rounded-full bg-cta px-7 text-sm font-semibold text-on-cta transition-colors hover:bg-cta-hover"
                >
                  Começar meu ritmo
                  <ArrowRight className="h-4 w-4" />
                </Link>
                <a
                  href="#pilares"
                  className="inline-flex h-12 items-center justify-center rounded-full border border-subtle bg-card px-6 text-sm font-semibold text-structure transition-colors hover:bg-card-hover"
                >
                  Explorar os 7 pilares
                </a>
              </div>

              <div className="grid grid-cols-3 gap-4 border-t border-subtle pt-6 max-w-md">
                <div>
                  <p className="font-mono text-2xl font-bold text-structure">7/7</p>
                  <p className="text-xs text-muted">Pilares diários</p>
                </div>
                <div>
                  <p className="font-mono text-2xl font-bold text-structure">100</p>
                  <p className="text-xs text-muted">Pontos máx./dia</p>
                </div>
                <div>
                  <p className="font-mono text-2xl font-bold text-structure">&lt;30s</p>
                  <p className="text-xs text-muted">Check-in completo</p>
                </div>
              </div>
            </div>

            {/* Interactive Static Preview */}
            <div className="lg:col-span-6">
              <div className="rounded-3xl border border-subtle bg-card p-5 shadow-sm sm:p-6">
                <div className="flex items-center justify-between border-b border-subtle pb-4">
                  <div>
                    <p className="text-xs font-medium uppercase tracking-wider text-muted">
                      Prévia interativa · Hoje
                    </p>
                    <h2 className="mt-0.5 text-lg font-bold text-structure">
                      Checklist Diário
                    </h2>
                  </div>
                  <div className="flex items-center gap-2 rounded-full bg-hero px-3.5 py-1.5 text-on-hero">
                    <span className="font-mono text-sm font-bold">{previewPoints}</span>
                    <span className="text-xs opacity-80">pts</span>
                    <span className="mx-0.5 opacity-40">·</span>
                    <span className="font-mono text-xs font-semibold">
                      {completedCount}/7
                    </span>
                  </div>
                </div>

                {/* 7 Pillars Selector Strip */}
                <div className="mt-4 grid grid-cols-7 gap-1.5 sm:gap-2">
                  {HABITS_CONFIG.map((habit) => {
                    const Icon = HABIT_ICONS[habit.iconName];
                    const isSelected = habit.key === activeHabit.key;
                    const isCompleted = Boolean(previewSelections[habit.key]);

                    return (
                      <button
                        key={habit.key}
                        type="button"
                        onClick={() => setSelectedHabitKey(habit.key)}
                        aria-label={habit.label}
                        className={`relative flex flex-col items-center justify-center gap-1 rounded-xl border py-2.5 px-1 transition-all cursor-pointer ${
                          isSelected
                            ? "border-structure bg-hero text-on-hero shadow-xs"
                            : "border-subtle bg-base text-structure hover:bg-card-hover"
                        }`}
                      >
                        <Icon className="h-4 w-4" />
                        <span className="hidden text-[10px] font-medium sm:block truncate max-w-full px-1">
                          {habit.label.split(" ")[0]}
                        </span>
                        {isCompleted && (
                          <span
                            className="absolute -top-1 -right-1 flex h-3.5 w-3.5 items-center justify-center rounded-full bg-success text-[9px] text-white"
                            aria-hidden="true"
                          >
                            <Check className="h-2.5 w-2.5 stroke-[3]" />
                          </span>
                        )}
                      </button>
                    );
                  })}
                </div>

                {/* Active Habit Card */}
                <div className="mt-4 rounded-2xl border border-subtle bg-base p-4 sm:p-5">
                  <div className="flex items-start justify-between gap-3">
                    <div className="flex items-center gap-3">
                      <span
                        className="flex h-10 w-10 items-center justify-center rounded-xl border border-subtle bg-card"
                        style={{ color: activeHabit.accentHex }}
                      >
                        {React.createElement(HABIT_ICONS[activeHabit.iconName], {
                          className: "h-5 w-5",
                        })}
                      </span>
                      <div>
                        <h3 className="text-base font-bold text-structure">
                          {activeHabit.label}
                        </h3>
                        <p className="text-xs text-muted">{activeHabit.description}</p>
                      </div>
                    </div>
                    {previewSelections[activeHabit.key] ? (
                      <span className="rounded-full bg-card px-2.5 py-1 font-mono text-xs font-medium text-success">
                        +10 pts
                      </span>
                    ) : (
                      <span className="rounded-full bg-card px-2.5 py-1 font-mono text-xs text-muted">
                        Pendente
                      </span>
                    )}
                  </div>

                  <div className="mt-4 flex flex-wrap gap-2">
                    {activeHabit.options.map((option) => {
                      const isPicked = previewSelections[activeHabit.key] === option;
                      const emoji =
                        activeHabit.key === "mood" ? MOOD_EMOJIS[option] : undefined;

                      return (
                        <button
                          key={option}
                          type="button"
                          onClick={() => handleSelectOption(activeHabit.key, option)}
                          className={`inline-flex items-center gap-1.5 rounded-xl border px-3 py-2 text-xs font-semibold transition-all cursor-pointer ${
                            isPicked
                              ? "border-transparent bg-cta text-on-cta"
                              : "border-subtle bg-card text-structure hover:bg-card-hover"
                          }`}
                        >
                          {emoji && <span>{emoji}</span>}
                          <span>{option}</span>
                        </button>
                      );
                    })}
                  </div>
                </div>

                {/* Bonus Status Bar */}
                <div className="mt-4 flex items-center justify-between rounded-xl border border-subtle bg-base/60 px-3.5 py-2.5 text-xs">
                  <span className="text-muted">
                    {isFullDay
                      ? "Dia perfeito! Bônus de +30 pts ativado."
                      : `Complete os ${HABITS_CONFIG.length - completedCount} pilares restantes para ganhar +30 pts de bônus.`}
                  </span>
                  <span className="font-mono font-semibold text-structure">
                    {isFullDay ? "100/100" : `${previewPoints}/100`}
                  </span>
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* 7 Pillars Editorial Grid */}
        <section id="pilares" className="border-t border-subtle bg-card/50 py-16 sm:py-20">
          <div className="mx-auto max-w-6xl px-4 sm:px-6">
            <div className="max-w-2xl space-y-3">
              <p className="font-mono text-xs font-semibold uppercase tracking-widest text-muted">
                Os 7 pilares do Ritmo
              </p>
              <h2 className="text-2xl font-bold tracking-tight text-structure sm:text-3xl">
                O essencial que sustenta energia, foco e recuperação.
              </h2>
              <p className="text-sm leading-relaxed text-muted sm:text-[1rem] sm:leading-6">
                Cada pilar foi desenhado com opções rápidas e objetivas para eliminar a
                fricção do registro diário.
              </p>
            </div>

            <div className="mt-10 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
              {HABITS_CONFIG.map((habit) => {
                const Icon = HABIT_ICONS[habit.iconName];
                return (
                  <div
                    key={habit.key}
                    className="flex flex-col justify-between rounded-2xl border border-subtle bg-base p-5 transition-colors hover:bg-card"
                  >
                    <div>
                      <div className="flex items-center justify-between">
                        <span
                          className="flex h-10 w-10 items-center justify-center rounded-xl bg-card"
                          style={{ color: habit.accentHex }}
                        >
                          <Icon className="h-5 w-5" />
                        </span>
                        <span className="font-mono text-xs text-muted">
                          {habit.options.length} níveis
                        </span>
                      </div>
                      <h3 className="mt-4 text-base font-bold text-structure">
                        {habit.label}
                      </h3>
                      <p className="mt-1 text-xs leading-relaxed text-muted">
                        {habit.description}
                      </p>
                    </div>
                    <div className="mt-4 flex flex-wrap gap-1.5">
                      {habit.options.slice(0, 3).map((opt) => (
                        <span
                          key={opt}
                          className="rounded-md border border-subtle bg-card px-2 py-0.5 text-[11px] font-medium text-muted"
                        >
                          {opt}
                        </span>
                      ))}
                      {habit.options.length > 3 && (
                        <span className="rounded-md px-1.5 py-0.5 text-[11px] text-muted">
                          +{habit.options.length - 3}
                        </span>
                      )}
                    </div>
                  </div>
                );
              })}

              {/* 8th Grid Card: Daily Rhythm Summary */}
              <div className="flex flex-col justify-between rounded-2xl bg-hero p-5 text-on-hero">
                <div>
                  <span className="inline-flex h-10 w-10 items-center justify-center rounded-xl bg-white/10">
                    <Flame className="h-5 w-5 text-cta" />
                  </span>
                  <h3 className="mt-4 text-[1rem] leading-6 font-bold text-on-hero">
                    Bônus de Dia Completo
                  </h3>
                  <p className="mt-1 text-xs leading-relaxed opacity-80">
                    Preencher todos os 7 pilares desbloqueia +30 pontos extras e mantém seu
                    streak vivo.
                  </p>
                </div>
                <Link
                  href="/login"
                  className="mt-5 inline-flex items-center gap-1.5 text-xs font-semibold text-cta hover:underline"
                >
                  Criar minha conta
                  <ArrowRight className="h-3.5 w-3.5" />
                </Link>
              </div>
            </div>
          </div>
        </section>

        {/* Streak & Gamification Highlight */}
        <section className="mx-auto max-w-6xl px-4 py-16 sm:px-6 sm:py-20">
          <div className="rounded-3xl bg-hero p-8 text-on-hero sm:p-12">
            <div className="grid items-center gap-8 lg:grid-cols-12">
              <div className="lg:col-span-7 space-y-4">
                <div className="inline-flex items-center gap-2 rounded-full bg-white/10 px-3 py-1 text-xs font-medium">
                  <Trophy className="h-3.5 w-3.5 text-cta" />
                  <span>Constância visível</span>
                </div>
                <h2 className="text-2xl font-bold tracking-tight sm:text-3xl">
                  Transforme pequenos acertos diários em um histórico impossível de ignorar.
                </h2>
                <p className="text-sm leading-relaxed text-on-hero opacity-80 sm:text-[1rem] sm:leading-6">
                  Acompanhe sua pontuação diária, construa sequências ininterruptas e
                  desbloqueie marcos de consistência de 3, 7, 14 e 30 dias.
                </p>
                <div className="pt-2">
                  <Link
                    href="/login"
                    className="inline-flex h-11 items-center justify-center gap-2 rounded-full bg-cta px-6 text-sm font-semibold text-on-cta transition-colors hover:bg-cta-hover"
                  >
                    Começar agora gratuitamente
                    <ArrowRight className="h-4 w-4" />
                  </Link>
                </div>
              </div>

              <div className="lg:col-span-5 grid grid-cols-2 gap-3">
                <div className="rounded-2xl bg-white/10 p-4">
                  <p className="font-mono text-2xl font-bold">+10</p>
                  <p className="mt-1 text-xs opacity-80">pontos por hábito registrado</p>
                </div>
                <div className="rounded-2xl bg-white/10 p-4">
                  <p className="font-mono text-2xl font-bold text-cta">+30</p>
                  <p className="mt-1 text-xs opacity-80">bônus ao fechar 7/7 pilares</p>
                </div>
                <div className="rounded-2xl bg-white/10 p-4">
                  <p className="font-mono text-2xl font-bold">7d / 30d</p>
                  <p className="mt-1 text-xs opacity-80">conquistas de sequência</p>
                </div>
                <div className="rounded-2xl bg-white/10 p-4">
                  <p className="font-mono text-2xl font-bold">100%</p>
                  <p className="mt-1 text-xs opacity-80">privado na sua conta</p>
                </div>
              </div>
            </div>
          </div>
        </section>
      </main>

      {/* Clean Footer */}
      <footer className="border-t border-subtle bg-base py-8">
        <div className="mx-auto flex max-w-6xl flex-col items-center justify-between gap-4 px-4 text-xs text-muted sm:flex-row sm:px-6">
          <div className="flex items-center gap-2">
            <span className="font-semibold text-structure">Ritmo</span>
            <span>·</span>
            <span>Seu ritmo diário de saúde e constância.</span>
          </div>
          <div className="flex items-center gap-5">
            <Link href="/login" className="transition-colors hover:text-structure">
              Entrar
            </Link>
            <Link href="/app" className="transition-colors hover:text-structure">
              Acessar painel
            </Link>
          </div>
        </div>
      </footer>
    </div>
  );
}
