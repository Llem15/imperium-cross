import { NextResponse } from "next/server";
import { sessionCookieName, sessionCookieOptions } from "@/features/api/session-cookie";

export async function POST() {
  const response = NextResponse.json({ ok: true }, { headers: { "Cache-Control": "no-store" } });
  response.cookies.set(sessionCookieName, "", { ...sessionCookieOptions, maxAge: 0 });
  return response;
}
