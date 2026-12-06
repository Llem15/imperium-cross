import { cookies } from "next/headers";
import { NextResponse } from "next/server";
import { backendApiUrl } from "@/features/api/backend-api";
import { decryptSession, encryptSession } from "@/features/api/session-crypto";
import { sessionCookieName, sessionCookieOptions } from "@/features/api/session-cookie";

const supportedRoles = new Set(["ROLE_ADMIN", "ROLE_RECEPTION", "ROLE_TRAINER", "ROLE_MEMBER"]);

export async function POST(request: Request) {
  if (request.headers.get("origin") !== new URL(request.url).origin) {
    return NextResponse.json({ error: "Origen no permitido." }, { status: 403 });
  }

  let body: unknown;
  try {
    body = await request.json();
  } catch {
    return NextResponse.json({ error: "Solicitud inválida." }, { status: 400 });
  }

  if (typeof body !== "object" || body === null) {
    return NextResponse.json({ error: "Solicitud inválida." }, { status: 400 });
  }
  if (!("email" in body) || !("password" in body)) {
    return NextResponse.json(
      { error: "Ingresa un correo y una contraseña válidos." },
      { status: 400 },
    );
  }
  const { email, password } = body;
  if (
    typeof email !== "string" ||
    typeof password !== "string" ||
    !email.trim() ||
    !password ||
    email.length > 320 ||
    password.length > 1024
  ) {
    return NextResponse.json(
      { error: "Ingresa un correo y una contraseña válidos." },
      { status: 400 },
    );
  }

  // Una sola cuenta por navegador: con otra sesión abierta (p. ej. en otra pestaña) hay que salir
  // primero; si no, la nueva cookie reemplazaría la sesión de la otra pestaña sin que lo note.
  const currentToken = (await cookies()).get(sessionCookieName)?.value;
  const current = currentToken ? decryptSession(currentToken) : null;
  if (current && current.email.toLowerCase() !== email.trim().toLowerCase()) {
    return NextResponse.json(
      {
        error: `Ya hay una sesión abierta con ${current.email}. Ciérrala antes de entrar con otra cuenta.`,
      },
      { status: 409 },
    );
  }

  const authorization = `Basic ${Buffer.from(`${email.trim()}:${password}`, "utf8").toString("base64")}`;
  let backendResponse: Response;
  try {
    backendResponse = await fetch(backendApiUrl("/api/auth/me"), {
      headers: { Accept: "application/json", Authorization: authorization },
      cache: "no-store",
      signal: request.signal,
    });
  } catch {
    return NextResponse.json(
      { error: "No se pudo conectar con el servidor. Inténtalo nuevamente en unos minutos." },
      { status: 503 },
    );
  }

  if (backendResponse.status === 401) {
    return NextResponse.json({ error: "El correo o la contraseña no coinciden." }, { status: 401 });
  }
  if (!backendResponse.ok) {
    return NextResponse.json(
      { error: "No se pudo validar la cuenta. Inténtalo nuevamente." },
      { status: 502 },
    );
  }

  let user: { email: string; role: string };
  try {
    const payload: unknown = await backendResponse.json();
    if (
      typeof payload !== "object" ||
      payload === null ||
      !("email" in payload) ||
      !("role" in payload)
    ) {
      throw new Error("Respuesta inválida.");
    }
    if (
      typeof payload.email !== "string" ||
      typeof payload.role !== "string" ||
      !supportedRoles.has(payload.role)
    ) {
      return NextResponse.json(
        { error: "La cuenta no tiene un perfil habilitado." },
        { status: 403 },
      );
    }
    user = { email: payload.email, role: payload.role };
  } catch {
    return NextResponse.json(
      { error: "El servidor devolvió una respuesta inesperada. Inténtalo nuevamente." },
      { status: 502 },
    );
  }

  let encryptedSession: string;
  try {
    encryptedSession = encryptSession({ authorization, email: user.email, role: user.role });
  } catch {
    return NextResponse.json(
      { error: "La sesión segura no está configurada en el servidor." },
      { status: 500 },
    );
  }

  const response = NextResponse.json({ user }, { headers: { "Cache-Control": "no-store" } });
  response.cookies.set(sessionCookieName, encryptedSession, sessionCookieOptions);
  return response;
}
