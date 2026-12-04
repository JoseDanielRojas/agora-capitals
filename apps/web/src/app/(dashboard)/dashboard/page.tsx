import type { Metadata } from "next";

export const metadata: Metadata = { title: "Panel" };

// Placeholder: the dashboard shell is built in spec 005.
export default function DashboardPage() {
  return (
    <main className="mx-auto max-w-4xl px-6 py-16">
      <h1 className="font-display text-3xl">Su panel</h1>
    </main>
  );
}
