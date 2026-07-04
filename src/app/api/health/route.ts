import { NextResponse } from "next/server";
import { createClient } from "@/lib/supabase/server";

// Zero-data probe: confirms the app can reach Supabase and execute SQL.
export async function GET() {
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("ping");

  if (error || data !== "pong") {
    return NextResponse.json(
      { ok: false, error: error?.message ?? `unexpected response: ${data}` },
      { status: 503 }
    );
  }

  return NextResponse.json({ ok: true });
}
