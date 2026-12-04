import type { Metadata } from "next";

export const metadata: Metadata = { title: "Ingresar" };

// Placeholder: the sign-in form is built in spec 003 (accounts & access).
export default function LoginPage() {
  return (
    <main className="mx-auto flex min-h-dvh max-w-md flex-col justify-center gap-4 px-6">
      <h1 className="font-display text-3xl">Ingresar</h1>
      <p className="text-text-muted">El inicio de sesión estará disponible pronto.</p>
    </main>
  );
}
