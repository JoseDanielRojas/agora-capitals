import Link from "next/link";
import { buttonVariants } from "@/components/ui/button";

export default function HomePage() {
  return (
    <main className="mx-auto flex min-h-dvh max-w-2xl flex-col justify-center gap-8 px-6 py-16">
      <p className="text-sm font-semibold tracking-[0.2em] text-accent uppercase">AGORA Capitals</p>
      <h1 className="font-display text-4xl leading-tight sm:text-5xl">
        ¿Está listo para invertir con orden?
      </h1>
      <p className="text-lg text-text-muted">
        Muy pronto podrá completar nuestro diagnóstico de preparación financiera y conocer su punto
        de partida.
      </p>
      <div className="flex flex-col gap-3 sm:flex-row">
        <span
          aria-disabled="true"
          className={buttonVariants({ className: "pointer-events-none opacity-60" })}
        >
          Diagnóstico próximamente
        </span>
        <Link href="/login" className={buttonVariants({ variant: "outline" })}>
          Ingresar
        </Link>
      </div>
    </main>
  );
}
