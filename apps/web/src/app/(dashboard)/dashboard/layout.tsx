import { redirect } from "next/navigation";
import type { ReactNode } from "react";
import { createClient } from "@/lib/supabase/server";

// Defense in depth: proxy.ts already redirects, but a layout check costs little.
// Data access is still enforced by RLS.
export default async function DashboardLayout({ children }: { children: ReactNode }) {
  const supabase = await createClient();
  const { data } = await supabase.auth.getClaims();
  if (!data?.claims?.sub) redirect("/login?next=%2Fdashboard");

  return <div className="min-h-dvh">{children}</div>;
}
