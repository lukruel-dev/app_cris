import * as React from "react";
import Image from "next/image";
import { cn } from "@/lib/utils";

interface RitmoLogoProps {
  className?: string;
}

export function RitmoLogo({ className }: RitmoLogoProps) {
  return (
    <span
      className={cn(
        "inline-flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-[#2D3028] p-1 dark:bg-transparent",
        className
      )}
    >
      <Image
        src="/ritmo-logo-transparent.png"
        alt="Ritmo"
        width={48}
        height={48}
        className="h-full w-full object-contain"
        priority
      />
    </span>
  );
}
