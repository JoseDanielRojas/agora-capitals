import type { Metadata } from "next";

export const metadata: Metadata = { title: "Administración" };

// Placeholder: the admin panel is built in spec 010. Reached only with aal2 (proxy.ts).
export default function AdminPage() {
  return (
    <main className="mx-auto max-w-4xl px-6 py-16">
      <h1 className="font-display text-3xl">Administración</h1>
    </main>
  );
}
