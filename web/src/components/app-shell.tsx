"use client";

import * as React from "react";
import Link from "next/link";
import { RitmoLogo } from "@/components/ritmo-logo";
import { usePathname, useRouter } from "next/navigation";
import {
  BarChart3,
  Calendar,
  CheckCircle2,
  LogOut,
  Settings,
  Trophy,
} from "lucide-react";
import { ThemeToggle } from "@/components/theme-toggle";
import { createClient } from "@/lib/supabase/client";
import { cn } from "@/lib/utils";

interface NavItem {
  label: string;
  href: string;
  icon: React.ComponentType<{ className?: string }>;
}

const NAV_ITEMS: readonly NavItem[] = [
  { label: "Hoje", href: "/app", icon: CheckCircle2 },
  { label: "Calendário", href: "/app/calendario", icon: Calendar },
  { label: "Insights", href: "/app/insights", icon: BarChart3 },
  { label: "Conquistas", href: "/app/conquistas", icon: Trophy },
  { label: "Ajustes", href: "/app/ajustes", icon: Settings },
];

export function AppShell({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();
  const router = useRouter();
  const [signingOut, setSigningOut] = React.useState(false);

  const handleSignOut = async () => {
    setSigningOut(true);
    try {
      const supabase = createClient();
      await supabase.auth.signOut();
      router.push("/login");
      router.refresh();
    } finally {
      setSigningOut(false);
    }
  };

  const isActive = (href: string) => {
    if (href === "/app") {
      return pathname === "/app";
    }
    return pathname.startsWith(href);
  };

  return (
    <div className="min-h-screen bg-base text-structure">
      {/* Desktop fixed left sidebar */}
      <aside className="hidden md:fixed md:inset-y-0 md:left-0 md:z-30 md:flex md:w-64 md:flex-col md:border-r md:border-subtle md:bg-base">
        <div className="flex h-16 items-center justify-between border-b border-subtle px-5">
          <Link href="/app" className="flex items-center gap-2.5">
            <RitmoLogo className="h-10 w-10" />
            <span className="text-lg font-bold tracking-tight text-structure">
              Ritmo
            </span>
          </Link>
          <ThemeToggle />
        </div>

        <nav
          aria-label="Navegação principal"
          className="flex flex-1 flex-col gap-1.5 p-4"
        >
          {NAV_ITEMS.map((item) => {
            const Icon = item.icon;
            const active = isActive(item.href);
            return (
              <Link
                key={item.href}
                href={item.href}
                className={cn(
                  "flex items-center gap-3 rounded-xl px-3.5 py-2.5 text-sm font-medium transition-colors",
                  active
                    ? "bg-cta text-on-cta font-semibold"
                    : "text-muted hover:bg-card hover:text-structure"
                )}
              >
                <Icon className="h-4 w-4 shrink-0" />
                <span>{item.label}</span>
              </Link>
            );
          })}
        </nav>

        <div className="border-t border-subtle p-4 space-y-3">
          <button
            type="button"
            onClick={handleSignOut}
            disabled={signingOut}
            className="flex w-full items-center gap-2.5 rounded-xl border border-subtle bg-card px-3.5 py-2 text-sm font-medium text-structure transition-colors hover:bg-card-hover disabled:opacity-50 cursor-pointer"
          >
            <LogOut className="h-4 w-4 shrink-0" />
            <span>{signingOut ? "Saindo..." : "Sair da conta"}</span>
          </button>
          <p className="text-xs text-muted">
            Constância diária em 7 hábitos.
          </p>
        </div>
      </aside>

      {/* Mobile top header */}
      <header className="sticky top-0 z-30 flex h-14 items-center justify-between border-b border-subtle bg-base/90 px-4 backdrop-blur-md md:hidden">
        <Link href="/app" className="flex items-center gap-2">
          <RitmoLogo className="h-9 w-9" />
          <span className="text-base font-bold tracking-tight text-structure">
            Ritmo
          </span>
        </Link>
        <div className="flex items-center gap-2">
          <ThemeToggle />
          <button
            type="button"
            onClick={handleSignOut}
            disabled={signingOut}
            aria-label="Sair da conta"
            title="Sair da conta"
            className="inline-flex h-9 w-9 items-center justify-center rounded-full border border-subtle bg-card text-structure transition-colors hover:bg-card-hover disabled:opacity-50 cursor-pointer"
          >
            <LogOut className="h-4 w-4" />
          </button>
        </div>
      </header>

      {/* Main content */}
      <main className="md:pl-64">
        <div className="mx-auto w-full max-w-3xl px-4 py-5 pb-24 sm:px-6 md:py-8 md:pb-10">
          {children}
        </div>
      </main>

      {/* Mobile bottom navigation bar */}
      <nav
        aria-label="Navegação inferior"
        className="fixed bottom-0 inset-x-0 z-40 border-t border-subtle bg-base/95 backdrop-blur-md md:hidden"
      >
        <div className="grid grid-cols-5">
          {NAV_ITEMS.map((item) => {
            const Icon = item.icon;
            const active = isActive(item.href);
            return (
              <Link
                key={item.href}
                href={item.href}
                className={cn(
                  "flex flex-col items-center justify-center gap-1 py-2.5 text-[11px] font-medium transition-colors",
                  active ? "text-cta font-semibold" : "text-muted"
                )}
              >
                <Icon className="h-5 w-5" />
                <span>{item.label}</span>
              </Link>
            );
          })}
        </div>
      </nav>
    </div>
  );
}
