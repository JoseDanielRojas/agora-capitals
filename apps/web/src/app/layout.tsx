import type { Metadata, Viewport } from "next";
import { headers } from "next/headers";
import type { ReactNode } from "react";
import "./globals.css";

export const metadata: Metadata = {
  title: { default: "AGORA Capitals", template: "%s · AGORA Capitals" },
  description: "Diagnóstico de preparación financiera y panel de clientes de AGORA Capitals.",
  robots: { index: false, follow: false },
};

export const viewport: Viewport = {
  themeColor: "#0b0f14",
  colorScheme: "dark",
};

export default async function RootLayout({ children }: { children: ReactNode }) {
  // Reading request headers opts every page into dynamic rendering, which the
  // nonce-based CSP requires (Next.js stamps the nonce on its scripts per request).
  await headers();

  return (
    <html lang="es-CR" className="dark">
      <body className="min-h-dvh bg-bg text-text antialiased">{children}</body>
    </html>
  );
}
