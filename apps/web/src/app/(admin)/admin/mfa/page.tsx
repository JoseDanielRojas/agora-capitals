import type { Metadata } from "next";

export const metadata: Metadata = { title: "Verificación en dos pasos" };

// Placeholder: TOTP enrolment/challenge is built in spec 003.
export default function AdminMfaPage() {
  return (
    <main className="mx-auto flex min-h-dvh max-w-md flex-col justify-center gap-4 px-6">
      <h1 className="font-display text-3xl">Verificación en dos pasos</h1>
      <p className="text-text-muted">
        Para entrar al panel de administración necesita completar la verificación en dos pasos.
      </p>
    </main>
  );
}
