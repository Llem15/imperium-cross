import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";
import { decryptSession, sessionCookieName } from "@/features/api/session-crypto";
import { sessionRedirect } from "@/features/api/session-routes";

/**
 * Revisa la sesión antes de dibujar cualquier página interna o el inicio de sesión, para que
 * nada se muestre sin una sesión válida del rol correcto (ni siquiera un instante).
 */
export function proxy(request: NextRequest) {
  const token = request.cookies.get(sessionCookieName)?.value;
  const session = token ? decryptSession(token) : null;
  const target = sessionRedirect(request.nextUrl.pathname, session?.role ?? null);

  const response = target
    ? NextResponse.redirect(new URL(target, request.url))
    : NextResponse.next();
  // Una cookie vencida o alterada se borra para no arrastrarla.
  if (token && !session) response.cookies.delete(sessionCookieName);
  // Sin copias en caché: al cerrar sesión, «Atrás» vuelve a pedir la página y termina en el login.
  response.headers.set("Cache-Control", "private, no-cache, no-store, max-age=0, must-revalidate");
  return response;
}

export const config = {
  matcher: ["/login", "/admin/:path*", "/recepcion/:path*", "/entrenador/:path*", "/socio/:path*"],
};
