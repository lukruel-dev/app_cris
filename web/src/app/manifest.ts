import type { MetadataRoute } from "next";

export default function manifest(): MetadataRoute.Manifest {
  return {
    name: "Ritmo — Hábitos Diários",
    short_name: "Ritmo",
    description:
      "Checklist diário de saúde e bem-estar com 7 pilares, streaks e insights.",
    start_url: "/app",
    display: "standalone",
    background_color: "#F7F7F5",
    theme_color: "#2D3028",
    icons: [
      {
        src: "/icons/Icon-192.png",
        sizes: "192x192",
        type: "image/png",
      },
      {
        src: "/icons/Icon-512.png",
        sizes: "512x512",
        type: "image/png",
      },
    ],
  };
}
