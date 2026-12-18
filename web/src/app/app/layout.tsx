import { Suspense } from "react";
import { AppShell } from "@/components/app-shell";

export default function AppLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <AppShell>
      <Suspense
        fallback={
          <div className="mx-auto max-w-4xl p-6 text-sm text-muted">
            Carregando...
          </div>
        }
      >
        {children}
      </Suspense>
    </AppShell>
  );
}
